set +e
. .hunt/lib.sh
R=$R160
Q='RETURN "a|b" AS p, "line1
line2" AS nl, "tab\there" AS t, "back\\slash" AS bs, "it'"'"'s" AS q, "cr\rx" AS cr, "emoji 😀 wide 漢字" AS w, "" AS e, " lead" AS lead, [1,"a|b"] AS l'
for m in table markdown csv cypher jsonl toon; do echo "-- $m"; $R --mode $m "$Q" 2>&1 | head -20 | cat -A | head -20; done
echo "---- HTTP params"
rm -rf h.rl; $R -d h.rl "CREATE (:A {v: 1})" >/dev/null
( $R -d h.rl serve --help 2>&1 | head -30 )
