#!/bin/sh
# CBMC loop contracts on the real divide and isqrt loops: one arbitrary iteration
# from any state satisfies the transition relation inductive.py assumes.
# usage: run_steps.sh <ctgauss checkout>
CTG=${1:?}
python3 -I make_steps.py "$CTG/src/ctgauss.c" > steps.c; cp "$CTG/src/recip_table.h" .
for cfg in 64:"" 32:"-U__SIZEOF_INT128__"; do
  lb=${cfg%%:*}; fl=${cfg#*:}
  for h in d1 d2 s1; do
    goto-cc $fl --function $h -I "$CTG/include" -I . steps_harness.c -o st.gb 2>/dev/null
    # the helpers' own short loops (at most 18 iterations) are unwound first, with unwinding assertions
    goto-instrument --unwindset shl_in.0:20,select_limbs.0:20,sub.0:20,val.0:20 --unwinding-assertions st.gb st_u.gb >/dev/null 2>&1
    goto-instrument --dfcc $h --apply-loop-contracts st_u.gb st_d.gb > /dev/null 2>&1
    cbmc st_d.gb --unwind 20 --unwinding-assertions --object-bits 12 > steps_l${lb}_$h.log 2>&1
    echo "limbs=$lb $h: $(grep -E '^\*\* [0-9]+ of' steps_l${lb}_$h.log) $(tail -1 steps_l${lb}_$h.log)"
    grep -E 'step:|FAILURE' steps_l${lb}_$h.log | sed 's/^/   /' | sort -u | head -4
  done
done
rm -f st.gb st_u.gb st_d.gb
