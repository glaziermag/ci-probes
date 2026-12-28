#!/bin/bash
# usage: measure.sh label file...   prints compiler, AVX/BMI use, needed glibc/libstdc++ versions, ISA note
label=$1; shift
for f in "$@"; do
  dis=$(objdump -d --no-show-raw-insn "$f" | awk -F'\t' 'NF>1{split($2,a," "); print a[1]}')
  vex=$(grep -cE '^v[a-z0-9]+$' <<<"$dis")
  bmi=$(grep -cE '^(andn|bzhi|pext|pdep|rorx|sarx|shlx|shrx|mulx|blsr|blsi|blsmsk|tzcnt|lzcnt)$' <<<"$dis")
  ver() { objdump -T "$f" | grep -oE "$1_[0-9.]+" | sort -Vu | tail -1; }
  cc=$(readelf -p .comment "$f" 2>/dev/null | grep -oE 'GCC: .*' | sort -u | paste -sd'|' -)
  isa=$(readelf -nW "$f" 2>/dev/null | grep -oE 'x86 ISA needed:.*' | head -1)
  printf 'MEASURE %-26s %-22s vex=%-5s bmi=%-4s %s %s %s cc=[%s] isa=[%s]\n' "$label" "$(basename "$f")" "$vex" "$bmi" "$(ver GLIBC)" "$(ver GLIBCXX)" "$(ver CXXABI)" "$cc" "$isa"
done
exit 0
