# Measures delta_L = L - (-ln s) * 2^256 for the real neg_log, with mpmath at
# 1200 bits as the reference. usage: measure_dl.py <driver> <count>
import random, subprocess, sys
import mpmath as mp
mp.mp.prec = 1200
drv, count = sys.argv[1], int(sys.argv[2])
rng = random.Random(7)
Ss = [1, 2, 3, (1 << 254) - 1, 1 << 253, 3 << 252, (3 << 252) - 1, (3 << 252) + 1]
for k in range(1, 254):
    Ss += [1 << k, (3 << (k - 1)), (3 << (k - 1)) - 1, (1 << k) - 1]
while len(Ss) < count:
    Ss.append(rng.getrandbits(rng.randrange(1, 255)) % ((1 << 254) - 1) + 1)
out = subprocess.run([drv], input="\n".join("%x" % S for S in Ss) + "\n", capture_output=True, text=True, check=True).stdout.split()
worst_lo, worst_hi = mp.mpf(0), mp.mpf(0)
for S, h in zip(Ss, out):
    L = int(h, 16)
    d = L - (-mp.log(mp.mpf(S) / mp.mpf(2) ** 254)) * mp.mpf(2) ** 256
    worst_lo, worst_hi = min(worst_lo, d), max(worst_hi, d)
print("S tried: %d   delta_L in [%s, %s] ulps of 2^-256" % (len(Ss), mp.nstr(worst_lo, 6), mp.nstr(worst_hi, 6)))
