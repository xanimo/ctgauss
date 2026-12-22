# Writes instrumented copies of src/ctgauss.c for CBMC. Each edit inserts a
# line after a unique anchor line of the original; nothing is deleted. Inserted
# lines are assertions, ghost captures, or havocs (assigning nondet values to a
# variable that the original just computed). A havoc over-approximates, so an
# assertion proved after it holds for whatever value the code really computed.
# usage: instrument.py <ctgauss.c> <outdir>
import os, sys

src = open(sys.argv[1]).read()
out = sys.argv[2]
os.makedirs(out, exist_ok=True)

PRELUDE = r'''

typedef unsigned __CPROVER_bitvector[768] bv;
limb nondet_limb(void);
static bv val(const limb* a, int n) { bv v = 0; for (int i = n - 1; i >= 0; i--) v = (v << LIMB_BITS) | (bv)a[i]; return v; }
static void havoc(limb* a, int n) { for (int i = 0; i < n; i++) a[i] = nondet_limb(); }
static bv g_S, g_A; static limb g_e, g_hi;

'''


def edit(text, anchor, insert):
    assert text.count(anchor) == 1, "anchor not unique: " + anchor
    return text.replace(anchor, anchor + "\n" + insert, 1)


def common(text):
    return edit(text, '#define NNUM (N256 + N128 + NLOG)', PRELUDE)


# ---- front of neg_log: bit length, normalisation, exponent, and the operands of z = |m-1|/(m+1).
# M is N if hi and 2N otherwise, so that m = M / 2^256, and the code's num and den are
# |M - O| 2^256 and M + O over the same factor (1 if hi, 2 otherwise).
f = common(src)
f = edit(f, 'static void neg_log(limb* L, const limb* S)\n{',
         '    g_S = val(S, N256);')
f = edit(f, '''        len ^= mask_of(bit) & (len ^ (limb)(i + 1));
    }''', '''    __CPROVER_assert(1 <= len && len <= 254 && (g_S >> (len - 1)) == 1, "len is the bit length of S");''')
f = edit(f, '''        select_limbs(N, mask_of((sh >> b) & 1), t, N, N256);
    }''', '''    __CPROVER_assert(val(N, N256 + 1) == (g_S << (256 - len)) && (val(N, N256 + 1) >> 255) == 1, "N = S << (256 - len), bit 255 set");''')
f = edit(f, '    limb e = 255 - len - hi;',
         '''    __CPROVER_assert(hi == (val(N, N256) >= ((bv)3 << 254)) && e <= 254 && e + len + hi == 255, "hi and e");''')
f = edit(f, '    add(den, N, one, N256 + 1);',
         '''    { bv M = hi ? val(N, N256) : 2 * val(N, N256), O = (bv)1 << 256, sc = hi ? 1 : 2;
      __CPROVER_assert(M == (g_S << (2 + e)), "m * 2^-e = S / 2^254 exactly (m = M / 2^256)");
      __CPROVER_assert(((bv)3 << 254) <= M && M < ((bv)3 << 255), "m in [3/4, 3/2)");
      __CPROVER_assert(hi == (M < O), "hi iff m < 1");
      __CPROVER_assert(sc * val(num, 2 * N256) == ((M >= O ? M - O : O - M) << 256), "num = |M - O| * 2^256 / sc");
      __CPROVER_assert(sc * val(den, N256 + 1) == M + O && (val(den, N256 + 1) >> (LIMB_BITS * (N256 + 1) - 1)) == 0, "den = (M + O) / sc, top bit clear"); }''')
open(os.path.join(out, "front.c"), "w").write(f)

# ---- back of neg_log: L = e * LN2 +- 2 acc, for any acc below 2^255
b = common(src)
b = edit(b, '    add(acc, acc, z, N256);',
         '''    havoc(acc, N256);
    g_A = val(acc, N256); g_e = e; g_hi = hi;
    __CPROVER_assume(g_A < ((bv)1 << 255));''')
b = edit(b, '    add(L, L, lnm, NLOG);',
         '''    { bv Mod = (bv)1 << (LIMB_BITS * NLOG), E2 = (bv)g_e * val(LN2, N256);
      __CPROVER_assert(val(L, NLOG) == (g_hi ? (E2 + 2 * g_A) % Mod : (E2 + Mod - 2 * g_A) % Mod), "L = e*LN2 + (hi ? 2acc : -2acc) mod 2^(W*NLOG)"); }''')
open(os.path.join(out, "back.c"), "w").write(b)

# ---- ctgauss_pair glue: acceptance, k, 6S, rounding and sign of the output
p = common(src)
p = edit(p, '        negate(m, mask_of(neg[i]), N128);',
         '''        { bv a = (bv)in[i][0] | ((bv)in[i][1] << 64);
          __CPROVER_assert(neg[i] == (limb)(a >> 127) && val(m, N128) == (neg[i] ? ((bv)1 << 128) - a : a),
                           "m = |a| (2^127 for the least a) and the sign bit"); }''')
p = edit(p, '    add(S, sq[0], sq[1], N256);',
         '''    havoc(S, N256); havoc(sq[0], N256); havoc(sq[1], N256);
    bv g_S0 = val(S, N256), g_q0 = val(sq[0], N256), g_q1 = val(sq[1], N256);''')
p = edit(p, '    S[0] |= accept ^ 1;',
         '''    __CPROVER_assert(accept == (g_S0 != 0 && g_S0 < ((bv)1 << 254)), "accept iff 0 < S < 2^254");
    __CPROVER_assert(accept ? (val(S, N256) == g_S0 && val(sq[0], N256) == g_q0 && val(sq[1], N256) == g_q1)
                            : (val(S, N256) == 1 && val(sq[0], N256) == 0 && val(sq[1], N256) == 0), "reject path uses S = 1, a = 0");''')
p = edit(p, '    sub(k, k, one, N128);',
         '''    __CPROVER_assert(val(k, N128) == ((bv)3 << (lg_sigma2 + 2)) - 1, "k = 12 * 2^lg - 1 = 6 * K");''')
p = edit(p, '    mul(den, S, N256, &six, 1);',
         '''    __CPROVER_assert(val(den, N256 + 1) == 6 * val(S, N256) && (val(den, N256 + 1) >> (LIMB_BITS * (N256 + 1) - 1)) == 0, "den = 6 S, top bit clear");''')
p = edit(p, '        isqrt(root, q);',
         '''        havoc(root, NROOT);
        bv g_R = val(root, NROOT);
        __CPROVER_assume(g_R < ((bv)1 << 190));''')
p = edit(p, '        out[i] = (int64_t)((n ^ sign) - sign);',
         '''        { bv up = (g_R + ((bv)1 << 127)) >> 128, dn = (g_R + ((bv)1 << 127) - 1) >> 128;
          __CPROVER_assert(neg[i] ? (out[i] == -(int64_t)dn) : (out[i] == (int64_t)up),
                           "out = floor(R/2^128 + 1/2) if a >= 0, else -ceil(R/2^128 - 1/2)"); }''')
open(os.path.join(out, "pair.c"), "w").write(p)
print("wrote front.c back.c pair.c")
