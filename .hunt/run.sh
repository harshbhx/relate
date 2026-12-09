set +e
. .hunt/lib.sh
echo "=========== q4 on main"
run_q $RMAIN .hunt/q4.txt q4.rl
echo "=========== run2 (formats) on 1.6.0"
bash .hunt/run2.sh
