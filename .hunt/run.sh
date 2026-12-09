set +e
R160=./bin/relate; RMAIN=./bin-main/relate
for R in $RMAIN; do
  echo "=================== $($R --version | head -1)"
  for y in 262142 262143 300000 999999999; do
    echo "year $y"
    $R "RETURN date({year: $y, month: 1, day: 1}) AS m" 2>&1 | grep -v retryable | head -1
    $R "RETURN date('+$y-01-01') AS s" 2>&1 | grep -v retryable | head -1
    $R "RETURN datetime({year: $y, month: 1, day: 1, hour: 0}) AS m, localdatetime({year: $y, month: 1, day: 1, hour: 0}) AS l" 2>&1 | grep -v retryable | head -1
    $R "RETURN date({year: $y}) AS m2, date({year: $y, week: 10}) AS w, date({year: $y, ordinalDay: 5}) AS o" 2>&1 | grep -v retryable | head -1
    $R "RETURN date.truncate('year', date('+$y-05-05')) AS t, date('+$y-05-05').year AS yr" 2>&1 | grep -v retryable | head -1
  done
done
