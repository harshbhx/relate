# The reproduction from relatedb/relate#1449, unchanged in its first half,
# plus the shapes the issue mentions (<=, withinBBox, a centre from a bound
# node), a no-index run and a RANGE-index control on a second label.
import random
import time

import relate

print("relate module:", relate.__file__)

db = relate.connect(":memory:")
random.seed(1)
for _ in range(6):
    rows = [{"lat": random.uniform(-80, 80), "lon": random.uniform(-179, 179)} for _ in range(50_000)]
    db.execute("UNWIND $r AS x CREATE (:City {location: point({latitude: x.lat, longitude: x.lon})})", {"r": rows})
q = ("MATCH (c:City) WHERE point.distance(c.location, point({latitude: 40.7128, longitude: -74.0060})) < 100000 "
     "RETURN count(c) AS n")

# Controls, on labels the City statements never read.
db.execute("UNWIND range(0, 299999) AS i CREATE (:Town {pop: i})")
db.execute("CREATE (:Hub {name: 'nyc', location: point({latitude: 40.7128, longitude: -74.0060})})")
q_le = q.replace("< 100000", "<= 100000")
q_bbox = ("MATCH (c:City) WHERE point.withinBBox(c.location, point({latitude: 39.8, longitude: -75.2}), "
          "point({latitude: 41.6, longitude: -72.8})) RETURN count(c) AS n")
q_bound = ("MATCH (h:Hub {name: 'nyc'}) MATCH (c:City) WHERE point.distance(c.location, h.location) <= 100000 "
           "RETURN count(c) AS n")
q_range = "MATCH (t:Town) WHERE t.pop < 28 RETURN count(t) AS n"
q_rows = q.replace("RETURN count(c) AS n", "RETURN c.location AS loc")
q_range_rows = "MATCH (t:Town) WHERE t.pop < 28 RETURN t.pop AS p"


def ms(stmt=q):
    t = time.perf_counter(); n = db.execute(stmt).fetchone()["n"]; return n, round((time.perf_counter() - t) * 1000, 1)


def show(title, stmt):
    print(title)
    try:
        c = db.execute(stmt); c.fetchall(); s = c.consume()
    except Exception as e:  # print and keep going: every case is reported
        print("  ERROR", type(e).__name__, e)
        return

    def walk(n, d=0):
        a = n["actual"] or {}
        print("  " + "  " * d + n["operator"], "|", n["details"], "| est", n["estimated_rows"],
              "|", n.get("estimate_provenance"), "| rows", a.get("rows"), "| start", a.get("start"))
        for ch in n["children"]:
            walk(ch, d + 1)
    walk(s.plan["root"])
    print("  notifications:", [(x["code"].rsplit(".", 1)[1], x["description"]) for x in s.notifications])


print("no index:   ", ms())
show("EXPLAIN, no index", "EXPLAIN " + q)
db.execute("CREATE POINT INDEX city_loc FOR (c:City) ON (c.location)")
print("with index: ", ms())
show("EXPLAIN", "EXPLAIN " + q)
show("PROFILE", "PROFILE " + q)
show("PROFILE, returning the rows instead of count(c)", "PROFILE " + q_rows)
print("<= rows:", ms(q_le))
show("EXPLAIN, <=", "EXPLAIN " + q_le)
print("withinBBox rows:", ms(q_bbox))
show("EXPLAIN, withinBBox", "EXPLAIN " + q_bbox)
print("bound-centre rows:", ms(q_bound))
show("EXPLAIN, centre from a bound node", "EXPLAIN " + q_bound)
db.execute("CREATE RANGE INDEX town_pop FOR (t:Town) ON (t.pop)")
print("RANGE control rows:", ms(q_range))
show("RANGE control: EXPLAIN", "EXPLAIN " + q_range)
show("RANGE control: PROFILE", "PROFILE " + q_range)
show("RANGE control: PROFILE, returning the rows", "PROFILE " + q_range_rows)
