# Compare the harness with mpmath at 640 bits: check.py <harness> <pairs> <lg_sigma2>. needs mpmath.
import hashlib, math, subprocess, sys, time
import mpmath as mp

mp.mp.prec = 640


def ref(a0, a1, lg):
    x0 = mp.ldexp(mp.mpf(a0), -127)
    x1 = mp.ldexp(mp.mpf(a1), -127)
    s = x0 * x0 + x1 * x1
    if s <= 0 or s >= 1:
        return "R"
    cs2 = mp.mpf(1) / 6 - mp.ldexp(mp.mpf(1), lg + 1)
    sf = mp.sqrt(cs2 * mp.log(s) / s)
    return "%d %d" % tuple(int(mp.floor(sf * x + mp.mpf(0.5))) for x in (x0, x1))


def s128(b):
    return int.from_bytes(b, "little", signed=True)


def words(a):
    a &= (1 << 128) - 1
    return "%d %d" % (a & (1 << 64) - 1, a >> 64)


def main():
    binary, n, lg = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
    xof = hashlib.shake_256(b"ctgauss check" + bytes([lg])).digest(32 * n)
    pairs = [(s128(xof[32*i:32*i+16]), s128(xof[32*i+16:32*i+32])) for i in range(n)]
    top, mn, mx = 1 << 126, -(1 << 127), (1 << 127) - 1
    r2 = math.isqrt(1 << 253)  # largest r with 2 r^2 < 2^254
    edges = [(0, 0), (1, 0), (0, 1), (-1, 1), (0, -1), (3, -4), (top, top - 1), (-top, top - 1),
             (top, top), (mx, 0), (mn, 0), (mn, mn), (mx, mx), (mn + 1, 1), (0, mn + 1),
             (r2, r2 - 1), (r2, -r2), (r2 - 1, r2 - 1), (r2 + 1, -r2),
             (1 << 40, -(1 << 40)), (12345, -(1 << 126)), ((1 << 127) - 2, 1), (-(1 << 127) + 1, 0)]
    # every bit length of S, both halves of the mantissa range
    for k in range(0, 127):
        edges += [(1 << k, 0), (-(1 << k), 1 << k), ((1 << k) * 3 // 2 + 1, -1), (0, (1 << k) + k)]
    pairs += edges
    inp = "".join("%d %s %s\n" % (lg, words(a), words(b)) for a, b in pairs)
    t = time.time()
    got = subprocess.run([binary], input=inp, capture_output=True, text=True, check=True).stdout.split("\n")
    tc = time.time() - t
    bad = rej = 0
    for (a, b), g in zip(pairs, got):
        r = ref(a, b, lg)
        rej += r == "R"
        if r != g:
            bad += 1
            if bad < 10:
                print("MISMATCH", a, b, "got", g, "want", r)
    print(f"lg_sigma2={lg} pairs={len(pairs)} rejected={rej} mismatches={bad} harness={tc:.1f}s "
          f"({tc / len(pairs) * 1e6:.0f}us/pair)")
    sys.exit(bad != 0)


main()
