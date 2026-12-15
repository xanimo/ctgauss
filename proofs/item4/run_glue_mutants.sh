#!/bin/sh
# Each mutant weakens or breaks one assertion in instrument.py; each must FAIL.
CTG=${1:?}
cp "$CTG/src/recip_table.h" inst/ 2>/dev/null
mut() {  # $1 sed expression, $2 variant, $3 harness function, $4 label
  sed "$1" instrument.py > /tmp/inst_mut.py
  python3 -I /tmp/inst_mut.py "$CTG/src/ctgauss.c" inst_mut > /dev/null; cp "$CTG/src/recip_table.h" inst_mut/
  goto-cc -I "$CTG/include" -Iinst_mut -DVARIANT="\"$2.c\"" glue_harness.c -o gm.gb 2>/dev/null
  r=$(cbmc gm.gb --function $3 --unwind 600 --slice-formula --object-bits 12 2>&1 | grep -c FAILURE)
  echo "mutant [$4] failures=$r"
}
mut 's/(g_S >> (len - 1)) == 1/(g_S >> len) == 1/' front h_neglog "bit length off by one"
mut 's/(g_S << (128 + e))/(g_S << (127 + e))/' front h_neglog "mantissa scale"
mut 's/hi == (val(m, N256) < ((bv)1 << 254))/hi == (val(m, N256) <= ((bv)1 << 254))/' front h_neglog "hi at m = 1"
mut 's/(M >= O ? M - O : O - M) << 256/(M - O) << 256/' front h_neglog "num without abs"
mut 's/(E2 + 2 \* g_A) % Mod : (E2 + Mod - 2 \* g_A)/(E2 + 2 * g_A) % Mod : (E2 + Mod + 2 * g_A)/' back h_neglog "sign of ln m"
mut 's/g_S0 < ((bv)1 << 126)), "accept/g_S0 <= ((bv)1 << 126)), "accept/' pair h_pair "accept boundary"
mut 's/((bv)3 << (lg_sigma2 + 2)) - 1/((bv)3 << (lg_sigma2 + 2))/' pair h_pair "k"
mut 's/out\[i\] == -(int64_t)dn/out[i] == -(int64_t)up/' pair h_pair "negative rounding"
rm -rf inst_mut gm.gb /tmp/inst_mut.py
