set +e
. .hunt/lib.sh
$R --help 2>&1 | head -80
rm -f s3.rl
run_file .hunt/q3.txt s3.rl
