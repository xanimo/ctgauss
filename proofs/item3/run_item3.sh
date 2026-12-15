#!/bin/sh
# Item 3: exactness of the integer primitives.
# usage: ./run_item3.sh /path/to/ctgauss    (about 3 minutes)
CTG=${1:?ctgauss checkout}
echo "== layer 1: CBMC, bit-precise, every call-site size, both limb widths"
./run_linear.sh "$CTG"
echo "== layer 1 mutation controls (each must show failures=1)"
sed -e 's/== A + B \&\& c <= 1/== A + B + 1 \&\& c <= 1/' -e 's/(A + M - B) % M, "sub/(A + M - B + 1) % M, "sub/' \
    -e 's/: (A << s) % M), "shl/: (A << (s + 1)) % M), "shl/' -e 's/(bit ? A : B), "select/(bit ? B : A), "select/' \
    -e 's/(M - A) % M : A), "negate/(M - A) : A), "negate/' -e 's/((A << bits) + in) % M, "shl_in/((A << bits) + in), "shl_in/' \
    -e 's/(A >> pos) \& 3), "bits_at 2/(A >> (pos + 1)) \& 3), "bits_at 2/' linear_harness.c > mutant_harness.c
for cfg in 64:"" 32:"-U__SIZEOF_INT128__"; do
  lb=${cfg%%:*}; fl=${cfg#*:}
  goto-cc $fl -I "$CTG/include" -I "$CTG/src" mutant_harness.c -o mutant_l$lb.gb 2>/dev/null
  for h in h_add h_sub h_select h_negate h_shl h_shl_in h_bits; do
    echo "mutant limbs=$lb $h failures=$(cbmc mutant_l$lb.gb --function $h --unwind 700 2>&1 | grep -E 'exact|bits_at 2' | grep -c FAILURE)"
  done
done
echo "== no unsigned wrap in mul (C level), 1x1 and 2x2 limbs"
for cfg in 64:"" 32:"-U__SIZEOF_INT128__"; do
  lb=${cfg%%:*}; fl=${cfg#*:}
  goto-cc $fl -I "$CTG/include" -I "$CTG/src" mul_overflow_harness.c -o mo_l$lb.gb 2>/dev/null
  for h in h11 h22; do echo "limbs=$lb $h: $(cbmc mo_l$lb.gb --function $h --unsigned-overflow-check --unwind 5 --unwinding-assertions 2>&1 | tail -1)"; done
done
echo "== layer 2: inductive VCs for mul, mul_hi, divide, isqrt (Z3), recheck (cvc5)"
python3 -I inductive.py
./recheck_cvc5.sh
echo "== differential test of the real C primitives against Python integers"
gcc -O2 -I"$CTG/include" -I"$CTG/src" diff_prims.c -o diff64
gcc -O2 -U__SIZEOF_INT128__ -I"$CTG/include" -I"$CTG/src" diff_prims.c -o diff32
python3 -I diff_prims.py ./diff64 20000
python3 -I diff_prims.py ./diff32 20000
echo "== q bit assembly in the real divide loop, any ge sequence (CBMC, both call sites, both limb widths)"
python3 -I make_qbits.py "$CTG/src/ctgauss.c" > qbits.c; cp "$CTG/src/recip_table.h" .
for cfg in 64:"" 32:"-U__SIZEOF_INT128__"; do
  lb=${cfg%%:*}; fl=${cfg#*:}
  goto-cc $fl -I "$CTG/include" -I . qbits_harness.c -o qb.gb 2>/dev/null
  for h in h1 h2; do echo "limbs=$lb $h: $(cbmc qb.gb --function $h --unwind 600 --unwinding-assertions --slice-formula --object-bits 12 2>&1 | tail -1)"; done
done
rm -f qb.gb
echo "== the real divide and isqrt loop bodies against the transition relations inductive.py assumes (CBMC loop contracts)"
./run_steps.sh "$CTG"
