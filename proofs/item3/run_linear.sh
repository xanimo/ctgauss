#!/bin/sh
# usage: run_linear.sh <ctgauss checkout>
CTG=${1:?}
for cfg in 64:"" 32:"-U__SIZEOF_INT128__"; do
  lb=${cfg%%:*}; fl=${cfg#*:}
  goto-cc $fl -I "$CTG/include" -I "$CTG/src" linear_harness.c -o linear_l$lb.gb 2>/dev/null
  for h in h_add h_sub h_select h_negate h_shl h_shl_in h_bits; do
    cbmc linear_l$lb.gb --function $h --unwind 800 --unwinding-assertions --bounds-check \
      --pointer-check --undefined-shift-check --signed-overflow-check > linear_l${lb}_$h.log 2>&1
    echo "limbs=$lb $h: $(grep -E '^\*\* [0-9]+ of' linear_l${lb}_$h.log) $(tail -1 linear_l${lb}_$h.log)"
  done
done
