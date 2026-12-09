### Fixed

- `LOAD CSV` skips a UTF-8 byte order mark at the start of the file, for
  local files and http(s) sources. Before, the mark became part of the first
  header, so `LOAD CSV WITH HEADERS` on a spreadsheet "CSV UTF-8" export
  returned `null` for the first column (`row.id`) and the key `"﻿id"`.
  `relate import` already skipped it.
