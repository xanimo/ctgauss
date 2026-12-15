#!/bin/sh
# Item 1: memory safety and absence of UB, CBMC 6.4.1.
# usage: ./run_item1.sh /path/to/ctgauss    (run from this directory)
set -e
CTG=${1:?path to ctgauss checkout}
CHECKS="--bounds-check --pointer-check --pointer-overflow-check --pointer-primitive-check \
 --signed-overflow-check --undefined-shift-check --div-by-zero-check --float-overflow-check \
 --nan-check --enum-range-check"
OPTS="--unwind 600 --unwinding-assertions --slice-formula --object-bits 12"
summ() { echo "$1: $(grep -E '^\*\* [0-9]+ of [0-9]+ failed' $2) $(tail -1 $2)"; }

# 1a. ctgauss_pair, 64-bit limbs (the x86_64 and aarch64 branch of the #if), LP64
cbmc pair_harness.c -I "$CTG/include" -I "$CTG/src" -DEXPECT_LIMB_BITS=64 \
  --function harness $CHECKS $OPTS > pair_x86_64.log 2>&1 || true
summ "pair 64-bit limbs LP64" pair_x86_64.log

# 1b. ctgauss_pair, 32-bit limbs on LP64 (riscv64, ppc64 and similar)
goto-cc -U__SIZEOF_INT128__ -I "$CTG/include" -I "$CTG/src" -DEXPECT_LIMB_BITS=32 \
  pair_harness.c -o pair_lp64_l32.gb 2>/dev/null
cbmc pair_lp64_l32.gb --function harness $CHECKS $OPTS > pair_lp64_l32.log 2>&1 || true
summ "pair 32-bit limbs LP64" pair_lp64_l32.log

# 1c. ctgauss_pair, 32-bit limbs on ILP32 (i386). No i386 multilib here, so the
# x86_64 glibc headers are used with an empty gnu/stubs-32.h; __WORDSIZE follows -m32.
goto-cc -m32 -I stubinc -isystem /usr/include/x86_64-linux-gnu -I "$CTG/include" -I "$CTG/src" \
  -DEXPECT_LIMB_BITS=32 pair_harness.c -o pair_ilp32.gb
cbmc pair_ilp32.gb -I "$PWD/stubinc" -I /usr/include/x86_64-linux-gnu --function harness \
  $CHECKS $OPTS > pair_ilp32.log 2>&1 || true
summ "pair 32-bit limbs ILP32" pair_ilp32.log

# 1d. negative control: cutting the 576-iteration divide loop must fail
cbmc pair_harness.c -I "$CTG/include" -I "$CTG/src" -DEXPECT_LIMB_BITS=64 --function harness \
  $CHECKS --unwind 575 --unwinding-assertions --slice-formula --object-bits 12 > neg_unwind575.log 2>&1 || true
echo "negative control (expect divide.unwind FAILURE): $(grep -E 'unwind.*FAILURE' neg_unwind575.log)"

# 1e. ctgauss_from_stream with loop contracts (unbounded iterations), ctgauss_pair stubbed
python3 -I make_contracts.py "$CTG/src/ctgauss.c" > ctgauss_contracts.c
goto-cc --function harness -I "$CTG/include" -I "$CTG/src" stream_harness.c -o stream.gb
goto-instrument --dfcc harness --apply-loop-contracts stream.gb stream_dfcc.gb > /dev/null 2>&1
cbmc stream_dfcc.gb --bounds-check --pointer-check --pointer-overflow-check --pointer-primitive-check \
  --signed-overflow-check --undefined-shift-check --div-by-zero-check --unsigned-overflow-check \
  --object-bits 12 > stream.log 2>&1 || true
summ "from_stream (loop contracts)" stream.log
cbmc stream_dfcc.gb --conversion-check --object-bits 12 > stream_conversion.log 2>&1 || true
echo "from_stream conversion check (implementation-defined casts, expect 4 FAILURE):"; grep FAILURE stream_conversion.log | sed 's/^/  /'

# 1f. vacuity: a successful call must be reachable under the harness assumptions
goto-cc --function harness -DVACUITY -I "$CTG/include" -I "$CTG/src" stream_harness.c -o stream_vac.gb
goto-instrument --dfcc harness --apply-loop-contracts stream_vac.gb stream_vac_dfcc.gb > /dev/null 2>&1
cbmc stream_vac_dfcc.gb --object-bits 12 > stream_vacuity.log 2>&1 || true
echo "vacuity (expect FAILURE): $(grep 'vacuity' stream_vacuity.log | sed 's/.*: //')"

# the annotated copy must differ from the source only by contracts and the STREAM_PROOF guard
diff "$CTG/src/ctgauss.c" ctgauss_contracts.c > contracts.diff || true
