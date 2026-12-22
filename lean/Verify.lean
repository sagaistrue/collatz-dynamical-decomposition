/-
Verify.lean — 考拉兹账本 V5 的信任基探针（独立入口，不混进账本正文）

用途：逐条打印公理依赖，确认
  1. 全称定理不含 `sorryAx`；
  2. 全称定理不含 `native_decide` 见证（`*._native.native_decide.ax_*`）——
     抽样档的见证只许停在小盒定理上，不许混进全称；
  3. 全称定理只吃 Lean 信任基（propext / Classical.choice / Quot.sound）。

V5 重点看五条：`ring_single_unique`（柱一）、`bounded_of_periodic` 与
`bounded_of_noescape`（柱二：逃逸为空 ⇒ 轨道有界）、
`collatz_claim_of_ring_unique_and_no_divergence`（两柱分解，应当是纯内核，见证 0）、
`hit_one_lands_even_power`（相位律退辅助后只留的落点律）。

运行：lake env lean Verify.lean
-/
import CollatzCore

open Lean Elab Command in
run_cmd do
  let universal : List Name :=
    [`CollatzCore.iterStep_add,                        -- 迭代可加
     `CollatzCore.ring_single_unique,                  -- 柱一：c=1 单奇步环方程全称解 x=1
     `CollatzCore.bounded_of_periodic,                 -- 柱二内核：复访即周期化 ⇒ 有界
     `CollatzCore.bounded_of_noescape,                 -- 柱二：逃逸为空 ⇒ 无发散（有界形式）
     `CollatzCore.nodivergence_iff_noescape,           -- 两柱记法统一
     `CollatzCore.collatz_claim_of_ring_unique_and_no_divergence,  -- 环唯一 ∧ 无发散 ⇒ 全域
     `CollatzCore.hit_one_lands_even_power,            -- 落点律：3n+1=2^e ⇒ e 偶 ⇒ 4^m
     `CollatzCore.pow2_mod3_eq_one_iff,                -- 2^e ≡ 1 mod 3 ⇔ e 偶
     `CollatzCore.phase_mod3,                          -- 3n+1 ≡ 1 mod 3
     `CollatzCore.gcd_two_three,                       -- 双核互素
     `CollatzCore.pow3_mod9_1,
     `CollatzCore.excite_mod9,
     `CollatzCore.gate_entry_mod4,
     `CollatzCore.odd_pow_no_entry1]
  let sampled : List Name :=
    [`CollatzCore.orbit3_reaches,
     `CollatzCore.ledger_a3,
     `CollatzCore.gate5]
  logInfo "=== 全称层（应当不含 native_decide 见证）==="
  for n in universal do
    let axs ← Lean.collectAxioms n
    let bad := axs.toList.filter (fun a => a.toString.contains "native_decide")
    logInfo m!"[{n}]  公理数={axs.toList.length}  {axs.toList}  抽样见证={bad.length}"
  logInfo "=== 抽样层（native_decide 见证在此，属盒内机检）==="
  for n in sampled do
    let axs ← Lean.collectAxioms n
    logInfo m!"[{n}]  公理数={axs.toList.length}  {axs.toList}"