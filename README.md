# The Dynamical Decomposition of the Collatz Conjecture: Endogenous 2² Seed and the Even-Power Entrance

**Author:** sagaistrue · **Writing and checking assistant:** Doubao (AI) · **Version:** V5 · **Date:** 2026-12-20

> This repository carries the V5 manuscript (English and Chinese) and the Lean 4 formal ledger `CollatzCore.lean` for the Collatz ($3n+1$) paper. The archival record lives in the Zenodo deposits listed below; this repo is the public code and verification entry point.

## Overview

The paper reads the Collatz rule as a dynamical system rather than a static arithmetic exercise. On the 3 side each odd step injects accumulated energy; on the 2 side the halving steps discharge the 2-factor and fold the residue phase. The two sides are the operational dual cores 2 and 3, with 1 as the mother-core base; the rule contains only multiplication by 3 and division by 2, so it leaves no operator position for a third core.

The main line runs in four stages:

- **A.** The dual cores 2 and 3 are coprime and in place; 1 self-referentially generates the pure $2^2=4$, and two consecutive halvings return to 1 — an interlocked endogenous closed chain.
- **B.** After excitation the value is locked into the mod-3 class 1; the next class is determined by the parity of the discharge exponent $e$; class 0 is a one-way exit; the phase cycling rate oscillates between classes 1 and 2 and every phase slot is traversed.
- **C.** An external odd orbit can only land on even powers $4^m$, i.e. $\equiv 0 \pmod 4$; the gate family $(4^m-1)/3$ is the full predecessor set of 1; the fixed point of the $3/4$ branch of the block map is 1.
- **D.** The global close-out is compressed into **two pillars**: ring uniqueness (`RingUnique` — the only non-trivial cycle is $1\to4\to2\to1$) and no divergence (`NoDivergence` — the orbit is not pushed to infinity). The two are two writings of one fact: an orbit that never revisits is injective and hence unbounded, so "must revisit" and "bounded" are synonymous.

The phase periodicity law steps back to an auxiliary tool with one hard use left — the landing law: the final step $3n+1=2^e$ has $3n+1\equiv1\pmod 3$, forcing $e$ even, so the landing is necessarily $4^m$.

## Repository layout

| Path | Contents |
|---|---|
| `manuscript/` | V5 manuscript: English source `.md` and PDF, Chinese source `.md` and PDF |
| `lean/` | Lean 4 ledger: `CollatzCore.lean` (V5), `CollatzCore_V1.lean` (V1 as received, kept for comparison), `Verify.lean`, toolchain pin, ledger notes in English and Chinese |

## Lean formal ledger

**Toolchain:** `leanprover/lean4:v4.38.0-rc2`, pinned in `lean/lean-toolchain`; `import Lean` only, no Mathlib, no toolchain upgrade.

| File | Scale | Status |
|---|---|---|
| `CollatzCore.lean` | 974 lines, 103 theorem, 18 def | 0 `sorry`, 0 bare `axiom` |
| `CollatzCore_V1.lean` | 721 lines | kept for comparison and rollback |
| `Verify.lean` | 14 universal-layer entries, 3 sampling-layer entries | prints axiom counts and sampling-witness counts separately |

Headline machine-checked facts, as read out by `Verify.lean`:

- `ring_single_unique` (`propext`): the single-odd-step cycle equation $x(2^k-3)=1$ has the universal unique solution $x=1$ — **pillar one**.
- `bounded_of_noescape` (`propext`): **pillar two** in kernel form — empty escape set implies no divergence.
- `nodivergence_iff_noescape` (0 axioms): the two notations name the same predicate.
- `collatz_claim_of_ring_unique_and_no_divergence` (0 axioms, 0 sampling witnesses): the two-pillar decomposition, pure kernel.
- `hit_one_lands_even_power` (`propext`): the landing law $3n+1=2^e \Rightarrow \exists m,\ e=2m \wedge 2^e=4^m$.
- `pow2_mod3_eq_one_iff` (`propext`): $2^e\equiv1\pmod 3 \iff e$ even, universal rather than pointwise.

The sampling layer (`orbit3_reaches`) uses `native_decide`; the header's `set_option trustEvalAsAxioms true` puts that trust on the record, and the probe counts sampling witnesses separately so they never mix into the universal layer.

### Build

```bash
cd lean
lean CollatzCore.lean          # exit 0
lake build                     # 5 jobs, exit 0
lake env lean Verify.lean      # prints the axiom table
```

## Scope and ledger boundary

- The global existence sentence is not written as a standalone theorem and not reduced to an axiom; only its statement shape (`CollatzClaim`) is kept, with the two-pillar decomposition theorem as the load-bearing structure.
- "No divergence" is carried in the recurrence form (`NoEscape`). The converse — bounded ⇒ must revisit — is pigeonhole counting, listed as an unformalised bridge, neither axiomatised nor downgraded to "true".
- Pillar one is covered only for $A=1$ (single odd step). Multi-odd-step cycles ($A\ge2$) reduce to $x(2^E-3^A)=c_A$, an equation the ledger does not solve, so it is carried by structural law rather than claimed as "uniqueness proved".
- No pointwise work: the ledger establishes no item for any concrete $n$; enumeration is low-point corroboration only.

## Deposits and links

- Zenodo, all versions: [10.5281/zenodo.25105871](https://doi.org/10.5281/zenodo.25105871)
- Zenodo, this preprint (V5): [10.5281/zenodo.25133265](https://doi.org/10.5281/zenodo.25133265)
- Sibling repositories:
  - abc paper, Lean ledger `AbcCore`/`AbcTax`: [github.com/sagaistrue/abc-two-domain-cores](https://github.com/sagaistrue/abc-two-domain-cores)
  - strong even partition (strong Goldbach), Lean ledger `StrongEvenCore`: [github.com/sagaistrue/strong-even-partitions](https://github.com/sagaistrue/strong-even-partitions)
- Hexagon deposit of the abc paper: `hexagon:2612.06241` (under moderation)

## AI use

Doubao (AI) was used as a writing and checking assistant: draft wording and bilingual translation, recomputing numerical statements against the formulas, transcribing to Lean 4 and auditing for `sorry`, and adversarial checks on the argument chain with recorded withdrawals and errata. All definitions, theorems, criteria, verdicts, and final judgments are the author's; the AI did not originate any definition, theorem, criterion, or conclusion, did not generate references, and did not decide any submission. The AI is not an author and bears no responsibility for the mathematical content.

---

## 中文说明

**标题**：考拉兹猜想的动力解构——内生 $2^2$ 种子与偶次幂入口（V5，2026-12-20）。

**读法**：不把 $3n+1$ 当静态算术题，而当动力学相位系统。3 侧每步奇变换注入能量，2 侧除偶把 2 因子卸掉并折叠余相；两侧即操作双核 2 与 3，1 为母核底，规则里只有乘 3 与除 2，第三个素因子没有独立的算子位置。

**四阶段主线**：A 双核互素在位，1 自指生成纯 $2^2=4$，两次连除回到 1，形成内生闭环；B 激发后锁进 mod 3 余 1 类，下一类由放电指数 $e$ 的奇偶唯一决定，0 类为单程出口；C 外部奇轨道只能落在偶次幂 $4^m$，门族 $(4^m-1)/3$ 是 1 的完整前驱集；D 全局收口压成两根柱——环唯一（唯一非平凡环是 $1\to4\to2\to1$）与不逃逸。

**落点律**：$3n+1=2^e$ 因 $3n+1\equiv1\pmod3$ 迫使 $e$ 为偶数，落点必为 $4^m$。

**账本**：`CollatzCore.lean` 974 行、103 theorem、18 def，0 sorry、0 裸公理，仅依赖 `Lean`（无 Mathlib）；`Verify.lean` 分列 14 条普遍层与 3 条抽样层，抽样层的 `native_decide` 信任单独计数，不混入普遍层。工具链 `leanprover/lean4:v4.38.0-rc2`。

**边界**：全局存在句不以独立定理写出、也不降格为公理，只留 `CollatzClaim` 的形状与两根柱的分解定理；"有界 ⇒ 必复访"是鸽笼计数，列为未形式化的桥；第一根柱只覆盖 $A=1$，$A\ge2$ 的多奇步环不自称已证唯一；不做逐点。

**AI 使用**：Doubao 仅作写作与核查助手；全部定义、定理、判据、落档与最终判断归作者；AI 不署名、不担责。