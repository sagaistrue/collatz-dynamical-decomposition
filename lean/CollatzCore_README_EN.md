# CollatzCore.lean — Collatz Ledger V5

Author: sagaistrue　Assistant: Doubao　Version: V5　Date: 2026-12-20

Companion papers (Feishu):
- Chinese: 《考拉兹猜想的动力解构：内生 2² 自指闭环与偶次幂回收》 V5
- English: *The Dynamical Decomposition of the Collatz Conjecture: Endogenous 2² Self-Referential Loop and Even-Power Recovery* V5

## In one sentence

V5 changes exactly one thing: the global closure is compressed from "ring uniqueness ∧ no escape" into **two pillars — ring uniqueness (`RingUnique`) + no divergence (`NoDivergence`)** — and the phase periodicity law steps back to an auxiliary tool, keeping only the landing law `3n+1=2^e ⇒ e` even `⇒ 4^m`. Conclusions, the four-stage chain and the standard-side notes are untouched.

## Files

| File | Purpose |
| --- | --- |
| `CollatzCore.lean` | Ledger V5, 974 lines, 103 theorems, 18 defs, 0 `sorry`, 0 bare `axiom` |
| `CollatzCore_V1.lean` | V1 as received (721 lines), kept for comparison and rollback |
| `Verify.lean` | Trust-base probe: 14 universal-layer entries, 3 sampling-layer entries; prints axiom counts and sampling-witness counts |
| `lakefile.toml` | Lake project definition (`defaultTargets = ["CollatzCore"]`, `allowNonModules = true`) |
| `lean-toolchain` | `leanprover/lean4:v4.38.0-rc2` |
| `lake-manifest.json` | Lake-generated dependency manifest |

## Toolchain statement

This package is verified only on `leanprover/lean4:v4.38.0-rc2`. V1 was written in a 4.19 environment; V2 and the present version (V5) were not re-run on 4.19, so no "verified on 4.19" claim is made. The header keeps `set_option trustEvalAsAxioms true`, which affects only `native_decide` on the sampling layer; the probe counts sampling witnesses separately so they are never mixed into the universal layer.

## Reproduction

```bash
export PATH=$HOME/.elan/bin:$PATH
lean CollatzCore.lean
lake build
lake env lean Verify.lean
```

Measured (local rc2): all three commands exit 0; `lake build` completes 5 jobs.

## Probe readings (V5, measured)

Universal layer:

| Theorem | Axioms | Note |
| --- | --- | --- |
| `iterStep_add` | 0 | additivity of orbit iteration |
| `ring_single_unique` | 1 | `propext`; **pillar one**: the single-odd-step cycle equation `x(2^k-3)=1` has the universal unique solution `x=1` |
| `bounded_of_periodic` | 1 | `propext`; recurrence forces periodicity, hence the whole orbit is bounded |
| `bounded_of_noescape` | 1 | `propext`; **pillar two** in kernel form: empty escape set ⇒ no divergence (bounded form) |
| `nodivergence_iff_noescape` | 0 | the two notations name the same predicate (`NoDivergence := NoEscape`) |
| `collatz_claim_of_ring_unique_and_no_divergence` | 0 | two-pillar decomposition, pure kernel; 0 sampling witnesses |
| `hit_one_lands_even_power` | 1 | `propext`; landing law `3n+1=2^e ⇒ ∃m, e=2m ∧ 2^e=4^m` |
| `pow2_mod3_eq_one_iff` | 1 | `propext`; `2^e ≡ 1 (mod 3) ⇔ e` even, universal rather than pointwise |
| `phase_mod3` | 1 | `propext` |
| `gcd_two_three`, `pow3_mod9_1`, `excite_mod9`, `gate_entry_mod4`, `odd_pow_no_entry1` | 0 | — |

Sampling layer: `orbit3_reaches` reports 1 (`native_decide` witness, in-box machine check); `ledger_a3` and `gate5` report 0.

## What V5 changes relative to V2

1. Adds the section "two-pillar closure": `maxUpTo`, `le_maxUpTo`, `iterStep_mul_self`, `iterStep_of_mod`, `bounded_of_periodic`, `def BoundedOrbits`, `bounded_of_noescape`.
2. Adds `def NoDivergence : Prop := NoEscape` and `nodivergence_iff_noescape`, which identify "no escape" and "no divergence" as two writings of one thing; adds `collatz_claim_of_ring_unique_and_no_divergence` as the formal name of the two-pillar closure.
3. Adds the landing-law family: `def isEven`, `pow2_mod3_add_two`, `pow4_mod3`, `pow2_even`, `pow2_odd`, `pow2_mod3_eq_one_iff`, `hit_one_lands_even_power`. The landing law runs on a parity split (`pow2_even` / `pow2_odd`) with no strong recursion and no `omega`, so its axiom count is `propext` only.
4. Verdict ledger: row 14 `via` now cites the two-pillar theorem; row 15 is renamed "global decomposition: ring unique ∧ no divergence ⇒ global"; rows 16 ("landing: `3n+1=2^e ⇒ e` even `⇒ 4^m`") and 17 ("no escape ⇒ no divergence, orbit bounded") are added; the +c family / third core / unclosed components shift to 18/19/20; `verdict_rows` goes from 18 to 20.
5. The D-stage `via` and note of the four-stage chain move to the two-pillar wording; the `global_verdict_grade` docstring is rewritten; `Verify.lean` grows from 9 to 14 universal-layer entries.

## Boundary (what this ledger does not do)

- The global existence sentence is not written as a standalone theorem and not reduced to an axiom; only its statement shape (`CollatzClaim`) is kept, with the two-pillar decomposition theorem as the load-bearing structure.
- "No divergence" is carried in the recurrence form (`NoEscape`); the converse (bounded ⇒ must revisit) is pigeonhole counting, listed as an unformalised bridge, neither axiomatised nor downgraded to "true".
- Pillar one is covered by the ledger only for `A=1` (single odd step, `ring_single_unique`); multi-odd-step cycles (`A≥2`) are equivalent to `x(2^E−3^A)=c_A`, an equation the ledger does not solve, so it is carried by structural law rather than claimed as "uniqueness proved".
- No pointwise work: the ledger establishes no item for any concrete `n`; enumeration is low-point corroboration only.
- Multi-odd-step cycles (`A≥2`) and the divergence-side lower bound remain standard-side external notes and do not enter this side's proof chain.
- No Mathlib, no toolchain upgrade.