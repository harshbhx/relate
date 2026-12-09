set +e
R150=./bin150/relate; R160=./bin/relate; RMAIN=./bin-main/relate
for R in $R150 $R160 $RMAIN; do
  echo "=================== $($R --version | head -1)"
  rm -rf t.rl
  $R -d t.rl "UNWIND range(1,100) AS i CREATE (:Town {pop: i})" >/dev/null
  $R -d t.rl "CREATE INDEX town_pop FOR (t:Town) ON (t.pop)" >/dev/null
  for q in "MATCH (t:Town) WHERE t.pop < 28 RETURN count(t) AS n" "MATCH (t:Town) WHERE t.pop < 28 RETURN t.pop"; do
    echo "--- PROFILE $q"
    $R -d t.rl --mode envelope "PROFILE $q" 2>&1 | python3 -c "
import sys,json
d=json.loads(sys.stdin.read())
def walk(p,ind=0):
    a=p.get('args',{})
    print(' '*ind+p.get('operatorType','?'), '| rows', a.get('Rows'), '| est', a.get('EstimatedRows'), '| start', a.get('start'), '| dbHits', a.get('DbHits'))
    for c in p.get('children',[]): walk(c,ind+2)
walk(d['plan'])
print('notifications:', [n.get('code') for n in d.get('notifications',[])])
" 2>&1 | head -20
  done
done
