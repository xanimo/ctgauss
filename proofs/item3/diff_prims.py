# Compares the real C primitives with Python integers on random and edge-case
# operands at every call-site size. usage: diff_prims.py <binary> <count>
import math, random, subprocess, sys
b, count = sys.argv[1], int(sys.argv[2])
rng = random.Random(20261215)
W = None
def limbs(x, n): return " ".join("%x" % ((x >> (W * i)) & ((1 << W) - 1)) for i in range(n))
def draw(bits):
    k = rng.randrange(6)
    if k == 0: return (1 << bits) - 1
    if k == 1: return rng.randrange(2)
    if k == 2: return 1 << rng.randrange(bits)
    if k == 3: return ((1 << bits) - 1) ^ (1 << rng.randrange(bits))
    return rng.getrandbits(rng.randrange(1, bits + 1))
W = int(subprocess.run([b], input="", capture_output=True, text=True).stdout.split()[0])
N = lambda bits: (bits + W - 1) // W
N128, N256 = N(128), N(256); NLOG = N256 + 1; NROOT = N(192); NNUM = N256 + N128 + NLOG
cases, expect = [], []
for _ in range(count):
    a, c = draw(W * N256), draw(W * N256)
    cases.append("mul %s %s" % (limbs(a, N256), limbs(c, N256))); expect.append(a * c)
    a, c = draw(W * (N256 + N128)), draw(W * NLOG)
    cases.append("mulnum %s %s" % (limbs(a, N256 + N128), limbs(c, NLOG))); expect.append(a * c)
    a, c = draw(W * N256), draw(W * N256)
    cases.append("mulhi %s %s" % (limbs(a, N256), limbs(c, N256))); expect.append((a * c) >> (W * N256))
    n, d = draw(W * 2 * N256), max(1, draw(W * (N256 + 1) - 1))   # top bit of den clear
    cases.append("div1 %s %s" % (limbs(n, 2 * N256), limbs(d, N256 + 1))); expect.append(n // d)
    n, d = draw(W * NNUM), max(1, draw(W * (N256 + 1) - 1))
    cases.append("div2 %s %s" % (limbs(n, NNUM), limbs(d, N256 + 1))); expect.append(n // d)
    r = draw(W * 2 * NROOT)
    cases.append("isqrt %s" % limbs(r, 2 * NROOT)); expect.append(math.isqrt(r))
out = subprocess.run([b], input="\n".join(cases) + "\n", capture_output=True, text=True, check=True).stdout.split("\n")[1:]
bad = 0
for line, case, e in zip(out, cases, expect):
    got = sum(int(h, 16) << (W * i) for i, h in enumerate(line.split()))
    if got != e:
        bad += 1
        if bad <= 3: print("MISMATCH", case.split()[0], hex(e), hex(got))
print("limbs=%d ops=%d mismatches=%d" % (W, len(cases), bad))
sys.exit(1 if bad else 0)
