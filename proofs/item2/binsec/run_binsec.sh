#!/bin/sh
# Item 2 with Binsec/Rel 0.11.3 (checkct) and Bitwuzla 0.11.1.
# usage: ./run_binsec.sh /path/to/ctgauss [lg list]    (default: every lg in 0..96)
# TIMEOUT=600 stops a run after that many seconds and leaves its status empty.
CTG=${1:?ctgauss checkout}; LGS=${2:-$(seq 0 96)}; [ -n "$LGS" ] || LGS=$(seq 0 96)
mkdir -p bin logs
grep -v '__asm__("" : "+r"(bit) :);' "$CTG/src/ctgauss.c" > ctgauss_nobarrier.c
cp "$CTG/src/recip_table.h" .
check() {  # $1 binary, $2 script; prints status line and check counts
  r=$(timeout ${TIMEOUT:-0} binsec -sse -checkct -sse-script $2 -smt-solver bitwuzla -sse-depth 1000000000 $1 2>&1 | tee logs/$(basename $1).log)
  st=$(echo "$r" | grep -o 'Program status is : [a-z]*' | awk '{print $NF}')
  cf=$(echo "$r" | grep -o '[0-9]* / [0-9]* control flow checks pass')
  ma=$(echo "$r" | grep -o '[0-9]* / [0-9]* memory access checks pass')
  un=$(echo "$r" | grep -A3 'Satisfiability queries' | grep -o 'unknown *[0-9]*' | awk '{print $2}')
  echo "$(basename $1) status=$st cf=[$cf] mem=[$ma] unknown_queries=${un:-0}"
}
for cc in ${CCS:-gcc clang}; do for opt in ${OPTS:-O1 O2 O3 Os O2:-march=x86-64-v3}; do opt=$(echo "$opt" | tr : " "); for limbs in 64 32; do for bar in on off; do
  src="$CTG/src/ctgauss.c"; [ $bar = off ] && src=ctgauss_nobarrier.c
  lf=""; [ $limbs = 32 ] && lf="-U__SIZEOF_INT128__"
  tag=$(echo "$cc-$opt-l$limbs-bar$bar" | tr -d ' =' | tr -s '-')
  $cc -std=c99 -$opt $lf -I"$CTG/include" -c $src -o bin/$tag.o 2>/dev/null
  lgs=$LGS; [ $bar = off ] && lgs=40
  for lg in $lgs; do
    gcc -O1 -static -fno-builtin -DLG=$lg -I"$CTG/include" harness.c bin/$tag.o -o bin/$tag-lg$lg
    check bin/$tag-lg$lg checkct.cfg
    rm -f bin/$tag-lg$lg
  done
  [ $bar = on ] && { gcc -O1 -static -fno-builtin -DLG=40 -I"$CTG/include" harness_stream.c bin/$tag.o -o bin/$tag-stream-lg40; check bin/$tag-stream-lg40 checkct_stream.cfg; }
done; done; done; done
