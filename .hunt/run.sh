set +e
R150=./bin150/relate; R160=./bin/relate; RMAIN=./bin-main/relate
echo "################ A. PROFILE rows of a seek under count()"
for R in $R150 $R160 $RMAIN; do
  echo "=================== $($R --version | head -1)"
  rm -rf t.rl
  $R -d t.rl "UNWIND range(1,100) AS i CREATE (:Town {pop: i})" >/dev/null
  $R -d t.rl "CREATE INDEX town_pop FOR (t:Town) ON (t.pop)" >/dev/null
  for q in "MATCH (t:Town) WHERE t.pop < 28 RETURN count(t) AS n" "MATCH (t:Town) WHERE t.pop < 28 RETURN t.pop"; do
    echo "--- $q"
    $R -d t.rl --mode table "PROFILE $q" 2>&1 | cut -c1-200 | head -14
  done
done
echo "################ B. HTTP and Python params"
$R160 --version | head -1
rm -rf h.rl; $R160 -d h.rl "CREATE (:A)" >/dev/null
$R160 serve --help 2>&1 | head -40
