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

typedef unsigned __CPROVER_bitvector[640] bv;
limb nondet_limb(void);
static bv val(const limb* a, int n) { bv v = 0; for (int i = n - 1; i >= 0; i--) v = (v << LIMB_BITS) | (bv)a[i]; return v; }
static void havoc(limb* a, int n) { for (int i = 0; i < n; i++) a[i] = nondet_limb(); }
static bv g_S, g_A; static limb g_e, g_hi;

'''


def edit(text, anchor, insert):
    assert text.count(anchor) == 1, "anchor not unique: " + anchor
    return text.replace(anchor, anchor + "\n" + insert, 1)


def common(text):
    return edit(text, '#define NNUM (2 * N128 + NLOG)', PRELUDE)


# ---- front of neg_log: bit length, normalisation, exponent, mantissa, z = |m-1|/(m+1) operands
f = common(src)
f = edit(f, 'static void neg_log(limb* L, const limb* S)\n{',
         '    g_S = val(S, N128);')
f = edit(f, '''        len ^= mask_of(bit) & (len ^ (limb)(i + 1));
    }''', '''    __CPROVER_assert(1 <= len && len <= 126 && (g_S >> (len - 1)) == 1, "len is the bit length of S");''')
f = edit(f, '''        select_limbs(N, mask_of((sh >> b) & 1), t, N, N128);
    }''', '''    __CPROVER_assert(val(N, N256) == (g_S << (128 - len)) && (val(N, N256) >> 127) == 1, "N = S << (128 - len), bit 127 set");''')
f = edit(f, '    limb e = 127 - len - hi;',
         '''    __CPROVER_assert(hi == (val(N, N256) >= ((bv)3 << 126)) && e <= 126 && e + len + hi == 127, "hi and e");''')
f = edit(f, '    select_limbs(m, mask_of(hi), t, m, N256);',
         '''    __CPROVER_assert(val(m, N256) == (g_S << (128 + e)), "m * 2^-e = S / 2^126 exactly (m in Q2.254)");
    __CPROVER_assert(((bv)3 << 252) <= val(m, N256) && val(m, N256) < ((bv)3 << 253), "m in [3/4, 3/2)");
    __CPROVER_assert(hi == (val(m, N256) < ((bv)1 << 254)), "hi iff m < 1");''')
f = edit(f, '    den[N256] = add(den, m, ONE, N256);',
         '''    { bv M = val(m, N256), O = (bv)1 << 254;
      __CPROVER_assert(val(num, 2 * N256) == ((M >= O ? M - O : O - M) << 256), "num = |m - 1| * 2^510");
      __CPROVER_assert(val(den, N256 + 1) == M + O && (val(den, N256 + 1) >> (LIMB_BITS * (N256 + 1) - 1)) == 0, "den = m + 1, top bit clear"); }''')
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
p = edit(p, '        neg[i] = (limb)(in[i] >> 63);',
         '''        __CPROVER_assert(mag == ((in[i] >> 63) ? (uint64_t)0 - in[i] : in[i]) && val(m, N64) == (bv)mag && neg[i] == (in[i] >> 63),
                         "mag = |a| (2^63 for INT64_MIN), its limbs, and the sign bit");''')
p = edit(p, '    add(S, sq[0], sq[1], N128);',
         '''    havoc(S, N128); havoc(sq[0], N128); havoc(sq[1], N128);
    bv g_S0 = val(S, N128), g_q0 = val(sq[0], N128), g_q1 = val(sq[1], N128);''')
p = edit(p, '    S[0] |= accept ^ 1;',
         '''    __CPROVER_assert(accept == (g_S0 != 0 && g_S0 < ((bv)1 << 126)), "accept iff 0 < S < 2^126");
    __CPROVER_assert(accept ? (val(S, N128) == g_S0 && val(sq[0], N128) == g_q0 && val(sq[1], N128) == g_q1)
                            : (val(S, N128) == 1 && val(sq[0], N128) == 0 && val(sq[1], N128) == 0), "reject path uses S = 1, a = 0");''')
p = edit(p, '    sub(k, k, one, N128);',
         '''    __CPROVER_assert(val(k, N128) == ((bv)3 << (lg_sigma2 + 2)) - 1, "k = 12 * 2^lg - 1 = 6 * K");''')
p = edit(p, '    mul(den, S, N128, &six, 1);',
         '''    __CPROVER_assert(val(den, N128 + 1) == 6 * val(S, N128) && (val(den, N128 + 1) >> (LIMB_BITS * (N128 + 1) - 1)) == 0, "den = 6 S, top bit clear");''')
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
