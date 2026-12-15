#!/bin/sh
# Lists any variable-latency instruction in each object, and counts the rest by kind.
for o in bin/*-baron.o; do
  d=$(objdump -d --no-show-raw-insn "$o" | grep -E '^ +[0-9a-f]+:' | awk '{print $2}')
  vt=$(echo "$d" | grep -E '^(div|idiv|fdiv|fsqrt|sqrt|divs|divp|vdiv|vsqrt|bsf|bsr|aam|aad)' | sort | uniq -c | tr '\n' ' ')
  mul=$(echo "$d" | grep -cE '^(mul|imul|mulx)')
  calls=$(objdump -dr "$o" | grep -oE 'R_X86_64_PLT32\s+\S+' | awk '{print $2}' | sort -u | tr '\n' ' ')
  printf '%-34s variable-time: [%s] mul/imul/mulx: %s calls: %s\n' "$(basename $o .o)" "$vt" "$mul" "$calls"
done
