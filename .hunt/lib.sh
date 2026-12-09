R160=./bin/relate
RMAIN=./bin-main/relate
run_q() { # binary file store
  while IFS= read -r q; do
    [ -z "$q" ] && continue
    echo "### $q"
    timeout 60 $1 -d "$3" "$q" 2>&1 | grep -v '"retryable"' | head -c 1500
    echo "(exit ${PIPESTATUS[0]})"
  done < "$2"
}
