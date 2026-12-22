# Writes steps.c: src/ctgauss.c with assertions inside the divide and isqrt loop
# bodies that check each iteration against the transition relation the Z3 models
# in inductive.py assume. Only assertions and ghost captures are added.
import sys
s = open(sys.argv[1]).read()
def rep(a, b):
    global s
    assert s.count(a) == 1, a
    s = s.replace(a, b)
rep('#define NNUM (N256 + N128 + NLOG)', '''#define NNUM (N256 + N128 + NLOG)
typedef unsigned __CPROVER_bitvector[768] bv;
static bv val(const limb* a, int n) { bv v = 0; for (int i = n - 1; i >= 0; i--) v = (v << LIMB_BITS) | (bv)a[i]; return v; }''')
# divide: rem' = (2 rem + bit) mod M; ge = [rem' >= den]; rem'' = ge ? rem' - den : rem'
rep('''    for (int i = LIMB_BITS * nn - 1; i >= 0; i--) {
        shl_in(rem, nd, 1, bits_at(num, i) & 1);
        const limb ge = 1 ^ sub(t, rem, den, nd);
        select_limbs(rem, mask_of(ge), t, rem, nd);''', '''    for (int i = LIMB_BITS * nn - 1; i >= 0; i--)
        __CPROVER_assigns(i, rem, t, __CPROVER_object_whole(q))
        __CPROVER_loop_invariant(-1 <= i && i < LIMB_BITS * nn)
        __CPROVER_decreases(i + 1)
    {
        const bv g_M = (bv)1 << (LIMB_BITS * nd), g_rem = val(rem, nd), g_den = val(den, nd);
        const bv g_bit = (val(num, nn) >> i) & 1;
        shl_in(rem, nd, 1, bits_at(num, i) & 1);
        const limb ge = 1 ^ sub(t, rem, den, nd);
        select_limbs(rem, mask_of(ge), t, rem, nd);
        { const bv r1 = (2 * g_rem + g_bit) % g_M;
          __CPROVER_assert(ge == (r1 >= g_den) && val(rem, nd) == (ge ? r1 - g_den : r1),
                           "divide step: rem = 2rem + bit, minus den iff that is >= den"); }''')
# isqrt: rem' = (4 rem + d) mod M; trial = (4 r + 1) mod M; ge = [rem' >= trial];
#        rem'' = ge ? rem' - trial : rem'; r' = (2 r + ge) mod M
rep('''    for (int i = LIMB_BITS * NROOT - 1; i >= 0; i--) {
        shl_in(rem, NROOT + 1, 2, bits_at(rad, 2 * i) & 3);''', '''    for (int i = LIMB_BITS * NROOT - 1; i >= 0; i--)
        __CPROVER_assigns(i, rem, r, trial, t)
        __CPROVER_loop_invariant(-1 <= i && i < LIMB_BITS * NROOT)
        __CPROVER_decreases(i + 1)
    {
        const bv g_M = (bv)1 << (LIMB_BITS * (NROOT + 1)), g_rem = val(rem, NROOT + 1), g_r = val(r, NROOT + 1);
        const bv g_d = (val(rad, 2 * NROOT) >> (2 * i)) & 3;
        shl_in(rem, NROOT + 1, 2, bits_at(rad, 2 * i) & 3);''')
rep('''        shl_in(r, NROOT + 1, 1, ge);
    }''', '''        shl_in(r, NROOT + 1, 1, ge);
        { const bv r1 = (4 * g_rem + g_d) % g_M, tr = (4 * g_r + 1) % g_M;
          __CPROVER_assert(ge == (r1 >= tr) && val(rem, NROOT + 1) == (ge ? r1 - tr : r1)
                           && val(r, NROOT + 1) == (2 * g_r + ge) % g_M,
                           "isqrt step: rem = 4rem + d, trial = 4r + 1, r = 2r + ge"); }
    }''')
sys.stdout.write(s)
