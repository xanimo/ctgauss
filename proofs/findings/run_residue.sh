#!/bin/sh
# Finding 1: secret words left in dead stack after ctgauss_pair returns.
# usage: ./run_residue.sh /path/to/ctgauss
CTG=${1:?ctgauss checkout}
gcc -O2 -I"$CTG/include" residue.c empty_pair.c -o r && printf "empty ctgauss_pair: " && ./r
cp "$CTG/src/recip_table.h" .
# control: the wipe of the two squares removed
grep -v '^    WIPE(sq);$' "$CTG/src/ctgauss.c" > nowipe_ctgauss.c
[ $(diff "$CTG/src/ctgauss.c" nowipe_ctgauss.c | grep -c '^<') = 1 ] || exit 1
for src in "$CTG/src/ctgauss.c" nowipe_ctgauss.c; do
 for cc in gcc clang; do for o in O1 O2 O3 Os; do for lf in "" "-U__SIZEOF_INT128__"; do
  $cc -std=c99 -$o $lf -I"$CTG/include" -c $src -o r.o 2>/dev/null
  gcc -O2 -I"$CTG/include" residue.c r.o -o r
  printf "%-18s %-6s %-3s limbs=%s pair:   " $(basename $src) $cc $o $([ -z "$lf" ] && echo 64 || echo 32); ./r
  gcc -O2 -DSTREAM -I"$CTG/include" residue.c r.o -o r
  printf "%-18s %-6s %-3s limbs=%s stream: " $(basename $src) $cc $o $([ -z "$lf" ] && echo 64 || echo 32); ./r
 done; done; done
done
rm -f r r.o nowipe_ctgauss.c recip_table.h
