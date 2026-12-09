### Fixed

- `--param` now refuses an integer from -9223372036854775809 down to
  -18446744073709551615 with `integer exceeds i64 range`, as it already
  refuses 9223372036854775808 up to 18446744073709551615, instead of
  silently binding a rounded FLOAT (as a bare value, a list element, or a
  map value). Every integer inside the i64 range, every integer beyond 64
  bits of magnitude (still a FLOAT) and every real float literal behaves
  as before.
