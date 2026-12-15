#!/bin/sh
# Reruns the whole audit. usage: ./run_all.sh /path/to/ctgauss
# needs the tools in SETUP.md. binsec over every lg takes about two hours on two cores;
# pass a shorter list as LGS="0 40 96" to sample.
CTG=$(cd "${1:?ctgauss checkout}" && pwd)
echo "ctgauss at $(git -C "$CTG" rev-parse HEAD)"
(cd item1 && ./run_item1.sh "$CTG")
(cd item2/binsec && eval $(opam env --switch=binsec) && ./run_binsec.sh "$CTG" "$LGS" > binsec_matrix.txt && ./summarise.sh binsec_matrix.txt)
(cd item2 && ./run_item2.sh "$CTG")
(cd item3 && ./run_item3.sh "$CTG")
(cd item4 && ./run_item4.sh "$CTG")
(cd item4/lean && lake build && lake env lean Check.lean)
(cd findings && ./run_residue.sh "$CTG")
