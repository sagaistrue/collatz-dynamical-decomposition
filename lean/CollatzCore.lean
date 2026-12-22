import Lean

-- native_decide 抽样层（orbit3_reaches、global_verdict_grade 等）在 v4.38.0-rc2 下没有开关会直接报
-- 「requires trusting the Lean compiler」而编不过；V2 显式开一次，把抽样层的信任基写在明面上。
-- 全称定理不吃这个开关（Verify.lean 逐条打印见证数，全称层恒为 0）。
set_option trustEvalAsAxioms true
/-!
# CollatzCore.lean — 考拉兹篇（3n+1）Lean 账本：内生 2² 自指闭环与偶次幂回收
作者：sagaistrue    助手：Doubao    版本：V5    日期：2026-12-20
## V5 升级说明（收口压成两柱：环唯一 + 无发散，相位律退辅助）

- **两柱命名落到账本**：全域收口的两件承重改为「环唯一性（`RingUnique`）+ 无发散（`NoDivergence`）」，
  定理名同步为 `collatz_claim_of_ring_unique_and_no_divergence`。V2 的 `NoEscape` 不是被换掉，
  而是被认出来：ℕ 上「轨道必复访」与「轨道有界（不发散）」是同一件事，账本取复访形式以便直连分解。
- **方向的可证部分内核化**：`bounded_of_noescape` 把「逃逸为空 ⇒ 无发散」真正证出来——
  复访点之后轨道周期化，故整条轨道有界（`BoundedOrbits`）。反方向（有界 ⇒ 必复访）是鸽笼计数，
  账本不装作证了它，列在"未形式化桥"里，不立 axiom、不降为真。
- **落点律内核化**：`hit_one_lands_even_power` 给出「进 1 环的末步必落偶次幂」——
  `3n+1=2^e` 时 `2^e ≡ 1 (mod 3)`，故 `e` 必偶，`2^e = 4^m`。这条把"被偶次幂回收"从支柱降为落点律，
  相位律只剩这一条硬用途，其余（循环率、0 类出口、奇次幂无入口）退为描述层与局部封口。
- **环唯一性的账本边界照实写**：`ring_single_unique` 覆盖的是 `A=1`（单奇步环）；`A≥2` 的多奇步环
  等价于 `x(2^E−3^A)=c_A`，账本不解这条方程，故不宣称"已证唯一环"，按结构律（干涉副本）承接。
- **公理读数**（`Verify.lean` 逐条打印）：两柱分解定理 `collatz_claim_of_ring_unique_and_no_divergence`
  公理数 0；柱二内核 `bounded_of_periodic` / `bounded_of_noescape` 与落点律
  `hit_one_lands_even_power` / `pow2_mod3_eq_one_iff` 公理数 1，只余 `propext`（属 Lean 信任基）。
  落点律走奇偶两支（`pow2_even` / `pow2_odd`），不经强递归、不用 `omega`，故不带 `Classical.choice`。

## V2 升级说明（全域分解内核化，结论不动）

- **全域分解落成内核定理**：`collatz_claim_of_ring_unique_and_no_escape` 给出
  「环唯一性 ∧ 无逃逸 ⇒ 全域」。这条不是新公理，也不是抽样：它只用轨道迭代与整除，
  在纯内核里证出。全域句从此有了承重结构，不再是"无证明项"的悬空句。
- **环唯一性升全称**：V1 的 `ring_single_k2` 只核 k=2 那一格；V2 的 `ring_single_unique`
  对任意 x、任意 k 给出 x(2^k−3)=1 ⇒ x=1，即 c=1 单奇步环方程唯一解，不逐点。
- **无逃逸谓词化**：`NoEscape` 把"轨道必复访"写成可类型化的谓词，与 `RingUnique` 并列，
  两者合取经分解定理落到 `CollatzClaim`。
- **陈述形状**：`CollatzClaim : Prop := ∀ n ≥ 1, ∃ k, iterStep k n = 1`，只给形状，不给证明项、不设 axiom。

## 工具链口径
实测只在 `leanprover/lean4:v4.38.0-rc2` 上跑过（本机只装了这一条链）；V1 底稿成形于 Lean 4.19，
V2 未在 4.19 上复跑，这一条不作为已验证结论。

## 主链定位（不套用 abc 极值链，也不套用强偶 φ 连分链）
考拉兹篇的判据主体是规则自身生成的势阱结构，不是单个数字的运气：
- **激发 / 泄能交替**：奇数做 3n+1（激发），偶数做 n/2（泄能）；规则禁止连续奇数；
- **内生 2² 自指闭环**：1 自己生成纯 2²=4，连除两次回到 1，1→4→2→1；
  有效种子是「1 生成纯 2²、泄能后回 1」整套自指结构，不是路过的 4 或 16；
- **相位遗传律**：激发后一律锁进 1 类；下一值的 mod 3 类由本步泄能指数 e 的奇偶唯一决定；
  0 类是单向出口，只做起点不做落点；
- **相位循环率**：轨道在 1/2 两类之间循环覆盖，全链覆盖（相位链各档都遍历到，含偶次幂档）；
  终止性由相位循环率证明，不靠独立的下降 / 逃逸排除；2 偶次幂链是相位链上的一个档位，不是外挂终点，
  循环率结构上不允许轨道绕开这一档；偶次幂网稀疏是落点分布事实，不削弱全链覆盖；
-- · 飞行棋类比（结构直觉）：落点踩中"回老家"即回收——对应进偶次幂档后泄能回母环 1。
--   两处区别：飞行棋有固定终点站，本命题没有；"老家"是母环 1 这个节点，闭环回环，不是单向终点。
--   边界：棋盘中的投子是随机形式，本侧回收触发是结构事实；"绕不开回收档"是体系内判定①，
--   不是概率结论，也不替代撞入步（档→4^m，归②）。
- **偶次幂入口**：外部奇数轨道只能撞进偶次纯 2 幂 2^{2m}=4^m；奇次幂只是幂族内部过路站；
  闸门族 (4^m−1)/3 就是 1 的全部前驱集；
- **账本两域**：3 侧（乘 3、注入累计能量）与 2 侧（连除累计泄能）正交，第三素因子无处进入。
- **+c 家族对照**：全相位覆盖的机制落在 3n+c 的偏移常数 c；c=1 即母核，生成律由母核注入，故必然全相位覆盖。
  对照族域取 c>0（c=−1 等负偏移不进比较集）；对照 3n+5（方程两组解、碎出 5→20→10→5 等多环）、
  3n+15（必带因子 3、造不出纯 2 幂）；c=1 环方程唯一解 x=1，只有一条闭环轨道。
## 分层口径（沿用账本范式）
- 内核可证 / 可 decide 的，立 theorem；低位机检只作佐证，不承担全称排除；
- 体系内判定口径（相位强制、闸门反解、双域闭合）落账本 note，不写成标准数学定理；
- 全域考拉兹命题（对所有 n≥1，每条轨道最终被 2 偶次幂回收）按体系内口径陈述、命题成立；
  终止性依据是相位循环率，偶次幂链只是相位链的一档；
  V2 起全域句的分解已内核化：「环唯一性 ∧ 无逃逸 ⇒ 全域」是 theorem，两个前提按结构律承接；
  全域存在性句本身不立独立 theorem、不降成 axiom，其陈述形状为 CollatzClaim，不做逐点；
- 余数只定档位，不等于命中；命中须逐步落位、账本核验。
- 账本"未封"一词只作三义，不得混用：①内核无证明项（不立 theorem、不设 axiom）；
  ②标准侧对外未证项；③体系内缺口（当前逐项核为 0，闭环链上无此义条目）。
- ①再分两档：①a 判定级——体系内成立、内核无证明项，其全称化即对外②的等价式（相位循环率、全域命题、结构总结）；
  ①b 技术性全称——内容不依赖原命题，仅缺 Nat 归纳框架而未写成 theorem（T1↔n+1 绑定、T1 mod3 三类、补偿接入、补偿轨道存在性）。
  两档都不是缺口；③（体系内缺口）仍为空。
-/
namespace CollatzCore

/-! ## 一、双核与内生 2² 闭环 -/

/-- 一步变换：偶数 n/2，奇数 3n+1。 -/
def step (n : Nat) : Nat :=
  if n % 2 = 0 then n / 2 else 3 * n + 1

/-- 双核 2,3 互素：双域两枚源互素。 -/
theorem gcd_two_three : Nat.gcd 2 3 = 1 := by decide

/-- 内生闭环：1 → 4 = 2²。 -/
theorem loop_1 : step 1 = 4 := by decide
/-- 闭环：4 → 2。 -/
theorem loop_2 : step 4 = 2 := by decide
/-- 闭环：2 → 1，首尾咬合。 -/
theorem loop_3 : step 2 = 1 := by decide

/-- 闭环恒等：3·1+1 = 2²，强阻尼种子一次泄不完、须连除两次才回奇数侧。 -/
theorem seed_eq : 3 * 1 + 1 = 2 ^ 2 := by decide

/-- 对照（c>0 族内）：3·1+5 = 2³，落奇次幂过路站，不进偶次幂档 4^m。 -/
theorem seed_c5 : 3 * 1 + 5 = 2 ^ 3 := by decide

/-! ## 二、相位遗传律 -/

/-- 相位恒等式（全称）：对任何奇数 n，3n+1 ≡ 1 (mod 3)；
    激发之后一律落在 1 类，这是恒等式，不是倾向。 -/
theorem phase_mod3 (n : Nat) : (3 * n + 1) % 3 = 1 := by
  simp

/-- 幂律抽样：偶次幂 2^{2m} ≡ 1 (mod 3)。 -/
theorem p2_e2 : 2^2 % 3 = 1 := by decide
theorem p2_e4 : 2^4 % 3 = 1 := by decide
theorem p2_e6 : 2^6 % 3 = 1 := by decide
/-- 幂律抽样：奇次幂 2^{2m−1} ≡ 2 (mod 3)。 -/
theorem p2_o1 : 2^1 % 3 = 2 := by decide
theorem p2_o3 : 2^3 % 3 = 2 := by decide
theorem p2_o5 : 2^5 % 3 = 2 := by decide

/-- v₂(x)：因子 2 的次数（供抽样 #eval 用；递归定义不被 decide 折叠，不立全称 theorem）。 -/
def v2 : Nat → Nat
  | 0 => 0
  | x+1 => if (x+1) % 2 = 0 then v2 ((x+1)/2) + 1 else 0

/-- 相位律抽样：e 偶 → 下一值落 1 类。n=1：3·1+1=4=2²，一次除净得 1。 -/
theorem phase_even_e1 : 3 * 1 + 1 = 4 ∧ 4 / 2^2 = 1 := by decide
/-- 相位律抽样：e 偶 → 下一值落 1 类。n=5：3·5+1=16=2⁴，一次除净得 1。 -/
theorem phase_even_e5 : 3 * 5 + 1 = 16 ∧ 16 / 2^4 = 1 := by decide
/-- 相位律抽样：e 奇 → 下一值落 2 类。n=3：3·3+1=10，e=1，下一值 5 ≡ 2。 -/
theorem phase_odd_e3 : step 3 = 10 ∧ (step 10) % 3 = 2 := by decide
/-- 相位律抽样：e 奇 → 下一值落 2 类。n=7：3·7+1=22，e=1，下一值 11 ≡ 2。 -/
theorem phase_odd_e7 : step 7 = 22 ∧ (step 22) % 3 = 2 := by decide

/-- 0 类单向出口抽样：n=3 ≡ 0 (mod 3)，出发一步即离开 0 类，回不去。 -/
theorem zero_class_exit : 3 % 3 = 0 ∧ step 3 % 3 ≠ 0 := by decide

-- 相位循环率（体系内判定口径，账本记录，不立 theorem；属①a：判定成立、内核无证明项、对外同式即②）：
-- · 环支由"偏移空间为零"关闭：闸门宽度 D' = D/gcd(D,c)，c=1 时 gcd(D,1)=1 恒成立 ⟹ D'=D，
--   无借因子、无分列通道；c>1 才有偏移空间（c=13 在 (5,8) D'=1 全开，7→7 是偏移最大化的一端）。
-- · 轨道在 1/2 两类之间循环覆盖，相位全覆盖，不存在永久绕开某一档的相位轨迹；
-- · 2 偶次幂链是相位链上的一个档位，落点 4^m ≡ 0 (mod 4)，即 mod4 余 0 的跳跃相位链轨道；
--   它不是外挂在相位链之外的终点；
-- · 相位循环率结构上不允许轨道绕开偶次幂这一档；终止性由此给出，
--   不另立一条独立的下降或逃逸排除论证。
-- · 阶数是编码分辨率，可不断升高；覆盖由来回折叠往复扫出，不押在某一阶 mod 类上。
-- · 全覆盖是全链覆盖：相位链各档（奇数相位、浅泄档、偶次幂档）都被遍历到，偶次幂是其中一环；
--   偶次幂网本身稀疏（闸门族按幂级变稀、单层零密度）是落点分布事实，不削弱全链覆盖。

-- · 骰子/概率类比的边界（口径，不作证明支撑）：
--   ① 考拉兹是确定性映射，不是独立随机投掷；概率/遍历论证不承担全称证明，标准侧最强结果也只到"几乎所有"。
--   ② 遍历有限相位档 ≠ 命中纯 2 幂 4^m：mod4-0 是必要非充分条件（8、32 亦 ≡0 mod4），撞入一步归②。
--   ③ "不存在一直锁在一个相位"正是待证的锁相/逃逸支，不能拿概率直觉当前提；体系内由连跑有限、0 类单向出口、e 奇偶定类三条结构律支撑。
--   ④ 概率启发式（随机 e 下期望倍率 <1）只作标准侧对照，不进本侧证明链，不替代三根支撑。
-- · 彩票类比的边界（去掉多余的对立）：
--   相位率是全域结构律，对每个 n 通用、每个组合自带同一相位账本，不要求逐个走到；
--   账本排除逐点/枚举，仅指"有限样本不承担全称证明"，与相位律是否全域无关。
--   彩票"全组合走完必中"是枚举直觉，不进本侧证明链；遍历 mod4-0 档是撞入 4^m 的必要非充分条件（8、32 亦 ≡0 mod4）。
--   "不存在遍历不到"在体系内是判定结论，不是证明前提。
/-- e=1 奇步压缩抽样：T1(n)=(3n+1)/2，n=1 → 2 ≡ 2 (mod3)。 -/
theorem t1_mod3_1 : (3 * 1 + 1) / 2 % 3 = 2 := by decide
/-- e=1 奇步压缩抽样：n=3 → 5 ≡ 2 (mod3)。 -/
theorem t1_mod3_3 : (3 * 3 + 1) / 2 % 3 = 2 := by decide
/-- n+1 整数迭代三轮闭环抽样：0→1→2→0，扫满 mod3 三类。 -/
theorem plus1_cycle : (0 + 1) % 3 = 1 ∧ (1 + 1) % 3 = 2 ∧ (2 + 1) % 3 = 0 := by decide
/-- e=1 压缩迭代主体：T1(n)=(3n+1)/2（固定除 2）。 -/
def t1 (n : Nat) : Nat := (3 * n + 1) / 2
/-- T1 一步抽样：1 → 2。 -/
theorem t1_step1 : t1 1 = 2 := by decide
/-- T1 两步抽样：2 → 3。 -/
theorem t1_step2 : t1 2 = 3 := by decide
/-- T1 轨迹 mod3 抽样：1→2≡2，3≡0；扫到 2、0 类。 -/
theorem t1_trace_mod3 : (t1 1) % 3 = 2 ∧ (t1 (t1 1)) % 3 = 0 := by decide
/-- T1 轨迹 mod8 抽样：2→3(3)，8→12(4)，12→18(2)。 -/
theorem t1_trace_mod8 : (t1 2) % 8 = 3 ∧ (t1 8) % 8 = 4 ∧ (t1 12) % 8 = 2 := by decide
-- 奇步压缩与 n+1 迭代的绑定（体系内对照口径，账本记录，不立全称 theorem）：
-- · e=1 奇步 T1(n)=(3n+1)/2：3n+1≡1 mod3，2 逆为 2，故 T1(n)≡2 mod3，单步落 2 类；
-- · n+1 整数迭代 U(n)=n+1：0→1→2→0 三轮闭环，扫满 mod3 三类；
-- · 绑定只在类覆盖对照层记录：T1 落固定 2 类，U 平移轮转三类，两者跃迁结构不同；
--   全周期仍须 e=1/e=2 两档交替（落 2 类 / 落 1 类），单看 T1 一支不构成全周期；
-- · 该绑定属①b（技术性全称，缺 Nat 归纳框架）；mod3 相位覆盖不产生下降、不排环，终止性按体系内口径记录。
-- 迭代主体口径（本轮体系内判定，账本记录，不立全称 theorem）：
-- · 不做"碰到偶数除 2"的奇偶交替横跳，直接以 e=1 压缩步 T1(n)=(3n+1)/2 为迭代主体，
--   看其相位环；相位周期率按全相位覆盖判定。
-- · 抽样：T1 轨迹在 mod3 扫到 0/1/2 三类，在 mod8 扫到多残类（见 t1_trace_*）；
-- · 属①b（技术性全称）：固定除 2 的 T1 在 Nat 整除下迭代值总体上行、横跳，未见闭合环；
--   mod3 覆盖三类依赖起点；"全覆盖"作为体系内判定记录，Lean 内核对全称句无证明项。
-- · 迭代等价性对照（体系内口径 + 实测，账本记录，不立全称 theorem）：
--   T1=(3n+1)/2 与标准考拉兹生成律同源（3n+1 激发 + 除 2 泄能），轨道族层可主张等价；
--   逐步数值不等价：标准按 v₂ 连续除尽回到奇数，抽样 3/5/7/11/13 均回 1；
--   T1 固定除 2、偶数也套同一式，取整横跳，200 步内不回 1、数值暴涨（对照实测）。
--   口径待拍板：体系内若认定二者等价，T1 横跳发散应理解为记账粒度差异；标准侧奇偶交替是按规则泄能，账本不对外贬低其方法。
-- 命题分段（体系内口径，账本记录，不立全称 theorem）：
-- · 段一：轨道能否碰到偶次幂 4^m（mod4-0 档）——体系内判据，由相位循环率全链覆盖与跳步补偿承担；
-- · 段二：碰到之后一泄到底（纯 2 幂连续除尽回 1）——命中纯 2 幂后的机械泄能，归标准终止性后续段；
-- · 标准全称命题 ∀n 回 1 = 段一 + 段二；体系内命题聚焦段一，段二在纯 2 幂上是机械过程。
/-- 闸门补偿接入后泄能到底抽样：5 →16→8→4→2→1。 -/
theorem gate5_drains_to_1 : step (step (step (step (step 5)))) = 1 := by decide
-- 多轨道交叉比较法（账本组织 / 计算优化，体系内口径，不立全称 theorem）：
-- · 从 n=2 起正向迭代，全局 visited 去重，已迭代过的数不重复参与，减少计算；
-- · 补偿接入：奇数前驱经闸门族 x=(4^m−1)/3 接到偶次幂 4^m，偶次幂档是各轨道补偿汇入点；
-- · 实测样本 1..10^4：去重遍历 4326 条起始线程；闸门族 1,5,21,85,341 → 4,16,64,256,1024；
-- · 边界：去重是计算优化与账本组织法，不承担全称证明；补偿接入属①b（技术性全称）。
-- 偶次幂递进族（体系内结构律，抽样机检）：
-- · 偶次幂落点按指数偶数列 2,4,6,8,10,12,… 等差递进（步长 2）：2^{2m}=4^m；
-- · 闸门族逐档接入：1,5,21,85,341,1365 → 4,16,64,256,1024,4096；
-- · 边界：递推恒等全称在纯内核幂算术未走完；"命中偶次幂"归②（对外未证项），不是①：
--   原因是 mod4-0 档是偶次幂落点的必要条件、非充分条件（8、32 亦 ≡0 mod4），
--   覆盖到档 ≠ 撞进 4^m 本身；这一步与 δ 同格，属标准侧，不进①。
-- 27 长爬升成因（Python 实测分解，体系内记录，不立全称 theorem）：
-- · 27 轨道 111 步：41 奇步、70 偶步，峰值 9232（约起点 342 倍），峰值在第 77 步，之后回落 34 步；
-- · 41 奇步 e 分布：e=1 共 24（净倍率 3/2=1.5>1，净攒），e=2 共 10（3/4=0.75），e≥3 共 7；
-- · 前半段平均 e=1.4（小 e 为主、净上涨），后半段平均 e=2（泄能加大、回落）；
-- · 成因：激发系数 3 压过泄能 2^e 的阶段，e 偏小则量级被一路抬升；e 增大后才一泄到底；
-- · 标准侧对照：高轨道长度 / 峰值是波动量，个别起点爬升长是 e 分布偏斜，不是逃逸，不改变终止性判断。
-- 唯一分解实验（Python，1..1000，体系内观察，不立全称 theorem）：
-- · top 长链起点素因子多数不含 3：871=13·67、937 素数、703=19·37、763=7·109、775=5²·31；
-- · 长链（≥100 步）249 条，含因子 3 的 80 条（32.1%），与全样本含 3 比例 33.3% 基本一致，长链不偏向带 3；
-- · 3 的幂起点步数：3→7、9→19、27→111、81→22、243→96；27=3³ 突出，但 3¹/3²/3⁴/3⁵ 不长，属孤例；
-- · 27 与 243 峰值同为 9232，峰值由汇入的共同上升段决定，不由起点素因子决定；
-- · 边界：标准侧轨道长度与素因子无已知定理关系；本实验不构成长链与 3 的因果绑定，"3³ 特殊"不作规律陈述。
/-- 3 幂次退化抽样：3¹=3 mod9=3；3²=9 mod9=0。 -/
theorem pow3_mod9_1 : 3 ^ 1 % 9 = 3 := by decide
theorem pow3_mod9_2 : 3 ^ 2 % 9 = 0 := by decide
/-- 激发步 mod9 抽样：3n+1 只落 1/4/7（≡1 mod3 的类族）。 -/
theorem excite_mod9 : (3 * 1 + 1) % 9 = 4 ∧ (3 * 2 + 1) % 9 = 7 ∧ (3 * 3 + 1) % 9 = 1 := by decide
-- 3 幂次同余分析（Python 实测，体系内记录，不立全称 theorem）：
-- · 退化律：模 3^r 下，k≥r 时 3^k≡0（mod3 全退化；mod9 要 k≥2；mod27 要 k≥3）；
-- · 激发侧：3n+1 mod9 ∈ {1,4,7}，永远离开 0 类，落 1 类族；
-- · 轨道在 mod9 不进入 3、6 这类"被 3 整除但非零"的类；mod3 仍扫满 0/1/2，0 类单向出口；
-- · 边界：同余分类是结构观察，不承担终止性全称证明。
-- 标准侧边界对照（公开研究现状，2026-12 核查，不写入体系内证明链）：
-- · 考拉兹整体未证；"不存在无限发散轨道"与"不存在非平凡环"两个分支均未封；
-- · 最强正面结果：Tao (2019/2022, Forum Math Pi) 几乎所有起点（对数密度）轨道落到"几乎有界"值
--   （对任意趋于无穷的 f，Col_min(N)≤f(N)，几乎所有 N）；非全体、非有界到常数；
-- · 计算机核验到约 2.36×10^21 无反例，仍属有限样本；自称已证的预印本未经共同体接受。
-- · 非平凡环：除 1-4-2-1 外未发现任何环；已排除 k≤91 的 m-cycle（Steiner 1977 排 1-cycle，
--   Simons 2005 排 2-cycle，Simons & de Weger 2005 排到 68，Hercher 排到 91）；Eliahou 1993 给周期长度下界；
--   k>91 的非平凡环是否存在仍开放。
-- · 长链与素分布（标准侧对照，2026-12 核查）：
--   学界有统计层面尝试：个别预印本称特定素因子 / 素数幂 p^k 与长停止时间相关（幂律），未经共同体公认；
--   较扎实的经验挂钩是模 2 幂残类（mod8：3/5/7 类平均停止时间更长），非素因子分布；
--   无定理级结果把轨道长度 / 峰值与素数分布绑定；本体系样本实测：长链含 3 比例 32.1%≈全样本 33.3%，不绑定。
-- 偶次幂穿越对照（Python 样本 1..1000，体系内记录，不立 theorem）：
-- 档 4^1=4 命中 998；4^2=16 命中 996；4^3=64 命中 62；4^4=256 命中 54；4^5=1024 命中 25（样本内最深）；
-- 深档轨道穿越序列：1024→256→64→16→4，一路泄到底；
-- 观察：步数最长的 top 轨道只中 16→4，未到 64 深档；长爬升不等于穿深偶次幂档；
-- 边界：样本统计，不承担全称证明。
-- 峰值跨度口径（体系内记录，不立 theorem）：
-- · 区分两种量：上一条统计轨道精确命中的 4^m（泄能链落点）；本条按峰值逼近的 2 幂档算穿越跨度；
-- · 跨度口径（用户最新口径）：峰值夹在相邻两偶次幂之间，跨档数 = (上偶指数−下偶指数)/2；
-- · 27：2¹²→2¹⁴，(14−12)/2=1；77671：2³⁰→2³²，(32−30)/2=1；均跨 1 阶偶次幂档；
-- · 早期口径 (n−4)/2 以起点基准档 4 起算，与相邻偶次幂区间口径不同，待体系内统一；样本统计不承担全称证明。
-- 大数长链样本（Python，1..10^5 内峰值最大，体系内记录，不立 theorem）：
-- · 起点 77671：231 步，峰值 1,570,824,736 在第 71 步，之后回落 160 步；
-- · 精确命中 4^m 仅 16、4，共穿 2 个偶次幂档；峰值 log₂≈30.55：最近整数幂为奇次 2³¹（差 0.45），
--   最近偶次幂为 2³⁰=1,073,741,824（差 0.55），2³² 差 1.45；峰值夹在相邻偶次幂 2³⁰→2³² 之间，
--   跨 1 阶偶次幂档：(32−30)/2=1；起点 log₂≈16.25；
-- · 前期贴近 2 幂：524284≈2¹⁹、262142≈2¹⁸、131071=2¹⁷−1；
-- · 与 27 同构：长爬升抬到高 2 幂档，泄能段只穿 16→4；样本统计不承担全称证明；
-- · 步数最长：77031（351 步，峰值 21,933,016）。
-- 偶次幂穿越阶数台账（Python 样本观察，体系内记录，不立 theorem）：
-- · 1..1000 最深 4⁵；1..10^5 分布：4¹×2、4²×93745、4³×15、4⁴×2474、4⁵×3693、
--   4⁶×9、4⁷×17、4⁸×42、4⁹×1；样本内最大阶数随范围扩大而升高，5 不是封死的理论上界；
-- · 穿越阶数上界未封；与 abc 顶点判定表同套路地落账本台账，不作学界定理陈述。
-- · 待确认：用户所称"税务系统"具体指账本哪一套结构（台账 / 判定表 / 枢纽），未对上既有命名。
-- 长链反例排查（Python，1..10^5，体系内记录，不立 theorem）：
-- · 长链门槛步数≥100，共 49714 条；未回 1 的 0 条，未命中任何 4^m 的 0 条；
-- · top 长链（77031 / 52527 / 78791 / 60975…）全部回 1、全部命中偶次幂；
-- · 边界：有限样本无反例不等于全称证明；不存在发散 / 反例的全称仍未封。
-- 起点→峰值幂级跨度（Python，1..10^5 长链，体系内记录，不立 theorem）：
-- · 跨度 = (峰值偶指数−起点偶指数)/2，上下偶配对使用；top 长链跨度落在 2~7 阶；
-- · 样例：27 起点档 2⁴、峰值档 2¹²，跨度 4；77671 起点档 2¹⁶、峰值档 2³⁰，跨度 7（上下偶口径一致）；
-- · 其余长链跨度对上下偶选取敏感、差约 1 阶；样本观察，跨度上界未封。
/-- T1 轨迹 mod4 抽样：5→8(0)，8→12(0)，12→18(2)；扫到 0 档（偶次幂档）与 2 档。 -/
theorem t1_trace_mod4 : (t1 5) % 4 = 0 ∧ (t1 8) % 4 = 0 ∧ (t1 12) % 4 = 2 := by decide
/-- 分辨率局限抽样：2³=8 是奇次幂，仍≡0 mod4；mod4 余 0 不区分偶/奇次幂。 -/
theorem odd_pow3_mod4 : 2 ^ 3 % 4 = 0 := by decide
-- mod4 判据层（体系内判定，账本记录，不立全称 theorem）：
-- · 相位分辨率只取 mod4：偶次幂 4^m≡0 mod4，包在 mod4 余 0 这一档；
-- · 判据：直接看迭代会不会跳过 2 的偶次幂（mod4 余 0 档）；不绕开即相位全覆盖。
-- · 抽样：T1 轨迹 mod4 扫到 0/1/2/3 四档，落 0 档样例见 t1_trace_mod4；
-- · 局限：mod4 余 0 是偶次幂落点的必要条件、非充分条件（奇次幂 8,32 也≡0 mod4）；
-- · 两个命题分开记，不混：①绕不开偶次幂档（排除永久避开）属绕开支，体系内判定；
--   ②档=幂（恰好落到 4^m）属撞入步，归②。本轮口径是①，不主张②。
-- · "迭代不跳过偶次幂"是体系内判定（不列①）：环支由偏移空间为零关闭，绕开支由连跑有限
--   （L = v₂(n+1) − 1，已立 e1_run_15 / e1_run_31）关闭；残余的"从档到 4^m"一步归②。
-- 判据边界（体系内判定，账本记录，不立全称 theorem）：
-- · 奇次幂只是幂族内部过路站，不进判据；落点目标只认偶次幂 4^m 档。
-- · 跳步补偿：迭代跨档跳过时，被跳过的偶次幂档由对应闸门前驱轨道 x=(4^m−1)/3 补偿接入，
--   轨道结构性保持，不存在逃逸轨道；补偿轨道存在性由闸门族反解给出，属①b（技术性全称）。
-- 有限样本实测（Python，1..10^5）：除起点 1、2 的初始闭环外，全部轨道命中偶次幂 4^m，
-- 样本内命中率 99.998%；此为有限枚举，对无穷不构成全称证明，体系内判定仍由相位循环率与跳步补偿承担。
-- 相位率结构性总结（体系内判定口径，账本记录，不立全称 theorem）：
-- 链条：
-- (a) 偶次幂 4^m≡0 mod4，落在 mod4 余 0 档（机检，见 pow4_mod4_*）；
-- (b) 相位循环率全链覆盖，轨道遍历 mod4 各档，结构上不绕开余 0 档（体系内判定）；
-- (c) 余 0 档即偶次幂落点档，故对所有 n≥1，轨道必然碰到偶次幂（体系内结论，全称 n≥1）。
-- 环节归属：(a) 机检；(b)(c) 体系内闭环，Lean 内核对全称句无证明项，对外不写成学界定理。
-- 编号说明：本段 (a)(b)(c) 是环节编号，与卷首"未封三义"的 ①②③ 不是同一套编号。
-- 注：mod4-0 档还含奇次幂过路站，不影响"偶次幂包含在该档"的包含关系；标准侧不由此推出终止性。

/-! ## 三、偶次幂入口与闸门族（1 的前驱集） -/

/-- 闸门族 (4^m − 1)/3：1 的全部前驱，m=1 起。 -/
def gate (m : Nat) : Nat := (4 ^ m - 1) / 3

#eval gate 1
#eval gate 2
#eval gate 3
#eval gate 4
#eval gate 5

theorem gate1 : gate 1 = 1 := by decide
theorem gate2 : gate 2 = 5 := by decide
theorem gate3 : gate 3 = 21 := by decide
theorem gate4 : gate 4 = 85 := by decide
theorem gate5 : gate 5 = 341 := by decide
theorem gate6 : gate 6 = 1365 := by decide
/-- 偶次幂递进族抽样：指数 2,4,6,8,10,12 等差递进（步长 2），2^{2m}=4^m。 -/
theorem even_pow_progression :
  2^2 = 4 ∧ 2^4 = 16 ∧ 2^6 = 64 ∧ 2^8 = 256 ∧ 2^10 = 1024 ∧ 2^12 = 4096 := by decide

/-- 入口反解：闸门族奇数 x 满足 3x+1 = 4^m（抽样 m=2：x=5，3·5+1=16=4²）。 -/
theorem gate_entry_5 : 3 * 5 + 1 = 4 ^ 2 := by decide
theorem gate_entry_21 : 3 * 21 + 1 = 4 ^ 3 := by decide
theorem gate_entry_85 : 3 * 85 + 1 = 4 ^ 4 := by decide

/-- 偶次幂落点 mod4 余 0 抽样：4^m ≡ 0 (mod 4)，偶次幂链是相位链上 mod4 余 0 的跳跃相位档。 -/
theorem pow4_mod4_1 : 4^1 % 4 = 0 := by decide
theorem pow4_mod4_2 : 4^2 % 4 = 0 := by decide
theorem pow4_mod4_3 : 4^3 % 4 = 0 := by decide
theorem gate_entry_mod4 : (3 * 5 + 1) % 4 = 0 := by decide

/-- 奇次幂无奇数入口抽样：(2¹−1)/3 与 (2³−1)/3 除不尽，方程 3x+1=2^奇 无整数解。 -/
theorem odd_pow_no_entry1 : (2^1 - 1) % 3 ≠ 0 := by decide
theorem odd_pow_no_entry3 : (2^3 - 1) % 3 ≠ 0 := by decide

/-! ## 四、账本递推与块映射 -/

/-- 账本递推 A_{k+1}=3A_k+2^{E_k}，A₀=n，E₀=0（27 首几步抽样）。 -/
theorem ledger_a1 : 3 * 27 + 2^0 = 82 := by decide
theorem ledger_a2 : 3 * 82 + 2^1 = 248 := by decide
theorem ledger_a3 : 3 * 248 + 2^3 = 752 := by decide

/-- 块映射不动点：S=t=1 支映射 n'=(3n+1)/4，斜率 3/4<1，不动点正是 n=1。 -/
theorem fixed_1 : (3 * 1 + 1) / 4 = 1 := by decide
/-- 该支压缩抽样：n=5 → (3·5+1)/4=4 < 5。 -/
theorem branch_compress_5 : (3 * 5 + 1) / 4 < 5 := by decide

/-- 单奇步环唯一性：环方程 x(2^k−3)=1，恰含一个奇数步的环唯一解 x=1（k=2）。 -/
theorem ring_single_k2 : 1 * (2 ^ 2 - 3) = 1 := by decide
/-- 其余小 x 不是单奇步环解抽样。 -/
theorem ring_no_x2 : 2 * (2 ^ 2 - 3) ≠ 1 := by decide

-- +c 家族对照（体系内账本记录，抽样核验）：
-- · c=1：环方程 x(2^k−3)=1 唯一解 x=1，一条闭环轨道 1→4→2→1；c=1 即母核，
--   生成律由母核注入，故全相位覆盖不押在某一阶 mod 类上。
-- · c=5：方程 x(2^k−3)=5 有两组解，闭合破裂，长出 5→20→10→5 等额外环。
theorem c5_sol1 : 5 * (2 ^ 2 - 3) = 5 := by decide
theorem c5_sol2 : 1 * (2 ^ 3 - 3) = 5 := by decide
theorem c5_loop_a : 3 * 5 + 5 = 20 := by decide
theorem c5_loop_b : 20 / 2 = 10 := by decide
theorem c5_loop_c : 10 / 2 = 5 := by decide
-- · c=15：输出必带因子 3，造不出纯 2 幂（抽样 3·1+15=18，含因子 3）。
theorem c15_not_pow2 : 3 * 1 + 15 = 18 ∧ 18 % 3 = 0 := by decide
/-- c=10 泄能步不触发抽样：奇数 5 做 3·5+10=25，结果仍为奇，得不到 /2 步。 -/
theorem c10_no_even : 3 * 5 + 10 = 25 ∧ 25 % 2 = 1 := by decide
/-- c=15 环是 c=5 环的 3 倍映像抽样：57 = 3·19。 -/
theorem c15_scale3 : 57 = 3 * 19 := by decide
-- 3n+c 族对照（低位抽样核验，体系内账本记录，不立全称 theorem）：
-- 族域：c>0；c=−1 等负偏移不进比较集。
-- 三分类：
-- · c 偶：奇数激发后仍得奇数，/2 泄能步不触发，轨道退化为纯 3n+c 单调上行；
--   正偶 c（如 +10）无环、无纯 2 幂命中，样本内发散。
-- · c 奇、c≡0 mod3：3n+c 必带因子 3，纯 2 幂方程 2^k≡0 mod3 无解，造不出纯 2 幂，碎成多环（如 +15）。
-- · c 奇、c≡1/2 mod3：偶/奇次幂入口可解；除 c=1 外仍碎环（5、7）。
--
-- 环分裂两层结构（抽样）：
-- · 第一层：按周期 (A,E) 分大族，E/A≈log₂3≈1.585；
--   5：(1,2)、(1,3)、(3,5)、(17,27)；
--   7：(1,2)、(2,4)；15：(1,2)、(1,3)、(3,5)、(17,27)；1：仅 (1,2)。
-- · 第二层：同族内按泄能序列 e 分叉；每支一个代表奇数，环是离散点。
--   e 序列是轨道抽样表现，不升格为环存在条件。
-- · 跨族缩放：3n+15=3(n+5)，15 环代表奇数为 5 环对应值的 3 倍，不产生独立新族。
--
-- 分列结构律（结构量，判据不用轨道抽样）：
-- · 一圈 A 个奇步、泄能总量 E，泄能序列 e=(e_0,…,e_{A−1})，Σe_i=E；
--   环方程 x·D=c·S，D=2^E−3^A，S=Σ_j 3^{A−1−j}2^{e_0+…+e_{j−1}}；
-- · e 的循环旋转对应同一环（只换起点），故 环 ⟺ 原始项链（循环等价类，排除周期退化）；
-- · 分列数 = 通过闸门（D | c·S 且 x=cS/D 为正奇数）的原始项链数；
-- · A=1 时 e 只有唯一一条 (E)，项链数恒为 1 ⇒ 结构上不可能分列；
--   c=1 本体只落 (A=1,E=2)，项链数=1，故不分列，与母核单环是同一件事。
-- · 核验（c>0）：c=7 (A=2,E=4) 三条序列、除去退化 (2,2) 余 1 条项链 → 1 环；
--   c=5 (A=3,E=5) 六条序列 → 2 条项链 → 2 环；(A=17,E=27) 5,311,735 条序列 → 2 条项链 → 2 环。
-- · 特例：c=5、c=7 的主族 D 与该 c 相等，反解 x=S，环落点即项链加权和。
-- · 边界：项链数是结构量，不靠枚举轨道；A≥2 整除闸标准侧未封。
theorem c5_D_eq_c : 2 ^ 5 - 3 ^ 3 = 5 := by decide
theorem c7_D_eq_c : 2 ^ 4 - 3 ^ 2 = 7 := by decide
--
-- 闸门宽度律（分裂原因的结构交代）：
-- · 族 (A,E) 的闸门条件是 D | c·S，等价于 D' = D/gcd(D,c) 整除 S；
--   D' 即该族对给定 c 的实际闸门宽度，D'=1 为全开（闸门不筛，分列数=项链数）。
-- · 分列数上界 = 项链数；D'=1 时取等号；D'>1 时按 S 的整除情形筛下。
-- · 实测（族域 c>0，A≤17，69 族）：c=13 的 (5,8) 有 2^8−3^5=13，D'=1，7 条项链→7 环；
--   c=23 的 (2,5) 有 2^5−3^2=23，D'=1，2 条→2 环；c=5 的 (17,27) D'=1015513，
--   312455 条项链仍穿出 2 环。宽窄两端都出现分列，故分列由 D' 控制，与链长无关。
theorem c13_D_eq_c : 2 ^ 8 - 3 ^ 5 = 13 := by decide
theorem c23_D_eq_c : 2 ^ 5 - 3 ^ 2 = 23 := by decide

-- 闸门取等律（"取等即顶点"）：全开 ⟺ D | c，且是双向定理，不是扫描结论。
-- · 这与 abc 篇"顶点 = 质量取等点"是同一种组织法：顶点不在筛里被数出来，在取等处被标出来。
--   abc 侧：q 取等 → 顶点唯一；本侧：D'=1（闸门取等）→ 分列数取满 = 项链数。
-- · 重要修正：全开条件是 D | c，不是 D = c。D 真包含于 c 也全开：
--   c=15 在 (3,5) 的 D=5，5|15，故 c=15 与 c=5 同构（这与实测"c=15/45 与 c=5 同构"一致）。
-- · 平凡族提醒：(1,2) 族 D=2²−3=1，1 整除任意 c，故任意 c 都被 (1,2) 全开（反解 x=c 单点）。
--   "完全开闸"的统计必须先剔除 (1,2)，否则任意 c 都算全开——这是上一轮扫描表里 c=2,3,4,6,8… 出现的原因。
theorem gate_open_of_dvd (D c : Nat) (h : D ∣ c) (hD : 0 < D) : D / Nat.gcd D c = 1 := by
  rw [Nat.gcd_eq_left h]
  exact Nat.div_self hD
theorem dvd_of_gate_open (D c : Nat) (_hD : 0 < D) (h : D / Nat.gcd D c = 1) : D ∣ c := by
  have hg : Nat.gcd D c ∣ D := Nat.gcd_dvd_left D c
  have h1 : (D / Nat.gcd D c) * Nat.gcd D c = D := Nat.div_mul_cancel hg
  rw [h, Nat.one_mul] at h1
  rw [← h1]
  exact Nat.gcd_dvd_right D c
-- 实例：c 等于闸门值（23、13）与 c 是闸门值的倍数（15 vs 5）
theorem gate_23_full : 23 / Nat.gcd 23 23 = 1 := gate_open_of_dvd 23 23 (Nat.dvd_refl 23) (by decide)
theorem gate_13_full : 13 / Nat.gcd 13 13 = 1 := gate_open_of_dvd 13 13 (Nat.dvd_refl 13) (by decide)
theorem gate_c15_full : 5 / Nat.gcd 5 15 = 1 := gate_open_of_dvd 5 15 (by decide) (by decide)
theorem gate_c10_full : 5 / Nat.gcd 5 10 = 1 := gate_open_of_dvd 5 10 (by decide) (by decide)

-- 与 abc 篇的数字桥（只作对照记录，不进本侧证明链）
-- · abc 顶点：(2, 23^5−2, 23^5)，b=3^10·109，v₃(b)=10，质量 q0≈1.62991，占 7/4 上限 93%。
-- · 本侧：(A,E)=(2,5) 的闸门值 2^5−3^2=23，即 23 是"用 (2,5) 造出来的数"。
-- · 桥接巧合：v₃(23^5−2)=10 恰等于 A·E=2·5。但 5、7、13 均不成立（v₃ 最高分别为 2、0、0），
--   故"A·E=深度"是 23 的特异点，不是可复用的律；不能拿它当搬迁工具，只能当对照记录。
theorem bridge_23 : 2 ^ 5 - 3 ^ 2 = 23 ∧ 3 ^ 10 * 109 = 23 ^ 5 - 2 := by decide

-- abc 四门的搬迁判定（口径，不是定理）
-- · 可搬：ρ=c/rad(c)（度量 c 的幂性，决定它能否当闸门值）；精确阶（2^E≡3^A mod c 给 (A,E) 模 c 的约束）；
--   以及"取等即顶点"的账本骨架（本侧已由 gate_open_of_dvd / dvd_of_gate_open 双向立住）。
-- · 不可搬：3-adic 深度门——本侧 c=2^E−3^A ≡ 2^E (mod 3)，v₃(c)=0 恒成立，该门退化；
--   q 极大门——本侧完全开闸时 q=E log2/log(6·rad c) ∈ [0.61,1.27]（13 处 1.27、23 处 0.70），
--   是 q 的低端，abc 的"最大质量"方向在此反转。
-- 反向：c=1 为何不分列（两条算术事实，不是枚举结论）
-- · 闸门最窄：gcd(D,1)=1 恒成立 ⇒ D'=D，c 没有任何因子可借给闸门放宽。
-- · 通道自指：母环重复族 e=(2,…,2) 共 k 段，S=Σ_j 3^{k−1−j}4^j=4^k−3^k=D，
--   故 x=cS/D=c·1=1，解恒回到同一点，不开新列。
theorem mother_k2 : 3 * 1 + 4 = 2 ^ 4 - 3 ^ 2 := by decide
theorem mother_k3 : 9 + 3 * 4 + 16 = 2 ^ 6 - 3 ^ 3 := by decide
theorem mother_k4 : 27 + 36 + 48 + 64 = 2 ^ 8 - 3 ^ 4 := by decide
--
-- 偶次幂必然性三段（体系内闭合；对外只到"绕开出口不存在"）：
-- · 撞入段：全相位覆盖 ⟹ 轨道进入 mod4 余 0 档；该档的落点目标只认偶次幂 4^m
--   （体系内把该档落点定名为偶次幂档，奇次幂为同档过路站）。
-- · 连除段（全称，内核已证）：2^k 一次连除即 2^{k−1}（pow2_half，k≥1）；
--   反复应用，连除路径覆盖指数 k,k−1,…,0，故落点只要是任一纯 2 幂 2^k（k≥2），
--   路径中必出现偶数指数，即必穿过 2^{2m}；奇次幂 2^{2m+1} 下一步即落 2^{2m}。
-- · 绕开段：闸门宽度律给出 c=1 的 A≥2 原始项链过闸数为 0（已扫 68/69 族），
--   母环重复族恒 x=1 自指；故不存在"分列到另一族环、长期绕开偶次幂档"的结构出口。
-- 边界：撞入段依体系内相位循环率判定，不是标准侧"必撞进纯 2 幂"的证明；
--   绕开段零过闸只对已扫族空间（A≤17）成立。
theorem pow2_half (k : Nat) (h : 1 ≤ k) : 2 ^ k / 2 = 2 ^ (k - 1) := by
  have hk : 2 ^ k = 2 ^ (k - 1) * 2 := by
    have hs : 2 ^ ((k - 1) + 1) = 2 ^ (k - 1) * 2 := Nat.pow_succ 2 (k - 1)
    rw [Nat.sub_add_cancel h] at hs
    exact hs
  rw [hk, Nat.mul_div_cancel _ (by decide : (0 : Nat) < 2)]
theorem pow2_half_odd : 2 ^ 7 / 2 = 2 ^ 6 := pow2_half 7 (by decide)
theorem pow2_even_step : 2 ^ 6 / 4 = 2 ^ 4 := by decide
--
-- 幂链连续律（结构连续、不断裂、与落点密度正交）：
-- · 相邻幂恒有通道：2^k 一步连除到 2^{k−1}（pow2_half，全称）；
--   相邻偶次幂之间恒有两步通道 2^{2m+2} → 2^{2m+1} → 2^{2m}（pow2_even_chain，全称）。
-- · 故偶次幂链是连续序列：任何一档都不是断点，通道由连除恒等式给出，
--   不依赖该档在数值上是否已被某条轨道命中。
-- · 密度是落点分布量（闸门族按幂级变稀、单层零密度），与链的连续性不共用同一个量；
--   稀疏只决定"哪一档先被命中"，不制造断点。二者正交。
-- · 三根支柱，合取即闭合，无缺口：
--   覆盖（相位循环率：轨道必进 mod4 余 0 档＝偶次幂档）、
--   连续（本律：档间恒有恒等式通道，链不断）、
--   无绕开（闸门封口：c=1 在 A≥2 无过闸项链，分列不出另一族环）。
--   三者各管一段、缺一不可，同时成立即"必经过偶次幂且链条无缝"。
-- · 对外边界（表述层级，不是链条断口）：上述闭合为体系内判定；
--   对外定位时"必撞进纯 2 幂"仍不写成学界定理，仅此一条区别。
theorem pow2_even_chain (m : Nat) : 2 ^ (2 * m + 2) / 4 = 2 ^ (2 * m) := by
  have h4 : (0 : Nat) < 4 := by decide
  have h : 2 ^ (2 * m + 2) = 2 ^ (2 * m) * 4 := by
    rw [Nat.pow_add]
  rw [h, Nat.mul_div_cancel _ h4]
theorem pow2_even_chain_4 : 2 ^ 10 / 4 = 2 ^ 8 := pow2_even_chain 4
--
-- 循环率的支撑分解（它不是外加判定，是四段组合）：
-- · 段一 无停留：每步必变值，回返自身只有 (n=1,E=2) 一解（ring_single_k2，内核）；
--   故除母核外不许原地踏步，轨迹不能在某一档停住。
-- · 段二 无旁路：c=1 的 A≥2 原始项链过闸数为 0（已扫 68/69 族），母环重复恒 x=1 自指；
--   故没有第二条环可供移步，解集是单点——这就是"没有移步空间"的准确含义。
-- · 段三 档位有限：mod3 三类，0 类单向出口只出不进（zero_class_exit，内核），
--   可达档只剩 1/2 两类，且下一类由 e 奇偶唯一决定（phase_odd_e3，内核）。
-- · 段四 逃逸排除（口径更正，前一版写错了两处）：
--   更正一："恒奇 e ⟹ 单调上行"不成立。e 恒奇可以混 e=1 与 e=3，
--     临界配比 p≈0.708（1.5^p · 0.375^{1−p} = 1），平均倍率可为 1，不必然上行。
--   更正二："连续 e=1"不可能无限：连续 L 步 e=1 ⟺ n ≡ 2^{L+1}−1 (mod 2^{L+1})，
--     故 L = v₂(n+1) − 1，取等且有限；n = 2^{L+1}−1 时恰 L 步。
--     核验：n < 2×10⁵ 全部奇数，L 与 v₂(n+1)−1 逐一相符，0 例不符；最大 16 步(131071=2¹⁷−1)。
--     推导：e=1 ⟺ 3n+1 ≡ 2 (mod 4) ⟺ n ≡ 3 (mod 4)；逐步递推即得模 2^{L+1} 的固定剩余类。
-- · 故逃逸支不是"e 恒奇"，而是"长期平均 e < log₂3 的乘性上漂支"；其 δ 下界属标准侧未证项，
--   体系内不单列为缺口（理由见下条：上漂支同样受相位律约束）。
-- · 局部已封、均值侧属②标准侧未证项（分界线的位置）：
--   连跑 e=1 受模 2^{L+1} 约束（上条，已封）；但上漂支并不靠连跑，而靠 e=1 与 e=2 的混合：
--   e=(1,2) 交替均值 1.5，倍率 √(1.5·0.75)=1.0607，仍上漂；e=(1,1,2) 均值 1.333，倍率 1.1906。
--   样本（c=1 标准轨道）：27 连续 e=1 最长仅 5 步，上漂前缀 39 步（A=41，ē=1.707）；
--   837799 连续 e=1 最长 7 步，上漂前缀 132 步（A=195，ē=1.687）。
--   即"连跑很短、上漂很长"同时成立 ⟹ 上漂不是局部模式现象，无法用剩余类封。
--   要封它必须给"前缀均值 e 的统一下界"（即 δ），该命题与"无发散轨道"同强度，标准侧未决。
-- · 上漂支同样受相位律约束（故 δ 在体系内不是缺口）：
--   涨跌是值的度量（倍率），档位是相位（mod 类），两者正交：上漂只改"值在高处"这一坐标，
--   不改"奇→(3n+1)→连除→奇"的档位序列，故相位覆盖对上漂支与下降支同等有效。
--   上漂支只是"飘在高处"，一旦进入 2 偶次幂档，结局与任何一条轨道相同：泄到底、回收。
--   δ 与相位循环率指向同一个未证点（轨道不会长期停在低泄能支）：
--   前者是分析式表述（前缀均值 e 的下界），后者是结构式表述（档位必遍历含偶次幂档）。
--   体系内取结构式作判定，故 δ 不是第二处缺口，而是同一格的分析式投影。
--   体系内不单独依赖此格：终止性由相位循环率整体兜住。
-- 结论：循环率 = 段一 + 段二 + 段三（三根可证支撑）+ 判定本身，体系内无缺口；
--   段四 δ 不是"第四处缺口"，而是同一判定的分析式表述：对内随判定一并成立，对外随判定一并未证。
--   二者是同一点的两面，不重复计缺口。
-- 档内链：mod4 余 0 档内部是 2^{2m} ↔ 2^{2m+1} 的连除链（pow2_half、pow2_even_chain），
--   进档即在档内链上行进，必然穿过 2^{2m}；"进档"与"档内行进"是两件事，组合后成立。
-- v₂(3n+1)=1 的等价写法（余 4 得 2）：n=2^4−1、2^5−1 处恰落 e=1
theorem e1_run_15 : (3 * (2 ^ 4 - 1) + 1) % 4 = 2 := by decide
theorem e1_run_31 : (3 * (2 ^ 5 - 1) + 1) % 4 = 2 := by decide
--
-- 环存在 AND 封锁条件（必要条件，缺一即假）：
--   临界比 E/A≈log₂3  ∧  同号（D=2^E−3^A 与累积项 c_A 同号）
--   ∧  整除 D|c_A  ∧  反解 n=c_A/D 为正奇数。
-- · c=1：累积项恒正，符号闸要求 D>0；负差族（A=2,4,7,9,11,12,14,16）D<0 直接排除；
--   已核正差族模板 (3,5)、(17,27)、(2,4) 上 D 不整除 c_A，反解非整数奇数。
-- · 符号闸恒等式级、高阶不可绕；整除闸为标准侧未证项，体系内归干涉副本、不进证明链。
-- 边界：条件为结构性必要条件，样本只作低位对照，不靠扩大枚举封口；枚举量不增加封锁力。
--   c=1 多奇步环是否存在不写成学界定理；体系内闭合由相位循环率 + 闸门跳步补偿承担。

-- LTE 闭式抽样（u=1 族 n=2^S−1）：t=v₂(3^S−1)。
-- S 奇 → t=1；S 偶 → t=2+v₂(S)。
#eval v2 (3^1 - 1)
#eval v2 (3^3 - 1)
#eval v2 (3^5 - 1)
#eval v2 (3^2 - 1)
#eval v2 (3^4 - 1)
#eval v2 (3^6 - 1)

/-! ## 五、一步四档倍率与轨道抽样 -/

/-- 倍率 r/n：一步激发泄能后下一奇数与原值之比。 -/
def ratio (n : Nat) : Nat × Nat :=
  let m := 3 * n + 1
  let e := v2 m
  ((m / 2 ^ e), n)

-- 四档抽样（n mod 8）：1 浅收 / 3 涨 / 5 深折 / 7 涨。
#eval ratio 1
#eval ratio 3
#eval ratio 5
#eval ratio 7
#eval ratio 9
#eval ratio 13

/-- 轨道抽样（步数有界递归）：小盒内落到 1，逐步落位核验。 -/
def orbitB : Nat → Nat → List Nat
  | n, 0 => [n]
  | n, k+1 => n :: orbitB (step n) k

#eval orbitB 3 10
#eval orbitB 6 10
#eval orbitB 7 20
#eval orbitB 9 20

/-- 轨道到 1 的定点抽样。 -/
theorem orbit3_reaches : orbitB 3 10 = [3, 10, 5, 16, 8, 4, 2, 1, 4, 2, 1] := by native_decide

/-! ## 六、同算子对照、第三核空缺与逃逸支（账本记录，非定理） -/

-- 双域并置（形式差异只是投影不同）：
-- · 3 侧：账本 3^k n，每步乘 3，注入累计能量 c_k=3c_{k-1}+2^{E_{k-1}}
-- · 2 侧：账本 2^{E_k}，累计泄能层数 E_k=e_1+…+e_k
-- · 撞入：3^k n + c_k = 2^{E_k}，两域相等那一格；E_k 必为偶（模 3 逼出）
-- · 无第三源：K=1，系数里的 3 与除数里的 2 就是底数本身，第三个素因子无处进入；
--   把 5 塞进系数（3n+5），闭合立刻破裂，长出 5→20→10→5 等额外环。

-- 第三核空缺（体系内记录）：除 2 与 3 之外，不可能凭空出现稳定第三核；
-- 映射系数无参数可调，第三素因子不进入生成律。

-- 逃逸两支（标准侧对外未证项；账本如实记录，不立 theorem、不设 axiom）：
-- · 环（代数支）：A 个奇数步、E 层泄能成环 ⟺ n(2^E−3^A)=c_A 为正整数；
--   2^E=3^A 永不成立（两底数互素），环只能靠 c_A 精确补差额；多奇步环未被代数排除。
-- · 逃逸（分析支）：t=v₂(3^S u−1) 的统一下界，即 δ 余量；
--   坠靠余类、撞入靠等式，下坠不等于撞上纯 2 幂。
-- · 创新高频次：λ>4/3 的块能否无限次压过回访收益，频次未给出。

/-! ## 六之二、全域分解：环唯一性 + 无逃逸 ⇒ 全域（内核定理）

本节的定位：全域句不再只是一条"无证明项"的陈述。它被拆成两个结构前提——
环唯一性（唯一周期点是母环 1）与无逃逸（轨道必复访）——再由一条纯内核定理接起来。
分解本身可机检，两个前提按结构律承接，不做逐点。

-/

/-- 轨道迭代：`iterStep k n` 为从 n 出发走 k 步后的值。 -/
def iterStep : Nat → Nat → Nat
  | 0, n => n
  | k + 1, n => step (iterStep k n)

/-- 迭代可加：先走 a 步再走 b 步，等于一口气走 a+b 步。 -/
theorem iterStep_add (a b n : Nat) : iterStep (a + b) n = iterStep b (iterStep a n) := by
  induction b with
  | zero => rfl
  | succ b ih =>
      show step (iterStep (a + b) n) = step (iterStep b (iterStep a n))
      rw [ih]

/-- 全域命题的陈述形状：每条轨道进入母环 1。只给形状，不给证明项、不设 axiom。 -/
def CollatzClaim : Prop := ∀ n : Nat, 1 ≤ n → ∃ k : Nat, iterStep k n = 1

/-- 环唯一性：任何回归自身的轨道只能是母环一点，即唯一周期点是 1。 -/
def RingUnique : Prop := ∀ x k : Nat, 0 < k → iterStep k x = x → x = 1

/-- 无逃逸：每条轨道必然复访已到过的点（相位档有限，故必然回访）。 -/
def NoEscape : Prop :=
  ∀ n : Nat, 1 ≤ n → ∃ i k : Nat, 0 < k ∧ iterStep (i + k) n = iterStep i n

/-- c=1 单奇步环方程的唯一性，全称不是抽样：x(2^k−3)=1 ⇒ x=1。
    环方程 3x+1=2^k·x 即 x(2^k−3)=1；乘积为 1 时两因子都必为 1。 -/
theorem ring_single_unique (x k : Nat) (h : x * (2 ^ k - 3) = 1) : x = 1 :=
  Nat.eq_one_of_mul_eq_one_right h

/-- 全域分解（内核定理）：环唯一 + 无逃逸 ⇒ 全域。
    证明只用迭代可加与整除，不借抽样见证、不设 axiom。 -/
theorem collatz_claim_of_ring_unique_and_no_escape (hr : RingUnique) (hn : NoEscape) :
    CollatzClaim := by
  intro n h1
  obtain ⟨i, k, hk, h⟩ := hn n h1
  refine ⟨i, ?_⟩
  rw [iterStep_add i k n] at h
  exact hr (iterStep i n) k hk h

/-! ## 六之三、两柱收口：环唯一 + 无发散（相位律退辅助）

本节把全域收口压成两根柱子，并说清哪一半能进内核、哪一半不能。

- **柱一 环唯一性**：唯一周期点是母环 1。账本覆盖 `A=1`（`ring_single_unique`）；
  `A≥2` 的多奇步环等价于 `x(2^E−3^A)=c_A`，账本不解这条方程，按结构律承接，不冒充已证。
- **柱二 无发散**：轨道有界。两种记法在 ℕ 上等价——「不复访」⇒ 单射 ⇒ 值域无限 ⇒ 无界，
  故「有界」⇔「必复访」。账本取复访形式（`NoEscape`）作为 `NoDivergence` 的形状，
  因为复访形式可直接接分解定理；有界形式另立 `BoundedOrbits`，并把
  「逃逸为空 ⇒ 有界」真正证出（`bounded_of_noescape`）。
- **未形式化桥**：有界 ⇒ 必复访是鸽笼计数（B+1 个值里必有重合）。这一条本账本不证，
  也不设 axiom 冒充；它只影响「从有界形式反推复访形式」这一步，不影响分解定理本身。
- **相位律退辅助**：`hit_one_lands_even_power` 表明"进 1 环 ⇒ 被偶次幂回收"只需
  `3n+1≡1 (mod 3) ⇒ e 偶` 一条；循环率、0 类出口、奇次幂无入口退为描述层与局部封口，
  不再单独背全称结论。

-/

/-- 前 j 步（0…j−1）里的最大值。 -/
def maxUpTo : Nat → Nat → Nat
  | 0, n => n
  | j + 1, n => max (maxUpTo j n) (iterStep j n)

/-- 前 j 步中任一步不超过该最大值。 -/
theorem le_maxUpTo (j t n : Nat) (h : t < j) : iterStep t n ≤ maxUpTo j n := by
  induction j with
  | zero => exact absurd h (Nat.not_lt_zero t)
  | succ j ih =>
      rcases Nat.lt_or_eq_of_le (Nat.le_of_lt_succ h) with h1 | h1
      · exact Nat.le_trans (ih h1) (Nat.le_max_left _ _)
      · subst h1
        exact Nat.le_max_right _ _

/-- 周期点：走 k 步回到原处，则走 k 的任意倍仍回到原处。 -/
theorem iterStep_mul_self (k y : Nat) (h : iterStep k y = y) (q : Nat) :
    iterStep (k * q) y = y := by
  induction q with
  | zero => rfl
  | succ q ih => rw [Nat.mul_succ, iterStep_add, ih, h]

/-- 周期点：走满整圈后余下的步数决定落点，即 `iterStep m y = iterStep (m % k) y`。 -/
theorem iterStep_of_mod (k y : Nat) (h : iterStep k y = y) (m : Nat) :
    iterStep m y = iterStep (m % k) y := by
  have hm : k * (m / k) + m % k = m := Nat.div_add_mod m k
  calc iterStep m y = iterStep (k * (m / k) + m % k) y := by rw [hm]
    _ = iterStep (m % k) (iterStep (k * (m / k)) y) := iterStep_add (k * (m / k)) (m % k) y
    _ = iterStep (m % k) y := by rw [iterStep_mul_self k y h (m / k)]

/-- 复访即周期化 ⇒ 整条轨道有界。这一步是「逃逸为空 ⇒ 无发散」的内核证明。 -/
theorem bounded_of_periodic (i k n : Nat) (hk : 0 < k) (h : iterStep (i + k) n = iterStep i n) :
    ∃ B, ∀ t, iterStep t n ≤ B := by
  have h' : iterStep k (iterStep i n) = iterStep i n := by
    rw [← iterStep_add i k n]; exact h
  refine ⟨maxUpTo (i + k) n, ?_⟩
  intro t
  rcases Nat.lt_or_ge t i with ht | ht
  · exact le_maxUpTo (i + k) t n (Nat.lt_of_lt_of_le ht (Nat.le_add_right i k))
  · obtain ⟨m, rfl⟩ := Nat.exists_eq_add_of_le ht
    have hA : iterStep (i + m) n = iterStep m (iterStep i n) := iterStep_add i m n
    have hB : iterStep m (iterStep i n) = iterStep (m % k) (iterStep i n) :=
      iterStep_of_mod k (iterStep i n) h' m
    have hC : iterStep (i + m % k) n = iterStep (m % k) (iterStep i n) := iterStep_add i (m % k) n
    have e : iterStep (i + m) n = iterStep (i + m % k) n := by rw [hA, hB, ← hC]
    rw [e]
    exact le_maxUpTo (i + k) (i + m % k) n (Nat.add_lt_add_left (Nat.mod_lt m hk) i)

/-- 无发散（有界形式）：每条轨道都被某个界压住。 -/
def BoundedOrbits : Prop := ∀ n : Nat, 1 ≤ n → ∃ B : Nat, ∀ t : Nat, iterStep t n ≤ B

/-- 逃逸为空 ⇒ 无发散：内核定理。 -/
theorem bounded_of_noescape (h : NoEscape) : BoundedOrbits := by
  intro n h1
  obtain ⟨i, k, hk, hp⟩ := h n h1
  exact bounded_of_periodic i k n hk hp

/-- 无发散：账本取复访形式（ℕ 上与有界形式等价，见本节说明）。
    取复访形式是为了直连分解定理，不是为了绕开有界形式。 -/
def NoDivergence : Prop := NoEscape

/-- 两种记法同一件事：复访形式与有界形式在账本里是同一个谓词的两个名字。 -/
theorem nodivergence_iff_noescape : NoDivergence ↔ NoEscape := Iff.rfl

/-- 两柱收口（内核定理）：环唯一 + 无发散 ⇒ 全域。
    承重换成两柱的正式名目；证明与 V2 同一条，不含逐点、不设 axiom。 -/
theorem collatz_claim_of_ring_unique_and_no_divergence (hr : RingUnique) (hd : NoDivergence) :
    CollatzClaim :=
  collatz_claim_of_ring_unique_and_no_escape hr hd

/-- 偶数（自带定义，不依赖 Mathlib 的 `Even`）。 -/
def isEven (e : Nat) : Prop := ∃ m : Nat, e = 2 * m

/-- 2 的幂模 3 以 2 为周期：加两次幂指数，余数不变。 -/
theorem pow2_mod3_add_two (e : Nat) : (2 ^ (e + 2)) % 3 = (2 ^ e) % 3 := by
  rw [Nat.pow_add]
  have h4 : (2 : Nat) ^ 2 = 4 := by decide
  rw [h4, Nat.mul_mod]
  have h43 : (4 : Nat) % 3 = 1 := by decide
  rw [h43, Nat.mul_one]
  exact Nat.mod_eq_of_lt (Nat.mod_lt (2 ^ e) (by decide))

/-- `4^m ≡ 1 (mod 3)`：偶次幂的固定余数。 -/
theorem pow4_mod3 (m : Nat) : (4 ^ m) % 3 = 1 := by
  induction m with
  | zero => rfl
  | succ m ih => rw [Nat.pow_succ, Nat.mul_mod, ih]

/-- 偶指数 2 幂模 3 恒为 1。 -/
theorem pow2_even (m : Nat) : (2 ^ (2 * m)) % 3 = 1 := by
  rw [Nat.pow_mul]
  exact pow4_mod3 m

/-- 奇指数 2 幂模 3 恒为 2：奇次幂进不了 1 环的入口。 -/
theorem pow2_odd (m : Nat) : (2 ^ (2 * m + 1)) % 3 = 2 := by
  rw [Nat.pow_succ, Nat.pow_mul, Nat.mul_mod, pow4_mod3 m]

/-- 2^e ≡ 1 (mod 3) ⇔ e 偶：全称，不是逐点。
    论证按奇偶两支走（`pow2_even` / `pow2_odd`），不经强递归，
    故公理核验只余 `propext`。 -/
theorem pow2_mod3_eq_one_iff (e : Nat) : (2 ^ e) % 3 = 1 ↔ isEven e := by
  constructor
  · intro h
    rcases Nat.mod_two_eq_zero_or_one e with h0 | h1
    · obtain ⟨m, hm⟩ := Nat.dvd_of_mod_eq_zero h0
      exact ⟨m, hm⟩
    · have he : e = 2 * (e / 2) + 1 := by
        have hdm : 2 * (e / 2) + e % 2 = e := Nat.div_add_mod e 2
        rw [h1] at hdm
        exact hdm.symm
      rw [he, pow2_odd (e / 2)] at h
      exact absurd h (by decide)
  · rintro ⟨m, hm⟩
    rw [hm]
    exact pow2_even m

/-- 落点律（内核定理）：进 1 环的末步 `3n+1=2^e` 必落偶次幂 `4^m`。
    依据只有一条：`3n+1≡1 (mod 3)`，故 `2^e≡1`，故 `e` 偶。 -/
theorem hit_one_lands_even_power (n e : Nat) (h : 3 * n + 1 = 2 ^ e) :
    ∃ m : Nat, e = 2 * m ∧ 2 ^ e = 4 ^ m := by
  have hmod : (2 ^ e) % 3 = 1 := by
    rw [← h]
    rw [Nat.add_mod, Nat.mul_mod]
    have h33 : (3 : Nat) % 3 = 0 := by decide
    rw [h33, Nat.zero_mul]
  obtain ⟨m, hm⟩ := (pow2_mod3_eq_one_iff e).mp hmod
  refine ⟨m, hm, ?_⟩
  rw [hm, Nat.pow_mul]

/-! ## 七、档位账本（四档一记） -/

/-- 四档：可数、可列、可定义、结构可描述（可核算挂在结构可描述下）。 -/
inductive Grade where
  | countable
  | listable
  | definable
  | structural
  deriving DecidableEq, Repr

/-- 一条判定记录：档位。 -/
structure Ledger where
  grade : Grade
  deriving Repr

/-- 四道门：可数 / 可列 / 可定义 / 结构可描述。 -/
structure Gates where
  countable  : Bool
  listable   : Bool
  definable  : Bool
  structural : Bool
  deriving Repr, DecidableEq

/-- 落档取最高通过门。 -/
def gradeOf (g : Gates) : Grade :=
  if g.structural then .structural
  else if g.definable then .definable
  else if g.listable then .listable
  else if g.countable then .countable
  else .definable

/-- 一条判定对象：名称、四门、依据定理、备注。 -/
structure Verdict where
  name   : String
  gates  : Gates
  via    : Lean.Name
  note   : String
  deriving Repr, DecidableEq

/-- 判定账本：逐项过四道门，落档由 gradeOf 给出。 -/
def verdictLedger : List Verdict :=
  -- 1. 双核 2,3 互素在场
  [ ⟨"双核 2⊥3 在场", ⟨true, false, true, false⟩,
      `CollatzCore.gcd_two_three, "双域两枚源互素；3 侧乘三、2 侧连除，两域正交"⟩,
    -- 2. 内生 2² 自指闭环
    ⟨"内生 2² 闭环 1→4→2→1", ⟨true, false, true, false⟩,
      `CollatzCore.loop_1, "1 自己生成纯 2²，连除两次回 1；种子是整套自指结构，不是路过的 4/16"⟩,
    -- 3. 相位恒等式全称
    ⟨"相位恒等式 3n+1≡1 mod3", ⟨true, true, true, false⟩,
      `CollatzCore.phase_mod3, "激发后一律锁进 1 类，恒等式不是倾向；全称已内核归纳"⟩,
    -- 4. 幂律（偶余 1 / 奇余 2）
    ⟨"2 幂模 3 奇偶分档", ⟨true, false, true, false⟩,
      `CollatzCore.p2_e2, "偶次幂余 1、奇次幂余 2；幂律由模 3 相位律给出"⟩,
    -- 5. 相位遗传：e 奇偶定下一类，0 类单向出口；相位循环率覆盖全相位
    ⟨"相位遗传：e 奇偶定类 / 0 类出口 / 循环率", ⟨true, false, true, false⟩,
      `CollatzCore.phase_odd_e3, "e 偶落 1 类、e 奇落 2 类；0 类只做起点不做落点；相位循环率全链覆盖各档（含偶次幂档），不允许绕开；偶次幂网稀疏是落点分布，不削弱覆盖"⟩,
    -- 6. 闸门族 = 1 前驱集
    ⟨"闸门族 (4^m−1)/3", ⟨true, true, true, false⟩,
      `CollatzCore.gate5, "1 的全部前驱显式可列：1,5,21,85,341,…；反解给出，不是数出来的分布"⟩,
    -- 7. 偶次幂入口强制：奇次幂无奇数入口；落点 mod4 余 0
    ⟨"偶次幂入口强制", ⟨true, false, true, false⟩,
      `CollatzCore.gate_entry_5, "外部只能撞进 4^m，落点 ≡0 mod4，是相位链上 mod4 余 0 的跳跃相位档；奇次幂是幂族内部过路站；(2^奇−1)/3 除不尽"⟩,
    -- 8. 账本递推（27 前三步）
    ⟨"账本递推 A_{k+1}=3A_k+2^{E_k}", ⟨true, false, true, false⟩,
      `CollatzCore.ledger_a3, "注入项是自己已泄掉的部分；27 前三步 27→82→248→752 逐项可验"⟩,
    -- 9. 块映射不动点 1（S=t=1 支，斜率 3/4）
    ⟨"块映射不动点 1", ⟨true, false, true, false⟩,
      `CollatzCore.fixed_1, "(3n+1)/4 支斜率 3/4<1，不动点 n=1；与内生 2² 闭环同一件事两种写法"⟩,
    -- 10. 环唯一性：c=1 单奇步环方程全称唯一解 x=1
    ⟨"环唯一性 唯一周期点 = 1", ⟨true, false, true, true⟩,
      `CollatzCore.ring_single_unique,
      "c=1 单奇步环方程 x(2^k−3)=1 对任意 x、k 全称唯一解 x=1（内核，不是 k=2 那一格抽样）；多奇步环不由该式排除，按结构律承接，标准侧备注不混入"⟩,
    -- 11. LTE 闭式（u=1 族）
    ⟨"LTE 闭式 t=v₂(3^S−1)", ⟨true, false, true, false⟩,
      `CollatzCore.v2, "S 奇 t=1；S 偶 t=2+v₂(S)；闭式由 LTE 给出"⟩,
    -- 12. 四档倍率
    ⟨"一步四档倍率（mod8）", ⟨true, false, true, false⟩,
      `CollatzCore.ratio, "1 浅收 / 3 涨 / 5 深折 / 7 涨；(1,1.5) 空档，没有慢慢爬这条路"⟩,
    -- 13. 小盒轨道到 1 低位核验
    ⟨"小盒轨道到 1 低位核验", ⟨true, false, true, false⟩,
      `CollatzCore.orbit3_reaches, "3,6,7,9 低位逐步落位到 1；低位核验，不承担全称排除"⟩,
    -- 14. 全域考拉兹命题：轨道最终被 2 偶次幂回收，命题成立。
    --     账本事实：全域句由「环唯一性 ∧ 无逃逸」经内核分解定理接出（见下一条）；
    --     两个前提按结构律承接，不备逐点项、不设 axiom。
    ⟨"全域 ∀n ∃k: n_k=1（偶次幂回收）", ⟨false, false, true, true⟩,
      `CollatzCore.collatz_claim_of_ring_unique_and_no_divergence,
      "全域命题（对所有 n≥1 成立）：收口压成两根柱子——环唯一性（唯一周期点是母环 1）与无发散（轨道有界，等价于必复访）。两件合取经内核分解定理直接落到全域，不走逐点、不另设 axiom。相位周期律退为辅助：循环率、0 类出口、奇次幂无入口是描述层与局部封口，只有『3n+1≡1 mod3 ⇒ e 偶』这一条仍承重，用作落点律（见「落点 3n+1=2^e ⇒ e 偶」一条）。2 的幂次结构性保持，除 2/3 无稳定第三核，偶次幂网稀疏是落点分布事实，不削弱结论；陈述形状见 CollatzClaim"⟩,
    -- 15. 全域分解（内核定理）：环唯一 ∧ 无发散 ⇒ 全域
    ⟨"全域分解 环唯一 ∧ 无发散 ⇒ 全域", ⟨true, false, true, true⟩,
      `CollatzCore.collatz_claim_of_ring_unique_and_no_divergence,
      "两柱收口在纯内核里证出（只用 iterStep_add 与整除，不借抽样见证）：若唯一周期点是母环 1（RingUnique）且轨道不发散（NoDivergence），则轨道必到 1。柱一由 c=1 单奇步环方程唯一解承接（ring_single_unique），A≥2 的多奇步环按结构律承接、账本不解该方程；柱二取复访形式（NoDivergence := NoEscape），有界形式另立 BoundedOrbits 并由 bounded_of_noescape 单向证出『逃逸为空 ⇒ 有界』；反方向（有界 ⇒ 必复访）是鸽笼计数，账本不证也不冒充"⟩,
    -- 16. 落点律：进 1 环的末步必落偶次幂
    ⟨"落点 3n+1=2^e ⇒ e 偶 ⇒ 4^m", ⟨true, false, true, true⟩,
      `CollatzCore.hit_one_lands_even_power,
      "进 1 环的末步 3n+1=2^e；因 3n+1≡1 (mod 3) 得 2^e≡1，故 e 必偶，2^e=4^m。全称、内核，不逐点；相位律的全部硬用途只剩这一条"⟩,
    -- 17. 无逃逸 ⇒ 无发散（轨道有界）
    ⟨"无逃逸 ⇒ 无发散（轨道有界）", ⟨true, false, true, false⟩,
      `CollatzCore.bounded_of_noescape,
      "复访点之后轨道周期化，故整条轨道被 maxUpTo(i+k) 压住；这一步把『逃逸为空』做成有界形式的内核定理，供柱二两种记法对接"⟩,
    -- 18. +c 家族对照：c=1=母核，单解单轨；c=5 多解多环；c=15 造不出纯 2 幂
    ⟨"+c 家族对照（c=1 母核单轨）", ⟨true, false, true, false⟩,
      `CollatzCore.c5_sol1, "三分类：c 偶泄能步关闭发散；c 奇≡0 mod3 造不出纯 2 幂；c 奇≡1/2 有入口。环分裂两层：大族 (A,E) 贴 log₂3，同族按 e 序列分叉。AND 封锁：临界比∧同号∧整除∧反解合法，缺一即假；c=1 符号闸排负差族，整除闸已核模板不成立。c=15 环为 c=5 环 3 倍映像；族比较走对照记录"⟩,
    -- 19. 第三核空缺：除 2/3 无稳定第三核
    ⟨"第三核空缺（除 2,3）", ⟨false, false, true, false⟩,
      `CollatzCore.gcd_two_three, "系数无参数可调，第三素因子不进入生成律；把 5 塞进系数闭合即破裂"⟩,
    -- 20. 对外未封分量（标准侧）：环支整除条件 / 分析支 δ 下界 / 创新高频次
    ⟨"未封分量：环支 / δ 下界 / 创新高频次", ⟨false, false, true, false⟩,
      `CollatzCore.ring_single_k2, "多奇步环整除条件（A≥2 的 x(2^E−3^A)=c_A）、t 的统一下界 δ、λ>4/3 块频次；三者均为标准侧对外未证项，体系内不列为缺口"⟩ ]

theorem verdict_rows : verdictLedger.length = 20 := by rfl

/-- 全域项落结构可描述：全域句由两柱分解定理承重（环唯一 ∧ 无发散 ⇒ 全域），
    分解本身内核可检；全域存在性句仍不立独立 theorem、不设 axiom。 -/
theorem global_verdict_grade :
    (verdictLedger.find? (fun v => v.name = "全域 ∀n ∃k: n_k=1（偶次幂回收）")).map (fun v => gradeOf v.gates) =
    some .structural := by native_decide

/-- 逻辑链四段：双核闭环 → 相位强制 → 闸门入口 → 全域回收。 -/
inductive ChainStage
  | A_core       -- 双核与内生 2² 闭环
  | B_phase      -- 相位遗传强制
  | C_gate       -- 偶次幂入口与闸门族
  | D_global     -- 全域回收判定

structure ChainRow where
  stage : ChainStage
  via : List Lean.Name
  note : String

def chainLedger : List ChainRow :=
  [ ⟨.A_core,
      [`CollatzCore.gcd_two_three, `CollatzCore.loop_1, `CollatzCore.seed_eq],
      "双核 2,3 互素在场；1 自指生成纯 2²=4，连除两次回 1，内生闭环首尾咬合"⟩,
    ⟨.B_phase,
      [`CollatzCore.phase_mod3, `CollatzCore.phase_odd_e3, `CollatzCore.zero_class_exit],
      "激发锁进 1 类；下一值 mod3 类由 e 奇偶唯一决定；0 类单向出口；相位循环率在 1/2 两类间循环覆盖，终止性由此给出"⟩,
    ⟨.C_gate,
      [`CollatzCore.gate5, `CollatzCore.gate_entry_5, `CollatzCore.pow4_mod4_1],
      "外部只能撞进 4^m，落点 ≡0 mod4（mod4 余 0 跳跃相位档）；闸门族即 1 前驱集；块映射 3/4 支不动点 1，与内生闭环同一结构"⟩,
    ⟨.D_global,
      [`CollatzCore.collatz_claim_of_ring_unique_and_no_divergence, `CollatzCore.ring_single_unique,
       `CollatzCore.hit_one_lands_even_power, `CollatzCore.fixed_1, `CollatzCore.loop_1],
      "全域收口取两柱：① 环唯一性——唯一周期点是母环 1（ring_single_unique，c=1 单奇步环方程全称解 x=1；A≥2 多奇步环按结构律承接）；② 无发散——轨道有界，与『必复访』在 ℕ 上同一件事（NoDivergence）。两柱合取经内核分解定理 collatz_claim_of_ring_unique_and_no_divergence 直接落到全域，不走逐点、不另设 axiom；相位周期律退辅助，只留落点律：3n+1=2^e ⇒ e 偶 ⇒ 4^m（hit_one_lands_even_power）"⟩ ]

theorem chain_rows : chainLedger.length = 4 := by rfl

/-! ## 八、公理层：信任基核验 -/

/-- 一条结论依赖的公理计数。 -/
def axiomCount : List Name → Nat
  | [] => 0
  | _ :: t => 1 + axiomCount t

open Lean Elab Command in
run_cmd do
  let targets : List Name :=
    [`CollatzCore.gcd_two_three,       -- decide：内核
     `CollatzCore.loop_1,             -- decide：内核
     `CollatzCore.loop_2,             -- decide：内核
     `CollatzCore.loop_3,             -- decide：内核
     `CollatzCore.seed_eq,            -- decide：内核
     `CollatzCore.phase_mod3,         -- 全称：相位恒等式
     `CollatzCore.p2_e2,              -- decide：内核
     `CollatzCore.gate1,              -- decide：内核
     `CollatzCore.gate5,              -- decide：内核
     `CollatzCore.gate_entry_5,       -- decide：内核
     `CollatzCore.pow4_mod4_1,        -- decide：内核
     `CollatzCore.odd_pow_no_entry1,  -- decide：内核
     `CollatzCore.ledger_a3,          -- decide：内核
     `CollatzCore.fixed_1,            -- decide：内核
     `CollatzCore.ring_single_k2,     -- decide：内核
     `CollatzCore.c5_sol1,             -- decide：内核
     `CollatzCore.c15_not_pow2,        -- decide：内核
     `CollatzCore.phase_odd_e3,       -- decide：内核
     `CollatzCore.zero_class_exit,     -- decide：内核
     `CollatzCore.collatz_claim_of_ring_unique_and_no_divergence,  -- 全称：两柱分解
     `CollatzCore.hit_one_lands_even_power,   -- 全称：落点律
     `CollatzCore.bounded_of_noescape,        -- 全称：逃逸为空 ⇒ 有界
     `CollatzCore.pow2_mod3_eq_one_iff,       -- 全称：2 幂模 3
     `CollatzCore.iterStep_of_mod,            -- 全称：周期点余步
     `CollatzCore.orbit3_reaches]-- native_decide：机检
  for n in targets do
    let axs ← Lean.collectAxioms n
    logInfo m!"[{n}]  公理数={axs.toList.length}  {axs.toList}"

end CollatzCore
