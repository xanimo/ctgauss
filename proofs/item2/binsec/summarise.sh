#!/bin/sh
# Summarises a binsec_matrix.txt: per build, how many lg values were secure / insecure / unknown.
f=${1:-binsec_matrix.txt}
sed -E 's/-lg[0-9]+ / /' "$f" | awk '{split($2,a,"="); k=$1" "a[2]; n[k]++} END {for (k in n) print n[k], k}' | sort -k2
echo "unknown solver queries in any run: $(grep -c 'unknown_queries=[1-9]' "$f")"
