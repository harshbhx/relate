R=./bin/relate
run_file() {
  f=$1; store=$2
  while IFS= read -r q; do
    [ -z "$q" ] && continue
    echo "### $q"
    timeout 60 $R -d "$store" "$q" 2>&1 | grep -v '"retryable"' | head -c 2500
    echo "(exit ${PIPESTATUS[0]})"
  done < "$f"
}
