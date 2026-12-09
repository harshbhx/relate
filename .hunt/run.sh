set +e
. .hunt/lib.sh
p() { echo "### --param $1 :: $2"; $R "${@:2}" 2>&1 | grep -v '"retryable"' | head -c 600; echo "(exit ${PIPESTATUS[0]})"; }
for v in 1 1.0 1e2 -0.0 9007199254740993 9223372036854775807 9223372036854775808 18446744073709551615 -9223372036854775809 1E400 0.1 '"a"' null true '[1,2.0,"x"]' '{"a":{"b":[1,null]}}' '"\u0000"' '"\ud800"' '"😀"' '[1,[2,[3]]]' '{"a":1,"a":2}' NaN Infinity 0x10 01 +1 .5 1. '' abc; do
  echo "### param x=$v"; $R --param "x=$v" 'RETURN $x AS x, valueType($x) AS t' 2>&1 | grep -v '"retryable"' | head -c 500; echo
done
echo "### stdin"
echo 'RETURN 1 AS a; RETURN 2 AS b;; RETURN 3 AS c' | $R 2>&1 | head -20
echo "### multi"
$R 'RETURN 1 AS a; RETURN 2 AS b' 2>&1 | head
$R 'RETURN 1 AS a; MATCH (n RETURN 2 AS b; RETURN 3' 2>&1 | head
echo "### formats"
for m in csv markdown jsonl toon table cypher json; do echo "-- $m"; $R --mode $m 'UNWIND [1,2] AS i RETURN i, "a,b\"c" AS s, [1,null] AS l, {k:"v"} AS m, null AS z, 1.5 AS f, point({x:1,y:2}) AS p, date("2024-01-01") AS d, duration("P1D") AS du' 2>&1 | head -12; done
