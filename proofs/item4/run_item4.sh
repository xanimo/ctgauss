#!/bin/sh
# Item 4: error bound. usage: ./run_item4.sh /path/to/ctgauss   (about 4 minutes)
CTG=${1:?ctgauss checkout}
echo "== constants as compiled, exact rational checks"
for f in "" "-U__SIZEOF_INT128__"; do gcc -O2 $f -I"$CTG/include" -I"$CTG/src" dump_consts.c -o dc && python3 -I check_consts.py ./dc; done; rm -f dc
echo "== exact glue steps, CBMC on instrumented copies (asserts and havocs only)"
./run_glue.sh "$CTG"
echo "== glue mutants (each must show failures=1)"
./run_glue_mutants.sh "$CTG"
echo "== error-bound lemma chain (Z3 and exact rationals), cvc5 recheck of the solver VCs"
python3 -I error_bound.py
./recheck_cvc5.sh
echo "== measured delta_L of the real neg_log against mpmath at 1200 bits"
gcc -O2 -I"$CTG/include" -I"$CTG/src" neglog_driver.c -o nl64 && python3 -I measure_dl.py ./nl64 20000
gcc -O2 -U__SIZEOF_INT128__ -I"$CTG/include" -I"$CTG/src" neglog_driver.c -o nl32 && python3 -I measure_dl.py ./nl32 20000
rm -f nl64 nl32
echo "== lean model of the series and output against the C"
for f in "" "-U__SIZEOF_INT128__"; do gcc -O2 $f -I"$CTG/include" "$CTG/test/harness.c" "$CTG/src/ctgauss.c" -o mh && python3 -I model_diff.py ./mh 7 200000; done; rm -f mh
