set +e
. .hunt/lib.sh
for v in 9223372036854775807 9223372036854775808 -9223372036854775808 -9223372036854775809 -18446744073709551616; do
  for R in $R160 $RMAIN; do
    echo "### $($R --version | head -1) --param x=$v"; $R --param "x=$v" 'RETURN $x AS x, valueType($x) AS t' 2>&1 | grep -v '"retryable"' | head -c 400
  done
done
