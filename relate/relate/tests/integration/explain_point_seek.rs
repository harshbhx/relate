//! `EXPLAIN` / `PROFILE` of a POINT-index start: the plan names the seek
//! that drives the clause (`NodeIndexSeekBySpatial`, like its RANGE
//! sibling `NodeIndexSeekByRange`), prices it at the seek's own count, and
//! raises neither the eager-buffer nor the estimation-miss notice the
//! label-size estimate used to cause. The RANGE seek and the plain label
//! scan keep their plans.

use crate::common;

use common::plan::{find_node, plan};
use common::{connection, has_notification, int};
use relate_model::wire::NotificationKind;

/// 200 cities one degree of longitude apart on the equator, longitudes
/// -100..=99, each with a `pop` rank: the points within 150 km of
/// (0, 0) are the three at longitudes -1, 0 and 1.
fn city_store() -> relate::Connection {
    let mut conn = connection();
    conn.query(
        "UNWIND range(0, 199) AS i CREATE (:City {pop: i, \
         loc: point({latitude: 0.0, longitude: toFloat(i) - 100.0})})",
    )
    .unwrap();
    conn
}

const NEAR: &str = "MATCH (c:City) WHERE \
    point.distance(c.loc, point({latitude: 0.0, longitude: 0.0})) < 150000 \
    RETURN count(c) AS n";

const IN_BOX: &str = "MATCH (c:City) WHERE point.withinBBox(c.loc, \
    point({latitude: -1.0, longitude: -1.5}), point({latitude: 1.0, longitude: 1.5})) \
    RETURN count(c) AS n";

/// A point-distance start on a POINT index narrates the spatial seek:
/// the details name the index and the predicate, the estimate is the
/// region's own three rows (not the 200-row label), the fused label scan
/// is gone, and PROFILE raises no `EstimationMiss`.
#[test]
fn explain_point_distance_start_narrates_the_spatial_seek() {
    let mut conn = city_store();
    conn.query("CREATE POINT INDEX city_loc FOR (c:City) ON (c.loc)")
        .unwrap();
    let explained = conn.query(&format!("EXPLAIN {NEAR}")).unwrap();
    let tree = plan(&explained);
    let seek = find_node(tree, "NodeIndexSeekBySpatial").expect("the POINT index seeks");
    assert!(
        seek.details
            .contains("POINT INDEX c:City(loc) WHERE point.distance(c.loc"),
        "{tree:?}"
    );
    assert_eq!(seek.estimated_rows(), Some(3), "{tree:?}");
    assert!(
        find_node(tree, "NodeByLabelScan").is_none(),
        "the seek replaces the fused scan narration: {tree:?}"
    );

    let profiled = conn.query(&format!("PROFILE {NEAR}")).unwrap();
    assert_eq!(profiled.rows, vec![vec![int(3)]]);
    assert!(
        !has_notification(&profiled, NotificationKind::EstimationMiss),
        "the seek's own estimate matches the three rows it reads: {:?}",
        profiled.notifications()
    );
    assert!(
        find_node(plan(&profiled), "NodeIndexSeekBySpatial").is_some(),
        "PROFILE narrates the same seek: {:?}",
        plan(&profiled)
    );
}

/// `point.withinBBox` is the other spatial seek shape: same operator,
/// same own-count estimate.
#[test]
fn explain_point_bbox_start_narrates_the_spatial_seek() {
    let mut conn = city_store();
    conn.query("CREATE POINT INDEX city_loc FOR (c:City) ON (c.loc)")
        .unwrap();
    let explained = conn.query(&format!("EXPLAIN {IN_BOX}")).unwrap();
    let tree = plan(&explained);
    let seek = find_node(tree, "NodeIndexSeekBySpatial").expect("the POINT index seeks");
    assert!(
        seek.details
            .contains("POINT INDEX c:City(loc) WHERE point.withinBBox(c.loc"),
        "{tree:?}"
    );
    assert_eq!(seek.estimated_rows(), Some(3), "{tree:?}");
    let profiled = conn.query(&format!("PROFILE {IN_BOX}")).unwrap();
    assert_eq!(profiled.rows, vec![vec![int(3)]]);
    assert!(!has_notification(
        &profiled,
        NotificationKind::EstimationMiss
    ));
}

/// The RANGE start keeps its plan: `NodeIndexSeekByRange` with the
/// posting window as the estimate, with or without a POINT index on the
/// label; and with both servable the range seek drives, as it does in the
/// funnel.
#[test]
fn explain_range_start_is_unchanged_beside_a_point_index() {
    let mut conn = city_store();
    conn.query("CREATE RANGE INDEX city_pop FOR (c:City) ON (c.pop)")
        .unwrap();
    let range = "MATCH (c:City) WHERE c.pop > 194 RETURN count(c) AS n";
    let explained = conn.query(&format!("EXPLAIN {range}")).unwrap();
    let seek = find_node(plan(&explained), "NodeIndexSeekByRange").expect("the range seeks");
    assert_eq!(seek.estimated_rows(), Some(5), "{:?}", plan(&explained));

    conn.query("CREATE POINT INDEX city_loc FOR (c:City) ON (c.loc)")
        .unwrap();
    let explained = conn.query(&format!("EXPLAIN {range}")).unwrap();
    assert!(find_node(plan(&explained), "NodeIndexSeekByRange").is_some());
    let both = "MATCH (c:City) WHERE c.pop > 194 AND \
        point.distance(c.loc, point({latitude: 0.0, longitude: 0.0})) < 150000 \
        RETURN count(c) AS n";
    let explained = conn.query(&format!("EXPLAIN {both}")).unwrap();
    let tree = plan(&explained);
    assert!(
        find_node(tree, "NodeIndexSeekByRange").is_some(),
        "{tree:?}"
    );
    assert!(
        find_node(tree, "NodeIndexSeekBySpatial").is_none(),
        "{tree:?}"
    );
}

/// Without a POINT index the same statement is the plain label scan
/// the narration claims a seek only where an index
/// serves it.
#[test]
fn explain_point_predicate_without_an_index_is_a_label_scan() {
    let mut conn = city_store();
    let explained = conn.query(&format!("EXPLAIN {NEAR}")).unwrap();
    let tree = plan(&explained);
    assert!(find_node(tree, "NodeByLabelScan").is_some(), "{tree:?}");
    assert!(
        find_node(tree, "NodeIndexSeekBySpatial").is_none(),
        "{tree:?}"
    );

    // A plain label scan with no predicate at all.
    let explained = conn
        .query("EXPLAIN MATCH (c:City) RETURN count(c) AS n")
        .unwrap();
    let tree = plan(&explained);
    assert!(find_node(tree, "NodeByLabelScan").is_some(), "{tree:?}");
    assert!(
        find_node(tree, "NodeIndexSeekBySpatial").is_none(),
        "{tree:?}"
    );
}
