# CollatzCore.lean — 考拉兹账本 V5

作者：sagaistrue　助理：Doubao　版本：V5　日期：2026-12-20

对应论文（飞书）：
- 中文《考拉兹猜想的动力解构：内生 2² 自指闭环与偶次幂回收》V5
- 英文 *The Dynamical Decomposition of the Collatz Conjecture: Endogenous 2² Self-Referential Loop and Even-Power Recovery* V5

## 一句话

V5 只做一件事：把全域收口从「环唯一 ∧ 无逃逸」压成两根柱子——**环唯一（`RingUnique`）+ 无发散（`NoDivergence`）**，让相位周期律退为辅助工具（只留一条落点律 `3n+1=2^e ⇒ e 偶 ⇒ 4^m`）。结论、四段链、标准侧备注都不动。

## 文件清单

| 文件 | 说明 |
| --- | --- |
| `CollatzCore.lean` | 账本 V5 正文，974 行，103 theorem，18 def，0 `sorry`，0 裸 `axiom` |
| `CollatzCore_V1.lean` | V1 原样底稿（721 行），留作对照与回滚 |
| `Verify.lean` | 信任基探针：全称层 14 条、抽样层 3 条，逐条打印公理数与抽样见证数 |
| `lakefile.toml` | lake 工程定义（`defaultTargets = ["CollatzCore"]`，`allowNonModules = true`） |
| `lean-toolchain` | `leanprover/lean4:v4.38.0-rc2` |
| `lake-manifest.json` | lake 生成的依赖清单 |

## 工具链口径

本包只在 `leanprover/lean4:v4.38.0-rc2` 上实测通过。V1 成形于 4.19 环境，V2 与本版（V5）未在 4.19 上复跑，故不写「已验证 4.19」。文件头保留 `set_option trustEvalAsAxioms true`，只作用于抽样层的 `native_decide`；探针把抽样见证单独计数，不与全称层混算。

## 复现

```bash
export PATH=$HOME/.elan/bin:$PATH
lean CollatzCore.lean
lake build
lake env lean Verify.lean
```

实测（本机 rc2）：三条命令退出码均为 0，`lake build` 5 jobs 成功。

## 探针读数（V5 实测）

全称层：

| 定理 | 公理数 | 说明 |
| --- | --- | --- |
| `iterStep_add` | 0 | 轨道迭代可加 |
| `ring_single_unique` | 1 | `propext`；**柱一**：单奇步环方程 `x(2^k-3)=1` 全称唯一解 `x=1` |
| `bounded_of_periodic` | 1 | `propext`；复访即周期化 ⇒ 整条轨道有界 |
| `bounded_of_noescape` | 1 | `propext`；**柱二**内核：逃逸为空 ⇒ 无发散（有界形式） |
| `nodivergence_iff_noescape` | 0 | 两柱记法统一（`NoDivergence := NoEscape`） |
| `collatz_claim_of_ring_unique_and_no_divergence` | 0 | 两柱分解，纯内核；抽样见证 0 |
| `hit_one_lands_even_power` | 1 | `propext`；落点律 `3n+1=2^e ⇒ ∃m, e=2m ∧ 2^e=4^m` |
| `pow2_mod3_eq_one_iff` | 1 | `propext`；`2^e ≡ 1 (mod 3) ⇔ e 偶`，全称不逐点 |
| `phase_mod3` | 1 | `propext` |
| `gcd_two_three`、`pow3_mod9_1`、`excite_mod9`、`gate_entry_mod4`、`odd_pow_no_entry1` | 0 | — |

抽样层：`orbit3_reaches` 公理数 1（`native_decide` 见证，属盒内机检）；`ledger_a3`、`gate5` 公理数 0。

## V5 相对 V2 的改动

1. 新增「六之三、两柱收口」一节：`maxUpTo`、`le_maxUpTo`、`iterStep_mul_self`、`iterStep_of_mod`、`bounded_of_periodic`、`def BoundedOrbits`、`bounded_of_noescape`。
2. 新增 `def NoDivergence : Prop := NoEscape` 与 `nodivergence_iff_noescape`，把「无逃逸」与「无发散」认成同一件事的两种写法；另立 `collatz_claim_of_ring_unique_and_no_divergence` 作为两柱的正式命名。
3. 新增落点律族：`def isEven`、`pow2_mod3_add_two`、`pow4_mod3`、`pow2_even`、`pow2_odd`、`pow2_mod3_eq_one_iff`、`hit_one_lands_even_power`。落点律按奇偶两支走（`pow2_even` / `pow2_odd`），不经强递归、不用 `omega`，故公理数只余 `propext`。
4. 判定账本：第 14 行 via 改为两柱定理；第 15 行改名「全域分解 环唯一 ∧ 无发散 ⇒ 全域」；新增第 16 行「落点 3n+1=2^e ⇒ e 偶 ⇒ 4^m」与第 17 行「无逃逸 ⇒ 无发散（轨道有界）」；+c 家族 / 第三核 / 未封分量顺延为 18/19/20；`verdict_rows` 由 18 改为 20。
5. 四段链 D 段 via 与 note 改为两柱口径；`global_verdict_grade` 的 docstring 改写；`Verify.lean` 全称层由 9 条扩到 14 条。

## 边界（不做的事）

- 全域存在性句不立独立 theorem、不降为 axiom，只留陈述形状 `CollatzClaim`；承重由两柱分解定理给出。
- 「无发散」在账本里取复访形式（`NoEscape`）；反方向（有界 ⇒ 必复访）是鸽笼计数，列在未形式化桥里，不立 axiom、不降为真。
- 柱一「环唯一」的账本覆盖是 `A=1`（单奇步环，`ring_single_unique`）；`A≥2` 的多奇步环等价于 `x(2^E−3^A)=c_A`，账本不解这条方程，按结构律承接，不宣称「已证唯一环」。
- 不做逐点：账本不对任何具体 `n` 立项，枚举只作低位核验。
- 多奇步环（`A≥2`）与发散侧下界属标准侧对外定位，不进本侧证明链。
- 不接 Mathlib，不升级工具链。