# Runs one ctgauss_pair call per input under valgrind lackey, cuts the trace
# between trace_begin and trace_end, and hashes every instruction address and
# every load/store/modify address and size. Equal hashes mean the same control
# flow and the same memory addresses for every input tried.
# usage: python3 -I trace_cmp.py <binary.tr> <lg> [<lg> ...]
import hashlib, os, subprocess, sys, tempfile
BASE = 0x108000  # valgrind maps PIE executables here
def sym(binary, name):
    for line in subprocess.run(["nm", binary], capture_output=True, text=True).stdout.splitlines():
        f = line.split()
        if len(f) == 3 and f[2] == name:
            return int(f[0], 16) + BASE
    raise SystemExit("no symbol " + name)
mn, mx, top = -(1 << 127), (1 << 127) - 1, 1 << 126
pairs = [(0, 0), (1, 0), (-1, -1), (mn, 0), (mn, mn), (mx, mx), (top, top - 1), (top, top),
         (-top, 1), (3, -4), (123456789, -987654321), ((1 << 126) + (1 << 125), -(1 << 125)),
         (120306942780085157356229283327462931285, -120306942780085157356229283327462931284),
         ((1 << 126) - 1, -1), (2**104, 2**105), (-(2**64), 2**64 - 1)]
def w(a): a &= (1 << 128) - 1; return "%d %d" % (a & (1 << 64) - 1, a >> 64)
binary = sys.argv[1]
begin, end = sym(binary, "trace_begin"), sym(binary, "trace_end")
fd, log = tempfile.mkstemp(); os.close(fd)
ok = True
for lg in sys.argv[2:]:
    seen = {}
    for a0, a1 in pairs:
        subprocess.run(["valgrind", "--tool=lackey", "--trace-mem=yes", "--log-file=" + log, binary],
                       input="%s %s %s\n" % (lg, w(a0), w(a1)), capture_output=True, text=True, check=True)
        h, on, n = hashlib.sha256(), False, 0
        with open(log) as f:
            for line in f:
                if line.startswith("I "):
                    addr = int(line[3:].split(",")[0], 16)
                    if addr == begin: on = True
                    elif addr == end: on = False; break
                if on:
                    h.update(line.encode()); n += 1
        seen.setdefault((h.hexdigest()[:16], n), []).append((a0, a1))
    status = "same" if len(seen) == 1 else "DIFFERENT"
    ok &= len(seen) == 1
    print("%s lg=%s inputs=%d distinct_traces=%d %s %s" % (os.path.basename(binary), lg, len(pairs), len(seen), status,
          " ".join("%s:%d" % k for k in seen)))
os.unlink(log)
sys.exit(0 if ok else 1)
