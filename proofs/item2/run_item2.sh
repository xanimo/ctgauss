#!/bin/sh
# Item 2: constant time on compiled binaries (gcc 13, clang 18, valgrind 3.22).
# usage: ./run_item2.sh /path/to/ctgauss     (about 25 minutes, mostly the lackey traces)
set -e
CTG=${1:?ctgauss checkout}
./build.sh "$CTG"
python3 -I gen_inputs.py > ct_inputs.txt
mkdir -p memcheck traces
# 2a. memcheck taint: a0, a1 undefined, every lg in 0..96 plus 97 and UINT_MAX
for b in bin/*.ct; do
  t=$(basename $b .ct)
  if valgrind -q --error-exitcode=1 --log-file=memcheck/log_$t.txt $b < ct_inputs.txt > memcheck/out_$t.txt; then e=0; else e=1; fi
  printf '%-34s exit=%d reports=%s\n' $t $e $(grep -c 'Conditional jump\|uninitialised value' memcheck/log_$t.txt)
done | sort > memcheck/summary.txt
cat memcheck/summary.txt
echo "distinct outputs across all 40 builds: $(cat memcheck/out_*.txt | md5sum >/dev/null; md5sum memcheck/out_*.txt | awk '{print $1}' | sort -u | wc -l)"
# 2b. variable-latency instruction scan
./scan_insns.sh | tee insn_scan.txt
# 2c. full instruction and data-address traces, 14 inputs per lg
for b in bin/*-baron.tr; do python3 -I trace_cmp.py $b 0 57 96 || true; done > traces/barrier_on.txt
for b in bin/*-baroff.tr; do python3 -I trace_cmp.py $b 57 || true; done > traces/barrier_off_lg57.txt
echo "barrier on, traces: $(grep -c ' same ' traces/barrier_on.txt) same, $(grep -c DIFFERENT traces/barrier_on.txt) different"
echo "barrier off, lg 57:"; awk '{print "  " $1, $5}' traces/barrier_off_lg57.txt
