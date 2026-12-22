#!/bin/sh
# usage: run_glue.sh <ctgauss checkout>
CTG=${1:?}
python3 -I instrument.py "$CTG/src/ctgauss.c" inst > /dev/null
for v in front back pair; do diff "$CTG/src/ctgauss.c" inst/$v.c | grep -c '^<' | grep -qx 0 || echo "instrumentation removed lines from $v.c"; done
cp "$CTG/src/recip_table.h" inst/
for cfg in 64:"" 32:"-U__SIZEOF_INT128__"; do
  lb=${cfg%%:*}; fl=${cfg#*:}
  for v in front:h_neglog back:h_neglog pair:h_pair; do
    var=${v%%:*}; fn=${v#*:}
    goto-cc $fl -I "$CTG/include" -Iinst -DVARIANT="\"$var.c\"" glue_harness.c -o g.gb 2>/dev/null
    cbmc g.gb --function $fn --unwind 720 --unwinding-assertions --slice-formula --object-bits 12 > glue_l${lb}_$var.log 2>&1
    echo "limbs=$lb $var: $(grep -E '^\*\* [0-9]+ of' glue_l${lb}_$var.log) $(tail -1 glue_l${lb}_$var.log)"
    grep -E 'FAILURE' glue_l${lb}_$var.log | head -5
  done
done
rm -f g.gb
