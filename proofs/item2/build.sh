#!/bin/sh
# Builds every compiler x flags x limb size x barrier variant into bin/.
# usage: ./build.sh /path/to/ctgauss
set -e
CTG=${1:?ctgauss checkout}
mkdir -p bin src_nobarrier
# the only change: drop the empty asm in mask_of
grep -v '__asm__("" : "+r"(bit) :);' "$CTG/src/ctgauss.c" > src_nobarrier/ctgauss.c
cp "$CTG/src/recip_table.h" src_nobarrier/
[ $(diff "$CTG/src/ctgauss.c" src_nobarrier/ctgauss.c | grep -c '^<') = 1 ]
for cc in gcc clang; do
 for opt in O1 O2 O3 Os "O2 -march=x86-64-v3"; do
  for limbs in 64 32; do
   for bar in on off; do
    src="$CTG/src/ctgauss.c"; [ $bar = off ] && src=src_nobarrier/ctgauss.c
    lflag=""; [ $limbs = 32 ] && lflag="-U__SIZEOF_INT128__"
    tag=$(echo "$cc-$opt-l$limbs-bar$bar" | tr -d ' =' | tr -s '-')
    $cc -std=c99 -$opt $lflag -I"$CTG/include" -I"$(dirname $src)" -c $src -o bin/$tag.o 2>/dev/null
    $cc -O1 -g -DCT_CHECK -I"$CTG/include" ct_harness.c bin/$tag.o -o bin/$tag.ct
    $cc -O1 -DTRACE_ONE -I"$CTG/include" ct_harness.c bin/$tag.o -o bin/$tag.tr
   done
  done
 done
done
ls bin/*.o | wc -l
