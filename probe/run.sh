#!/usr/bin/env bash
# usage: run.sh VARIANT INJECT MUTATION REPEATS
set -u
variant=$1; inject=$2; mutation=$3; n=$4
git checkout -q -- strictdoc tests
python "$PROBE/apply.py" "$variant" "$inject" "$mutation" || exit 1
mkdir -p probe-logs
name=$variant-$inject-$mutation
git diff > "probe-logs/$name.diff"
pass=0; fail=0
for i in $(seq "$n"); do
  log=probe-logs/$name-$i.log
  if invoke test-end2end --headless --long-timeouts --test-path screens/table/view_table_edit/edit_table_document_title_validation > "$log" 2>&1; then
    pass=$((pass + 1))
  else
    fail=$((fail + 1))
  fi
done
echo "$RUNNER_OS|$inject|$mutation|$variant|$pass|$n" >> probe-logs/results.txt
echo "RESULT variant=$variant inject=$inject mutation=$mutation pass=$pass fail=$fail"
grep -hE '^E  |test_case\.py:[0-9]+: |update_document_config_field [0-9.]+s|update_document_config_field HTTP' probe-logs/$name-*.log | sort | uniq -c | sort -rn | head -14
