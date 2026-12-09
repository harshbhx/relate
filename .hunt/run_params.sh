set +e
R160=./bin/relate; RMAIN=./bin-main/relate
echo "################ B. negative integer beyond i64 as a parameter"
echo "--- Python relate-db 1.6.0"
py/bin/python - <<'PY'
import relate
db = relate.connect(":memory:")
for v in (2**63 - 1, 2**63, -2**63, -2**63 - 1, -2**64):
    try:
        row = db.execute("RETURN $x AS x, valueType($x) AS t", {"x": v}).fetchone()
        print(v, "->", tuple(row))
    except Exception as e:
        print(v, "->", type(e).__name__, str(e)[:100])
PY
for R in $R160 $RMAIN; do
  echo "--- $($R --version | head -1) HTTP"
  rm -rf h.rl; $R -d h.rl "CREATE (:A)" >/dev/null
  $R serve -d h.rl --http 7474 >serve.log 2>&1 &
  pid=$!; sleep 3
  for body in '{"statement":"RETURN $x AS x, valueType($x) AS t","parameters":{"x":9223372036854775808}}' '{"statement":"RETURN $x AS x, valueType($x) AS t","parameters":{"x":-9223372036854775809}}'; do
    echo "$body"; curl -s -H 'Content-Type: application/json' -H 'Accept: application/json' -d "$body" http://127.0.0.1:7474/db/neo4j/query/v2 | head -c 400; echo
  done
  kill $pid; wait $pid 2>/dev/null
done
