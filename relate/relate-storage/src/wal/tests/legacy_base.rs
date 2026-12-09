//! The legacy-base fence (`Wal::fence_legacy_base`): over a legacy snapshot
//! a writable open left in place, no record lands in a segment under an
//! older binary's magic — the first append moves to a fresh segment under a
//! magic only this binary writes, so the older binary refuses the new
//! records by magic. An unfenced WAL appends in place, as before.

use super::*;

#[test]
fn a_fenced_wal_moves_the_first_append_off_a_legacy_magic_segment() {
    // `MDBWAL02` held an ontology, so its successor is the ontology magic.
    for (legacy, fresh) in [(b"MDBWAL01", MAGIC), (b"MDBWAL02", ONTOLOGY_MAGIC)] {
        let vfs = Arc::new(MemoryVfs::new());
        vfs.create_dir_all("wal").unwrap();
        write_magic(&*vfs, "wal/00000001.log", legacy, true).unwrap();
        let mut wal = Wal::open(Arc::clone(&vfs) as Arc<dyn Vfs>, "wal", 0).unwrap();
        wal.fence_legacy_base();
        assert!(!wal.has_uncheckpointed());

        wal.append_commit(1, &[]).unwrap();
        // The older binary's segment keeps its bytes; the record went to a
        // fresh segment under this binary's magic.
        assert_eq!(
            crate::vfs::read_to_vec(&*vfs, "wal/00000001.log").unwrap(),
            legacy
        );
        assert!(crate::vfs::read_to_vec(&*vfs, "wal/00000002.log")
            .unwrap()
            .starts_with(fresh));
        assert!(wal.has_uncheckpointed());

        // Later appends stay in the fresh segment.
        wal.append_commit(2, &[]).unwrap();
        assert!(!vfs.exists("wal/00000003.log").unwrap());
        assert_eq!(wal.replay(0).unwrap().len(), 2);
    }
}

#[test]
fn an_unfenced_wal_appends_to_a_legacy_magic_segment_in_place() {
    let vfs = Arc::new(MemoryVfs::new());
    vfs.create_dir_all("wal").unwrap();
    write_magic(&*vfs, "wal/00000001.log", b"MDBWAL01", true).unwrap();
    let mut wal = Wal::open(Arc::clone(&vfs) as Arc<dyn Vfs>, "wal", 0).unwrap();
    wal.append_commit(1, &[]).unwrap();
    assert!(!vfs.exists("wal/00000002.log").unwrap());
    assert!(crate::vfs::read_to_vec(&*vfs, "wal/00000001.log")
        .unwrap()
        .starts_with(b"MDBWAL01"));
    assert_eq!(wal.replay(0).unwrap().len(), 1);
}
