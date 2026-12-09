set +e
R160=./bin/relate; RMAIN=./bin-main/relate
for R in $R160 $RMAIN; do
  echo "=================== $($R --version | head -1)"
  rm -rf p.rl
  echo "-- stored through a parameter"
  $R -d p.rl --param id=-9223372036854775809 'CREATE (n:A {id: $id}) RETURN n.id AS id, valueType(n.id) AS t' 2>&1 | grep -v retryable
  echo "-- the same value as a literal in the statement"
  $R -d p.rl 'RETURN -9223372036854775809 AS x' 2>&1 | grep -v retryable | head -3
  echo "-- positive twin"
  $R -d p.rl --param id=9223372036854775808 'CREATE (n:A {id: $id}) RETURN n.id' 2>&1 | grep -v retryable
  echo "-- in a list and a map"
  $R --param 'x=[-9223372036854775809]' 'RETURN $x AS x, valueType($x) AS t' 2>&1 | grep -v retryable
  $R --param 'x={"a":-9223372036854775809}' 'RETURN $x AS x' 2>&1 | grep -v retryable
  $R --param 'x=[9223372036854775808]' 'RETURN $x AS x' 2>&1 | grep -v retryable
  echo "-- date map year range vs string"
  for y in 262142 262143 999999999; do $R "RETURN date({year: $y, month: 1, day: 1}) AS m, date('+$y-01-01') AS s" 2>&1 | grep -v retryable | head -2; done
done
