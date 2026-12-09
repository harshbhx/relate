#!/usr/bin/env bash
# usage: repro-1580.sh <relate-binary>
R=$1
rm -rf /tmp/t.rl
"$R" -d /tmp/t.rl "UNWIND range(1,100) AS i CREATE (:Town {pop: i})" >/dev/null 2>&1
"$R" -d /tmp/t.rl "CREATE INDEX town_pop FOR (t:Town) ON (t.pop)" >/dev/null 2>&1
echo '--- PROFILE count (folded)'
"$R" -d /tmp/t.rl --mode table "PROFILE MATCH (t:Town) WHERE t.pop < 28 RETURN count(t) AS n" 2>&1
echo '--- PROFILE rows (not folded)'
"$R" -d /tmp/t.rl --mode table "PROFILE MATCH (t:Town) WHERE t.pop < 28 RETURN t.pop" 2>&1 | head -12
