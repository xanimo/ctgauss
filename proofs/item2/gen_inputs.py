# Inputs for the CT runs: every lg_sigma2 in 0..96 (plus two rejected values of
# lg) with edge pairs and pseudo-random pairs from shake256.
import hashlib, sys
mn, mx, top = -(1 << 127), (1 << 127) - 1, 1 << 126
edges = [(0, 0), (1, 0), (-1, -1), (mn, 0), (mn, mn), (mx, mx), (top, top - 1), (top, top),
         (-top, 1), (3, -4)]
xof = hashlib.shake_256(b"ctgauss ct inputs").digest(32 * 4 * 99)
def s128(b): return int.from_bytes(b, "little", signed=True)
def w(a): a &= (1 << 128) - 1; return "%d %d" % (a & (1 << 64) - 1, a >> 64)
k = 0
for lg in list(range(97)) + [97, 4294967295]:
    pairs = list(edges)
    for _ in range(4):
        pairs.append((s128(xof[32*k:32*k+16]), s128(xof[32*k+16:32*k+32]))); k += 1
    for a0, a1 in pairs:
        print(lg, w(a0), w(a1))
