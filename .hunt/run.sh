set +e
. .hunt/lib.sh
rm -f v.rl
$R -d v.rl "CREATE (:Place {n:1})-[:IN]->(:Region {n:2})-[:IN]->(:Continent {n:3})"
$R -d v.rl --read-only "CALL db.schema.visualization()" | python3 -c "
import sys,json
d=json.loads(sys.stdin.read())
names={n['id']:n['properties']['name'] for n in d['nodes']}
for r in d['relationships']: print(names[r['start_node']], '-[:'+r['type']+']->', names[r['end_node']])
"
echo ---- actual
$R -d v.rl --read-only "MATCH (a)-[r]->(b) RETURN labels(a)[0] AS a, type(r) AS t, labels(b)[0] AS b"
echo ---- 
$R -d v.rl --read-only "CALL db.schema.relTypeProperties()"
$R -d v.rl --read-only "CALL db.relationshipTypes()"
