set +e
. .hunt/lib.sh
R=$R160
Q='RETURN "a|b" AS p, "line1
line2" AS nl, "tab\there" AS t, "back\\slash" AS bs, "it'"'"'s" AS q, "cr\rx" AS cr, "emoji 😀 wide 漢字" AS w, "" AS e, " lead" AS lead, [1,"a|b"] AS l'
for m in table markdown csv cypher jsonl toon; do echo "-- $m"; $R --mode $m "$Q" 2>&1 | head -20 | cat -A | head -20; done
echo "---- HTTP params"
rm -rf h.rl; $R -d h.rl "CREATE (:A {v: 1})" >/dev/null
( $R -d h.rl serve --help 2>&1 | head -30 )
echo "---- single-dash flags (docs/guides/output-formats.md uses them)"
rm -rf g.rl; $R -d g.rl "CREATE (:Person {name:'Alice', age:30}), (:Person {name:'Bob', age:28})" >/dev/null
for f in "-csv" "-json" "-markdown" "-noheader" "--csv" "--noheader" "-jsonl" "-table"; do echo "-- relate $f -d g.rl"; $R $f -d g.rl "MATCH (p:Person) RETURN p.name, p.age ORDER BY p.name" 2>&1 | head -6; echo "(exit ${PIPESTATUS[0]})"; done
echo "-- positional db as in docs: relate -csv ./g.rl 'query'"
$R -csv ./g.rl "MATCH (p:Person) RETURN p.name, p.age" 2>&1 | head -6; echo "(exit ${PIPESTATUS[0]})"
$R --version
