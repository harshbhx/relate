### Fixed

- `PROFILE` of a `count` answered by the 0-hop range-count fold (e.g.
  `MATCH (t:Town) WHERE t.pop < 28 RETURN count(t)`) reports the number of
  rows the index seek matched (27) as its `Rows`, as 1.5.0 did, instead of
  the one folded row, and no longer raises a spurious `EstimationMiss`.
