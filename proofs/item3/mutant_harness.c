/* CBMC: bit-precise exactness of the linear primitives at every size and
 * aliasing pattern used in ctgauss.c, for all inputs. bv is a 640-bit
 * unsigned integer, wide enough for every operand (at most 576 bits). */
#include "ctgauss.c"

typedef unsigned __CPROVER_bitvector[640] bv;
limb nondet_limb(void);
unsigned int nondet_uint(void);

static bv val(const limb* a, int n)
{
    bv v = 0;
    for (int i = n - 1; i >= 0; i--) v = (v << LIMB_BITS) | (bv)a[i];
    return v;
}
static bv pow2(unsigned k) { return (bv)1 << k; }
static void fill(limb* a, int n) { for (int i = 0; i < n; i++) a[i] = nondet_limb(); }

#define MAXL 20

/* add: r = a + b mod B^n and the return is the carry; ALIAS 1 means r == a */
static void check_add(int n, int alias)
{
    limb a[MAXL], b[MAXL], r[MAXL];
    fill(a, n); fill(b, n);
    bv A = val(a, n), B = val(b, n);
    limb* rp = alias ? a : r;
    limb c = add(rp, a, b, n);
    __CPROVER_assert(val(rp, n) + ((bv)c << (LIMB_BITS * n)) == A + B + 1 && c <= 1, "add exact");
}
/* sub: r = a - b mod B^n and the return is 1 iff a < b */
static void check_sub(int n, int alias)
{
    limb a[MAXL], b[MAXL], r[MAXL];
    fill(a, n); fill(b, n);
    bv A = val(a, n), B = val(b, n);
    limb* rp = alias ? a : r;
    limb c = sub(rp, a, b, n);
    bv M = pow2(LIMB_BITS * n);
    __CPROVER_assert(c == (A < B) && val(rp, n) == (A + M - B + 1) % M, "sub exact");
}
/* select_limbs: r = mask ? a : b for mask in {0, all ones}; ALIAS 1 means r == b */
static void check_select(int n, int alias)
{
    limb a[MAXL], b[MAXL], r[MAXL];
    fill(a, n); fill(b, n);
    bv A = val(a, n), B = val(b, n);
    limb bit = nondet_limb() & 1, mask = mask_of(bit);
    __CPROVER_assert(mask == (bit ? ~(limb)0 : 0), "mask_of");
    limb* rp = alias ? b : r;
    select_limbs(rp, mask, a, b, n);
    __CPROVER_assert(val(rp, n) == (bit ? B : A), "select exact");
}
/* negate: a = mask ? -a mod B^n : a */
static void check_negate(int n)
{
    limb a[MAXL];
    fill(a, n);
    bv A = val(a, n), M = pow2(LIMB_BITS * n);
    limb bit = nondet_limb() & 1;
    negate(a, mask_of(bit), n);
    __CPROVER_assert(val(a, n) == (bit ? (M - A) : A), "negate exact");
}
/* shl: r = a * 2^s mod B^n for every s below 2^20 (callers use at most 127) */
static void check_shl(int n)
{
    limb a[MAXL], r[MAXL];
    fill(a, n);
    unsigned s = nondet_uint();
    __CPROVER_assume(s < (1u << 20));
    bv A = val(a, n), M = pow2(LIMB_BITS * n);
    shl(r, a, n, s);
    __CPROVER_assert(val(r, n) == (s >= LIMB_BITS * n ? 0 : (A << (s + 1)) % M), "shl exact");
}
/* shl_in: a = a * 2^bits + in mod B^n for bits in {1, 2} and in < 2^bits */
static void check_shl_in(int n, unsigned bits)
{
    limb a[MAXL];
    fill(a, n);
    limb in = nondet_limb() & (((limb)1 << bits) - 1);
    bv A = val(a, n), M = pow2(LIMB_BITS * n);
    shl_in(a, n, bits, in);
    __CPROVER_assert(val(a, n) == ((A << bits) + in), "shl_in exact");
}
/* bits_at: (bits_at(a, pos) & m) is bits [pos, pos + w) of a, for w in {1, 2},
 * when those bits lie in one limb */
static void check_bits_at(int n)
{
    limb a[MAXL];
    fill(a, n);
    int pos = (int)(nondet_uint() % (unsigned)(LIMB_BITS * n));
    bv A = val(a, n);
    __CPROVER_assert((bits_at(a, pos) & 1) == (limb)((A >> pos) & 1), "bits_at 1 bit");
    if (pos % 2 == 0)
        __CPROVER_assert((bits_at(a, pos) & 3) == (limb)((A >> (pos + 1)) & 3), "bits_at 2 bits");
}
static void check_nonzero(void)
{
    limb x = nondet_limb();
    __CPROVER_assert(nonzero(x) == (x != 0), "nonzero exact");
}

void h_add(void)    { check_add(N128, 0); check_add(N256, 0); check_add(N256, 1); check_add(NLOG, 1); check_add(NROOT, 1); }
void h_sub(void)    { check_sub(N256, 0); check_sub(N128, 1); check_sub(N256 + 1, 0); check_sub(N128 + 1, 0); check_sub(NROOT + 1, 0); check_sub(NROOT, 1); }
void h_select(void) { check_select(N128, 1); check_select(N256, 0); check_select(N256 + 1, 1); check_select(N128 + 1, 1); check_select(NROOT + 1, 1); }
void h_negate(void) { check_negate(N256); check_negate(NLOG); }
void h_shl(void)    { check_shl(N128); check_shl(N256); }
void h_shl_in(void) { check_shl_in(N256 + 1, 1); check_shl_in(N128 + 1, 1); check_shl_in(NROOT + 1, 1); check_shl_in(NROOT + 1, 2); check_shl_in(NLOG, 1); }
void h_bits(void)   { check_bits_at(N128); check_bits_at(N256); check_bits_at(NNUM); check_bits_at(2 * N256); check_nonzero(); }
