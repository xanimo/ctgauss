# python copy of the lean model (Horner.lean, NegLog.lean, Main.lean) against the C.
# usage: model_diff.py <test/harness binary> <seed> <cases>
import random, subprocess, sys
from math import isqrt
B = 1 << 256; O = 1 << 254
LN2 = 0xb17217f7d1cf79abc9e3b39803f2f6af40f343267298b62d8a0d175b8baafa2b
R = lambda j: B // (2 * j + 1)
def hor(Wv):
    acc = R(55)
    for n in range(54): acc = acc * Wv // B + R(54 - n)
    return acc
def Aof(Z):
    Wv = Z * Z // B
    return Z + Z * (hor(Wv) * Wv // B) // B
def model(a0, a1, lg):
    mag = [abs(a0), abs(a1)]; sq = [m * m for m in mag]; Sv = sq[0] + sq[1]
    if not (0 < Sv < 1 << 126): return None
    ln = Sv.bit_length(); N = Sv << (128 - ln); hi = (N >> 126) & 1; e = 127 - ln - hi
    M = Sv << (128 + e)
    assert 3 * O <= 4 * M and 2 * M < 3 * O and e <= 126 and (M >= O or e <= 125) and (M < O or e >= 1)
    Z = (M - O if O <= M else O - M) * B // (M + O); A = Aof(Z)
    L = e * LN2 + 2 * A if M < O else e * LN2 - 2 * A
    assert L >= 0
    k = 3 * 2 ** (lg + 2) - 1; out = []
    for a, s in zip((a0, a1), sq):
        r = isqrt(s * k * L // (6 * Sv))
        out.append((r + (1 << 127)) >> 128 if a >= 0 else -((r + (1 << 127) - 1) >> 128))
    return out
random.seed(int(sys.argv[2])); n = int(sys.argv[3]); cases = []
edge = [0, 1, -1, 2, 3, -3, 2**62, -2**62, 2**63 - 1, -2**63, 2**62 + 1, 6521908912666391106, -6521908912666391106, 2**31, 2**32 - 1]
for lg in (0, 1, 14, 40, 80, 95, 96):
    for a in edge:
        for b in edge: cases.append((lg, a, b))
while len(cases) < n:
    lg = random.randrange(97); bits = random.choice([64, 64, 64, 63, 48, 33, 20, 8, 3])
    f = lambda: random.randrange(-(1 << (bits - 1)), 1 << (bits - 1))
    cases.append((lg, f(), f()))
inp = "".join("%d %d %d\n" % c for c in cases)
got = subprocess.run([sys.argv[1]], input=inp, capture_output=True, text=True).stdout.split("\n")
bad = acc = 0
for c, g in zip(cases, got):
    m = model(c[1], c[2], c[0]); acc += m is not None
    if ("R" if m is None else "%d %d" % tuple(m)) != g:
        bad += 1; print("MISMATCH", c, m, g) if bad < 5 else None
print("%d cases, %d accepted, %d mismatches" % (len(cases), acc, bad))
