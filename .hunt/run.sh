#!/bin/bash
# usage: run.sh BIN DIR  ; prints "<query> => <jsonl>" per query
BIN=$1; D=$2; W=$(mktemp -d); export RELATE_TELEMETRY=off DO_NOT_TRACK=1
while IFS= read -r st; do [ -n "$st" ] && $BIN -d $W/base.rl --mode jsonl "$st" >/dev/null 2>$W/err || { echo "SETUP FAIL: $st"; cat $W/err; }; done < $D/setup.cypher
while IFS= read -r q; do
  [ -z "$q" ] && continue
  if echo "$q" | grep -qE 'CREATE|DELETE|SET |REMOVE'; then rm -rf $W/c.rl; cp -r $W/base.rl $W/c.rl; db=$W/c.rl; else db=$W/base.rl; fi
  out=$(timeout 60 $BIN -d $db --mode jsonl --param f=true "$q" 2>&1 | tr '\n' ' ')
  echo "$q => $out"
done < $D/queries.txt
