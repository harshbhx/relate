import relate, sys
sys.stdout.reconfigure(encoding="utf-8")
c = relate.connect(":memory:")
bad = "a\udcffb"
for label, q, p in [
    ("value", "RETURN $p AS p, size($p) AS n", {"p": bad}),
    ("stored", "CREATE (f:File {name: $p}) RETURN f.name AS p", {"p": bad}),
    ("dict key", "RETURN $p AS p", {"p": {bad: 1}}),
    ("param name", "RETURN 1 AS p", {bad: 1}),
]:
    try:
        print(label, "->", ascii(c.execute(q, p).fetchall()))
    except Exception as e:
        print(label, "!!", type(e).__name__, e)
