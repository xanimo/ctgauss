# Writes qbits.c: src/ctgauss.c with divide's comparison bit ge replaced by a nondet bit
# and a ghost accumulator; any ge sequence over-approximates the real one, so the
# assertion shows the q stores build sum ge_i 2^i for whatever the real ge bits are.
import sys
s = open(sys.argv[1]).read()
def rep(a, b):
    global s
    assert s.count(a) == 1, a
    s = s.replace(a, b)
rep('#define NNUM (N256 + N128 + NLOG)', '''#define NNUM (N256 + N128 + NLOG)
typedef unsigned __CPROVER_bitvector[768] bv;
limb nondet_limb(void);
static bv val(const limb* a, int n) { bv v = 0; for (int i = n - 1; i >= 0; i--) v = (v << LIMB_BITS) | (bv)a[i]; return v; }''')
rep('''    memset(q, 0, sizeof(limb) * (size_t)nn);
    for (int i = LIMB_BITS * nn - 1; i >= 0; i--) {''', '''    memset(q, 0, sizeof(limb) * (size_t)nn);
    bv g_Q = 0;
    for (int i = LIMB_BITS * nn - 1; i >= 0; i--) {''')
rep('''        const limb ge = 1 ^ sub(t, rem, den, nd);''', '''        (void)sub(t, rem, den, nd);
        const limb ge = nondet_limb() & 1;
        g_Q = (g_Q << 1) | (bv)ge;''')
rep('''    WIPE(rem);
    WIPE(t);
}''', '''    __CPROVER_assert(val(q, nn) == g_Q, "q holds sum ge_i 2^i");
    WIPE(rem);
    WIPE(t);
}''')
sys.stdout.write(s)
