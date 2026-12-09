### Fixed

- The Python binding no longer rewrites a `str` parameter that holds a lone
  surrogate (what `os.fsdecode` returns for an undecodable file name) into
  U+FFFD characters before it reaches the engine. It raises
  `UnicodeEncodeError`, as `sqlite3` does, and a dict key or parameter name
  that is a `str` of that kind raises it too, instead of a "keys must be
  strings" `TypeError`.
