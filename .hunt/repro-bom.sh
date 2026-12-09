#!/bin/bash
# usage: repro-bom.sh RELATE_BINARY
BIN=$1; D=$(mktemp -d); export RELATE_TELEMETRY=off
printf '\xef\xbb\xbfid,name\r\n1,Ada\r\n2,Lin\r\n' > $D/bom.csv
$BIN --load-csv-dir $D --mode jsonl "LOAD CSV WITH HEADERS FROM 'bom.csv' AS r RETURN r.id AS id, r.name AS name, keys(r) AS k"
