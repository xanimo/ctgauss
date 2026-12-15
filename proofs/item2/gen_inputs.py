# Inputs for the CT runs: every lg_sigma2 in 0..96 (plus two rejected values of
# lg) with edge pairs and pseudo-random pairs from shake256.
import hashlib, sys
mn, mx, top = -(1 << 63), (1 << 63) - 1, 1 << 62
edges = [(0, 0), (1, 0), (-1, -1), (mn, 0), (mn, mn), (mx, mx), (top, top - 1), (top, top),
         (-top, 1), (3, -4)]
xof = hashlib.shake_256(b"ctgauss ct inputs").digest(16 * 4 * 99)
def s64(b): return int.from_bytes(b, "little", signed=True)
k = 0
for lg in list(range(97)) + [97, 4294967295]:
    pairs = list(edges)
    for _ in range(4):
        pairs.append((s64(xof[16*k:16*k+8]), s64(xof[16*k+8:16*k+16]))); k += 1
    for a0, a1 in pairs:
        print(lg, a0, a1)
