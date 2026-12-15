#!/bin/sh
# Finding: a0 and a1 remain in dead stack after ctgauss_pair returns.
# usage: ./run_residue.sh /path/to/ctgauss
CTG=${1:?ctgauss checkout}
gcc -O2 -I"$CTG/include" residue.c empty_pair.c -o r && printf "control (empty ctgauss_pair): "; ./r
for cc in gcc clang; do for o in O1 O2 O3 Os; do for lf in "" "-U__SIZEOF_INT128__"; do
  $cc -std=c99 -$o $lf -I"$CTG/include" -c "$CTG/src/ctgauss.c" -o r.o 2>/dev/null
  gcc -O2 -I"$CTG/include" residue.c r.o -o r
  printf "%-6s %-3s limbs=%s: " $cc $o $([ -z "$lf" ] && echo 64 || echo 32); ./r
done; done; done
for cc in gcc clang; do $cc -std=c99 -O2 -I"$CTG/include" -c "$CTG/src/ctgauss.c" -o r.o; gcc -O2 -I"$CTG/include" residue_stream.c r.o -o r; printf "%-6s O2 from_stream: " $cc; ./r; done
# with the fix: in[] non-const and wiped
sed 's/const uint64_t in\[2\] = {(uint64_t)a0, (uint64_t)a1};/uint64_t in[2] = {(uint64_t)a0, (uint64_t)a1};/; s/    const int ok = accept != 0;/    const int ok = accept != 0;\n    WIPE(in);/' "$CTG/src/ctgauss.c" > fixed_ctgauss.c
cp "$CTG/src/recip_table.h" .
for cc in gcc clang; do for o in O1 O2 O3 Os; do
  $cc -std=c99 -$o -I"$CTG/include" -c fixed_ctgauss.c -o r.o; gcc -O2 -I"$CTG/include" residue.c r.o -o r
  printf "%-6s %-3s with WIPE(in): " $cc $o; ./r
done; done
rm -f r r.o fixed_ctgauss.c recip_table.h
