# Exact checks of the constants in the compiled code, with rational arithmetic only.
#   LN2 = floor(ln 2 * 2^256), using ln 2 = 2 atanh(1/3) = sum_k 2 / ((2k+1) 3^(2k+1))
#   (all terms positive; the tail after K terms is below 2 / ((2K+1) 3^(2K+1) (1 - 1/9))).
#   ONE = 2^254, RECIP[j] = floor(2^256 / (2j+1)) for 1 <= j <= 55 (RECIP[0] is never read).
#   The atanh tail after 55 terms for z < 1/5, and theta2 = ln2 * 2^256 - LN2.
# usage: check_consts.py <dump_consts binary>
import subprocess, sys
from fractions import Fraction as F
v = subprocess.run([sys.argv[1]], capture_output=True, text=True, check=True).stdout.split()
LN2, ONE, RECIP, TERMS = int(v[0], 16), int(v[1], 16), [int(h, 16) for h in v[2:-1]], int(v[-1])
ok = True
K = 300
lo = sum(F(2, (2 * k + 1) * 3 ** (2 * k + 1)) for k in range(K))
hi = lo + F(2, (2 * K + 1) * 3 ** (2 * K + 1)) / (1 - F(1, 9))
ok &= (lo * 2 ** 256).__floor__() == LN2 == (hi * 2 ** 256).__floor__()
print("LN2 == floor(ln2 * 2^256):", (lo * 2 ** 256).__floor__() == LN2 == (hi * 2 ** 256).__floor__())
th_lo, th_hi = lo * 2 ** 256 - LN2, hi * 2 ** 256 - LN2
print("theta2 = ln2*2^256 - LN2 in [%.12f, %.12f]" % (float(th_lo), float(th_hi)))
ok &= ONE == 1 << 254; print("ONE == 2^254:", ONE == 1 << 254)
r = all(RECIP[j] == (1 << 256) // (2 * j + 1) for j in range(1, TERMS + 1))
ok &= r and TERMS == 55; print("RECIP[j] == floor(2^256/(2j+1)) for j = 1..%d:" % TERMS, r)
# tail: sum_{k>=56} z^(2k+1)/(2k+1) <= z^113 / (113 (1 - z^2)) < (1/5)^113 / (113 * 24/25)
tail = F(1, 5) ** 113 / (113 * F(24, 25))
ok &= tail < F(1, 2 ** 268); print("atanh tail after 55 terms < 2^-268:", tail < F(1, 2 ** 268), "(bound = 2^%.2f)" % (tail.numerator.bit_length() - tail.denominator.bit_length()))
sys.exit(0 if ok else 1)
