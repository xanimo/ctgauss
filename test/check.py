# Compare the harness with mpmath at 256 bits: check.py <harness> <pairs> <lg_sigma2>. needs mpmath.
import hashlib, subprocess, sys, time
import mpmath as mp

mp.mp.prec = 256


def ref(a0, a1, lg):
    x0 = mp.ldexp(mp.mpf(a0), -63)
    x1 = mp.ldexp(mp.mpf(a1), -63)
    s = x0 * x0 + x1 * x1
    if s <= 0 or s >= 1:
        return "R"
    cs2 = mp.mpf(1) / 6 - mp.ldexp(mp.mpf(1), lg + 1)
    sf = mp.sqrt(cs2 * mp.log(s) / s)
    return "%d %d" % tuple(int(mp.floor(sf * x + mp.mpf(0.5))) for x in (x0, x1))


def s64(b):
    return int.from_bytes(b, "little", signed=True)


def main():
    binary, n, lg = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
    xof = hashlib.shake_256(b"ctgauss check" + bytes([lg])).digest(16 * n)
    pairs = [(s64(xof[16*i:16*i+8]), s64(xof[16*i+8:16*i+16])) for i in range(n)]
    top, mn, mx = 1 << 62, -(1 << 63), (1 << 63) - 1
    edges = [(0, 0), (1, 0), (0, 1), (-1, 1), (0, -1), (3, -4), (top, top - 1), (-top, top - 1),
             (top, top), (mx, 0), (mn, 0), (mn, mn), (mx, mx), (mn + 1, 1), (0, mn + 1),
             (6521908912666391106, 6521908912666391105), (6521908912666391106, -6521908912666391106),
             (1 << 40, -(1 << 40)), (12345, -(1 << 62)), ((1 << 63) - 2, 1), (-(1 << 63) + 1, 0)]
    # every bit length of S, both halves of the mantissa range
    for k in range(0, 63):
        edges += [(1 << k, 0), (-(1 << k), 1 << k), ((1 << k) * 3 // 2 + 1, -1), (0, (1 << k) + k)]
    pairs += edges
    inp = "".join("%d %d %d\n" % (lg, a, b) for a, b in pairs)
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
