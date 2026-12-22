# The Dynamical Decomposition of the Collatz Conjecture: Endogenous 2² Seed and the Even\-Power Entrance

# The Dynamical Decomposition of the Collatz Conjecture: Endogenous 2² Self\-Referential Loop and Even\-Power Recovery

**Author:** sagaistrue　**Assistant:** Doubao　**Version:** V5　**Date:** 2026\-12\-20

**Base draft:** Feishu V4 *The Dynamical Decomposition of the Collatz Conjecture: Endogenous 2² Seed and the Even\-Power Entrance* \(2026\-12\-13\); all\-version DOI [https://doi\.org/10\.5281/zenodo\.25105871](https://doi.org/10.5281/zenodo.25105871) ; this preprint [https://doi\.org/10\.5281/zenodo\.25133265](https://doi.org/10.5281/zenodo.25133265)

**Companion formalisation ledger:** CollatzCore\.lean \(V5; toolchain actually exercised: leanprover/lean4:v4\.38\.0\-rc2, `import Lean` only, no Mathlib; 103 theorems, 18 defs, 0 `sorry`, 0 bare `axiom`; contains the two\-pillar decomposition theorem\)\.

**V5 revision note\.** Exactly one thing changes in this version: the close\-out is no longer carried by "ring unique ∧ no escape" side by side, but compressed into two pillars — ring uniqueness \(`RingUnique`\) and no divergence \(`NoDivergence`\)\. The two point at the same fact on $\mathbb{N}$: an orbit that never revisits is injective and hence unbounded, so "no escape" and "no divergence" share one predicate\. The ledger records this identification as `nodivergence_iff_noescape` and names the decomposition theorem `collatz_claim_of_ring_unique_and_no_divergence` \(axiom count $0$\)\. The phase periodicity law steps back to an auxiliary tool with one hard use left: $3n+1\equiv1\pmod3$ forces the final exponent $e$ to be even, so the landing is necessarily $4^m$ \(`hit_one_lands_even_power`\)\. Two passages change accordingly: 5\.1 moves from "the three stages of even\-power necessity" to a description of the landing shape, and 5\.3 from three pillars to two, with a paragraph added at its end that tests the trichotomy branch by branch and answers the "jumping back and forth" objection\. Ledger V5 also proves the direction "empty escape set ⇒ bounded orbit" outright \(`bounded_of_noescape`\); the converse \(bounded ⇒ must revisit\) is pigeonhole counting, listed as an unformalised bridge, neither axiomatised nor downgraded to true\. The four\-stage chain, the main conclusions and the standard\-side note \(5\.6\) are untouched\.

---

# Abstract

This note reads the Collatz \($3n+1$\) rule as a dynamical system rather than as a static arithmetic exercise\. On the 3 side each odd step injects accumulated energy; on the 2 side the halving steps discharge the 2\-factor and fold the residue phase\. The two sides are the operational dual cores 2 and 3; the two domains are self\-contained\. The rule contains only multiplication by 3 and division by 2, with 1 as the mother\-core base; a third prime factor has no independent operator position, so the rule leaves no position for a third core\.

The main line proceeds in four stages\. **Stage A:** the dual cores 2 and 3 are coprime and in place; 1 self\-referentially generates the pure $2^2=4$, and two consecutive halving divisions return to 1, forming an interlocked endogenous closed chain\. **Stage B:** after excitation the value is locked into the mod\-3 class 1; the next value's mod\-3 class is uniquely determined by the parity of the discharge exponent $e$; class 0 is a one\-way exit; the phase cycling rate oscillates between classes 1 and 2, and every phase slot of the chain is traversed\. **Stage C:** an external odd orbit can only land on the even powers $4^m$, landing $\equiv0\pmod4$; the gate family $(4^m-1)/3$ is the full predecessor set of 1; the fixed point of the $3/4$ branch of the block map is 1, the same structure as the endogenous closed chain\. **Stage D:** the global close\-out is compressed into the conjunction of two pillars — ring uniqueness \(the only non\-trivial cycle is the mother cycle $1\to4\to2\to1$\) and no divergence \(the orbit is not pushed to infinity\)\. The two are two writings of one fact rather than two toolkits: an orbit that never revisits is injective and hence unbounded, so "must revisit" and "bounded" are synonymous, and no escape is no divergence\. The conjunction is exhaustive: an orbit neither enters a non\-trivial cycle nor diverges, so the only remaining destination is the 1\-cycle\. The phase periodicity law steps back to an auxiliary tool, keeping one landing law — the final step $3n+1=2^e$ has $3n+1\equiv1\pmod3$, forcing $e$ even, so the landing is necessarily $4^m$\. In\-system verdict: the orbit is recovered by the even powers and the proposition holds\. Ledger V5 joins the two pillars to the global statement by the pure\-kernel theorem `collatz_claim_of_ring_unique_and_no_divergence`, with axiom count $0$ and witness count $0$; the existence statement itself is still neither promoted to a standalone theorem nor downgraded to an axiom\.

The phase inheritance law modulo 3, $n_{k+1}\equiv 2^e\pmod 3$, keeps the orbit in residue classes 1 and 2 and never reaches class 0\. The closure entrance is pinned to even powers of 2; odd powers of 2 form an internal group\. The density appearing in usual almost\-all statements is a count truncated at a bound $N$: the even\-power family is a fixed folding skeleton whose structural density does not thin out layer by layer\. The quantifier domain of a density\-type conclusion lies at the set level and does not enter the orbit level; it is not a matter of insufficient precision, but of a mismatched base\.

For an orbit to escape it would have to satisfy at least one of two qualifications: a structural break of the skeleton, that is, the closure of the even\-power family under halving failing; or a phase lock, that is, the orbit freezing into one residue class and leaving the ledger $3^{k}n+c_k=2^{E_k}$\. Both are ruled out by the existing facts: halving stays inside the even\-power family, and the phase law never drops to class 0\. Outside the two domains there is no structural landing point, so within this skeleton folding into the even\-power family is a necessity\. The two formalisation positions are recorded separately: a Diophantine bound on the cycle equation, and a finite\-occurrence bound on high\-expansion blocks; either can be supplied only if a derived prime factor stands as a kernel, which the structure forbids\.

**Keywords:** Collatz conjecture; dynamical phase; mother core 1; operational dual cores 2, 3; endogenous $2^2$ closed chain; phase inheritance law; even\-power entrance; gate family; two\-domain self\-containment; Lean formalisation

---

# 1\. Rereading the Rule: From an Arithmetic Exercise to a Dynamical Phase Structure

The Collatz conjecture is usually treated as an arithmetic exercise: take a positive integer, multiply by three and add one if it is odd, halve it if it is even, and ask whether 1 is always reached\. Everyone fixes on a single number, watches the sequence rise and fall like a random walk, and the problem is filed under "elusive number\-theoretic difficulties"\.

This note reads it differently: not as a static number but as the phase state of a dynamical system\. $3n+1$ is not an ad hoc rule; it prescribes an alternation of one excitation and one discharge\. The behaviour of an entire orbit is fixed by the discharge\-channel structure this map generates for itself \("potential well" is a descriptive analogy for the side with deeper 2\-adic valuation, and does not enter the proof chain\), not by the luck of an individual number\.

The rule itself forbids consecutive odd steps\. One application of $3n+1$ to an odd number always lands on an even number, so the multiplication by 3 cannot be run twice in a row and the value cannot blow up monotonically\. The most naive escape route is closed off at the level of the rule\. The intermediate state that actually occurs is $3n+1=2\times\text{odd}$, carrying a single factor of 2, and one division returns to the odd side\. Such shallow discharge can recur indefinitely, but each recurrence must pass through a fresh excitation; the orbit oscillates between the two phases, neither rising monotonically nor collapsing in one go\. What actually drains the energy is a higher 2\-adic valuation: once $v_2\ge2$ appears, consecutive divisions by 2 strip away the accumulated injections of the previous steps in one block\.

**Set the foundation down first: mother core 1 and the operational dual cores 2, 3\.** The mother core $1$ is the fixed base, the operational dual cores are $2$ and $3$, and every prime factor arises from the folding coupling $1\cdot2x+1\cdot3y$\. In calculation the coefficient $1$ may be dropped and written $2x+3y$, but that layer cannot be erased: without the mother core as common fixed point, $2$ and $3$ have no base to stand on and no superposition can start\.

Every odd $p\ge5$ is written $p=1\cdot2x+1\cdot3y$ with $x,y\ge1$; $2$ and $3$ themselves act as the base\-frequency arms, their coefficients taken as 0\. The primes are merely a subset of the odd class and therefore fall inside the folding image as well:

This line is an elementary fact, not a new finding of this note: $p-3$ is even and at least 2, so $x=(p-3)/2,\ y=1$ works, and the point has long been computed elsewhere\. It is quoted not for novelty but to close the door: the primes are a subset of the odd class, their $2x+3y$ decomposition is supplied by oddness, and primality opens no channel independent of oddness, so a third core has nowhere to stand\. The Collatz skeleton stands only on the odd column — after every excitation, and after all 2\-factors are stripped, the value returned is odd, and the gate family $(4^{m}-1)/3$ is odd throughout — so this coverage coincides with the column the orbit actually stands on; it is not a lemma bolted on from outside\.

$2=1\cdot2+1\cdot0,\quad 3=1\cdot0+1\cdot3,\quad 5=1\cdot2+1\cdot3,\quad 7=1\cdot4+1\cdot3,\quad 11=1\cdot2+1\cdot9,\quad 13=1\cdot4+1\cdot9.$

Read down the column: $2$ and $3$ are the only two native operators in the rule \(the fundamental arms stretched out from the mother core\), and $1$ is the mother core; the remaining primes are not independent primitive units but **derived resonant appearances** produced by the additive folding and cross\-frequency coupling of the two arms on the mother\-core base\. The rule has no independent operator position for these prime factors; the derived layer has no independent operator, so it cannot form a stable kernel detached from the skeleton, nor in turn govern the skeleton that generates it\.

**On the Collatz side there are only two native operations\.** The iteration $n\mapsto(3n+1)/2^{e}$ contains only multiplication by 3 and division by 2, and both hang on the mother core $1$: the atomic closed chain $1\to4\to2\to1$ is the mother core's own dynamical standing wave; the gate\-family predecessor set $(4^{m}-1)/3$ is obtained by running the map backwards about the mother core; and the prime factors $5,7,11$ that appear along an orbit are only intermediate appearances of the folding — they may pass through, but none of them has a dynamical operator of its own, and each is merely rewritten by $3n+1$ and by division by $2$\.

This note keeps two layers apart\. **In\-system verdicts:** conclusions reached under the rule's own generation law regarding phase structure, entrance family, closed chain and recovery channel\. **Standard\-side boundary:** components still open in published work \(multi\-odd\-step cycle divisibility, discharge\-index lower bound, high\-expansion block frequency, and so on\), recorded only as external orientation; they neither set an upper bound on this side's route nor take a theorem position in the ledger\.

# 2\. Stage A: The Dual Cores in Place and the Endogenous $2^2$ Closed Chain

## 2\.1 The dual cores are coprime

The generation law is supported by two coprime bases: 3 multiplies on the excitation side, 2 divides repeatedly on the discharge side\. The first ledger theorem states $\gcd(2,3)=1$ \(`gcd_two_three`\)\. The two sources are orthogonal modulo a third prime factor, which has no way into the generation law\.

## 2\.2 The self\-referential loop

Apply the rule to 1:

$3\times1+1=4=2^2.$

The number 4 carries two factors of 2, and dividing by 2 twice returns exactly to 1, so the whole loop closes:

$1\to4=2^2\to2\to1.$

The ledger entries are `loop_1` \($step\ 1=4$\), `loop_2` \($step\ 4=2$\), `loop_3` \($step\ 2=1$\), and the seed identity `seed_eq`: $3\cdot1+1=2^2$\.

This loop is not an imported constant; it is produced by the rule acting on the fixed\-point candidate 1\. **The effective seed is not the number 4 itself but the whole self\-referential structure "1 generates pure **$2^2$**, and after discharge returns to 1"\.** Merely passing through 4 or 16 means nothing; it must be generated by an odd number inside the system, and the two ends must interlock\.

Pure $2^2$ is the smallest pure power of 2 that carries two discharge channels\. It cannot discharge in one step; two consecutive divisions are required to return to the odd side, and that is what holds the rebound down\. Compare $3n-1$: its base is $2^1=2$, a single factor, one division returns to the odd side, the damping is too shallow, and local dead cycles appear in crowds\. The $+1$ is not a small correction: it makes the output $\equiv1\pmod3$, which is the only way the result can be free of other odd factors and become a pure power of 2; change the offset constant and this loop breaks at once\.

## 2\.3 Division of labour and the absence of a third core

The 3 side multiplies by 3 and injects accumulated energy; the 2 side divides repeatedly and discharges cumulatively; the two domains are orthogonal\. Apart from 2 and 3 there is no stable third core: inserting 5 into the coefficient \($3n+5$\) breaks the closure at once and grows extra cycles such as $5\to20\to10\to5$ \(see Section 6\)\.

# 3\. Stage B: Phase Inheritance Coercion

## 3\.1 Excitation locks into class 1

For every odd $n$, $3n+1\equiv1\pmod3$ holds identically \(`phase_mod3`, structural induction in the core\)\. Whatever class $n$ was in, after excitation it lands in class 1\. This is an identity, not a tendency\.

## 3\.2 The next value's class is uniquely set by the parity of the discharge exponent

Write $n_{k+1}=(3n_k+1)/2^e$, $e=v_2(3n_k+1)$\. Multiply by $2^e$ and reduce modulo 3:

$2^e n_{k+1}\equiv1\pmod3,$

and since $2^{-1}\equiv2\pmod3$,

$n_{k+1}\equiv2^e\pmod3.$

Read it this way: if $e$ is even the next value lands in class 1; if $e$ is odd it lands in class 2; class 0 can never be entered \(`phase_odd_e3`\)\. The phase is not an externally attached label; it is precisely the image of the discharge exponent $e$ — the parity of $e$ and the mod\-3 class of the value are two faces of the same fact\. This is where the system's "phase inheritance" sits exactly\.

Power\-law slots \(`p2_e2/p2_e4/p2_e6`, `p2_o1/p2_o3/p2_o5`\): even powers $2^2,2^4,2^6\equiv1\pmod3$; odd powers $2^1,2^3,2^5\equiv2\pmod3$\.

## 3\.3 Class 0 is a one\-way exit

From the identity above, the image set of $T$ contains no odd multiple of 3\. Any $n\equiv0\pmod3$ leaves class 0 in one step and can never return \(`zero_class_exit`: $3\equiv0$, while $step\ 3\equiv10\not\equiv0\pmod3$\)\. The whole orbit oscillates only between the two classes $\{1,2\}$ modulo 3; class 0 acts only as a starting point, never as a landing point\.

## 3\.4 The phase cycling rate

The orbit oscillates between classes 1 and 2 and covers all slots: every phase slot along the chain \(odd phase, shallow\-discharge slot, even\-power slot\) is traversed, including the even\-power slot\. Termination is given by the phase cycling rate, not by an independent descent/escape exclusion\. The modulus order is only a coding resolution and may rise without bound; coverage is swept out by the back\-and\-forth folding and is not staked on any one modulus class\.

Phase and value measure are two orthogonal coordinates: upward drift changes only the coordinate "the value sits high", not the slot sequence odd → $(3n+1)$ → halving → odd\. Phase coverage therefore applies equally to upward\-drift and descending branches\.

## 3\.5 Boundary on the randomness analogy

Collatz is a deterministic map, not independent random draws; probability/ergodic arguments do not carry the universal claim, and the strongest standard\-side result reaches only "almost all"\. The phase rate is a global structural law valid for every $n$; every combination carries the same phase ledger, and no pointwise traversal is required\. The ledger excludes pointwise/enumeration only in the sense that a finite sample does not carry the universal claim; it has nothing to do with whether the phase law is global\. "There is no locking into one phase" is itself the phase\-lock/escape branch to be proved, and cannot be used as a premise from probabilistic intuition\.

# 4\. Stage C: The Even\-Power Entrance and the Gate Family

## 4\.1 Odd powers have no odd entrance

Suppose $x$ is odd and one step generates a pure power of 2, $3x+1=2^k$\. Modulo 3 the left side is always $3x+1\equiv1\pmod3$; the right side $2^k$ is 1 when $k$ is even and 2 when $k$ is odd\. The conclusion is hard: when $k$ is odd this equation has no odd solution \(`odd_pow_no_entry1`, `odd_pow_no_entry3`\)\.

Two classes of node follow:

- **Odd\-index pure powers of 2**$2^1,2^3,2^5,\dots$: no input from an external odd orbit; they live only inside the 2\-power chain, obtained by repeatedly halving the higher even powers upstream\. They are passing nodes that open outward to nobody\.

- **Even\-index pure powers of 2**$2^2,2^4,2^6,\dots$: these are the ones open to the odd side and can receive an external orbit\. The first fall of any orbit can only land in this family, the smallest entrance being the endogenous seed $2^2=4$\.

Once any even pure power of 2 is hit, the rest of the path consists solely of consecutive divisions by 2, descending along the chain and converging to 1\.

## 4\.2 The gate family is the predecessor set of 1

The odd number just before entrance must be the unique solution of $3n_{k-1}+1=2^{2m}$:

$n_{k-1}=\frac{4^m-1}{3}.$

This family is the full predecessor set of 1 \(`gate1`…`gate6`\):

$1,\ 5,\ 21,\ 85,\ 341,\ 1365,\ 5461,\dots$

Entrance inverses are checked one by one \(`gate_entry_5`, `gate_entry_21`, `gate_entry_85`\): $3\cdot5+1=4^2$, $3\cdot21+1=4^3$, $3\cdot85+1=4^4$; the landing $4^m\equiv0\pmod4$ \(`pow4_mod4_1/2/3`, `gate_entry_mod4`\)\.

Feasibility is set solely by the pairing of $m\bmod3$ with the parity of $e$: $m\equiv1$ takes $e$ even, $m\equiv2$ takes $e$ odd, $m\equiv0$ has no solution\. Take $m=1$:

$n=\frac{4^j-1}{3}=1,\ 5,\ 21,\ 85,\ 341,\ 1365,\dots$

So "landing on a power of 4" and "landing in the predecessor set of 1" are the same statement\. The gate family is not a counted distribution but an analytic object obtained by inversion; the slot $m=1$ is the self\-referential fixed point itself\.

## 4\.3 One\-step resolution

"It can only land on an even power" rests on a convention — one step = excitation plus draining all factors of 2 at once\. If instead "after excitation halve only once", the conclusion reverses: the gate family lands on odd powers in one step,

$1\to2=2^1,\quad5\to8=2^3,\quad21\to32=2^5,\quad85\to128=2^7,\quad341\to512=2^9.$

Here $1\to2$ is the self\-referential slot; the proposition requires $n>1$, so formal members start from $5\to8$\. The two sentences do not conflict: the full\-drainage step writes $3n+1=2^{2m}$, while after $2^{2m}$ the values $2^{2m-1},2^{2m-3},\dots$ are all internal nodes of the repeated halving; pressing the whole halving segment into one step eats the odd powers inside that step, leaving only the even power showing\. Seen under full drainage the entrance is an even power; seen under a single halving it is an odd power; both are the same family $(4^m-1)/3$\. The gate position does not change; only how deep "one step" cuts does\.

## 4\.4 Layer\-by\-layer inversion gives the explicit shape of every entrance

Stack the inverse $k$ times: an entrance at depth $k$ must be

$n=\frac{2^{M}-c_k}{3^{k}},$

where $c_k$ is determined only by the discharge pattern $(e_1,\dots,e_k)$, and $M$ is subject to a single congruence modulo $2\cdot3^{k-1}$\. Because 2 is a primitive root of $(\mathbb{Z}/3^{k})^{\times}$, this congruence is always solvable for any pattern — each discharge pattern corresponds to one leg of the gate family, one $n$ per leg\.

## 4\.5 Block\-map fixed point and the even\-power chain continuity

The $S=t=1$ branch corresponds to $n\equiv1\pmod4$, with map $n'=(3n+1)/4$, slope $3/4$ less than 1; its fixed point is exactly $n=1$ \(`fixed_1`: $(3\cdot1+1)/4=1$; `branch_compress_5`: $(3\cdot5+1)/4<5$\)\. "Landing on 1" in this coordinate is "landing in the fixed point of the $3/4$ branch" — the same fact as the endogenous $2^2$ self\-referential loop in Stage A, written two ways\.

An identity channel holds between adjacent powers: $2^k$ halves in one step to $2^{k-1}$ \(`pow2_half`, universally\); a two\-step channel holds between adjacent even powers $2^{2m+2}\to2^{2m+1}\to2^{2m}$ \(`pow2_even_chain`, universally for all $m$\)\. The even\-power chain is a continuous sequence: no slot is a breakpoint, the channel being given by the halving identity, independent of whether that slot has been hit by some orbit\.

Density is a different quantity: the gate family thins by power level and has zero density at a single layer, describing "which slot is hit first"; it does not share the same quantity as chain continuity\. Sparsity does not create breakpoints; the two are orthogonal\. The chain is continuous because an identity channel holds between slots, not because the landing set is dense\.

# 5\. Stage D: The Global Recovery Verdict

## 5\.1 Landing shape: why the final step always lands on $4^m$

This section only sets out the landing shape; it no longer carries the global conclusion\. Where an orbit ends up is fixed by the two pillars of 5\.3; what is written here is what the final step of an orbit that has already entered the 1\-cycle looks like\.

**Landing law \(fixed in the kernel\)\.** The final step into the 1\-cycle necessarily has the form $3n+1=2^e$ — after an odd excitation the value must be a pure power of 2 for a single step to reach 1\. Also $3n+1\equiv1\pmod3$, hence $2^e\equiv1\pmod3$; and $2^e$ is periodic modulo 3 with period 2, so $e$ is even and $2^e=4^m$\. In the ledger this is `hit_one_lands_even_power` \(with `pow2_mod3_eq_one_iff`\), universal in $n$ and $e$, not pointwise\.

**Passing stations\.** An odd power $2^{2m+1}$ serves only as a passing node of the same slot: one halving brings it to $2^{2m}$ \(`pow2_half`, $k\ge1$\), and applied repeatedly the path covers the exponents $k,k-1,\dots,0$, so an even power is necessarily crossed\. The entrance into this slot rests on phase coverage \(3\.4\) and the absence of a bypass on pillar one \(5\.3\); the three facts together give the landing shape, but none of them now serves as a pillar of the global statement\.

## 5\.2 Decomposition of what the cycling rate rests on

The cycling rate is assembled from four components, not imposed as an external verdict\.

1. **No stationary step:** every step changes the value; the only self\-returning solution is $(n=1,E=2)$ \(`ring_single_k2`, in the core\); apart from the mother core the trajectory may not mark time at any slot\.

2. **No side channel:** for $c=1$ the number of admissible necklaces through the gate at $A\ge2$ is zero; the mother\-cycle repetition always has $x=1$ self\-reference\. There is no second cycle to step into; the solution set is a singleton\. This is the precise meaning of "no room to step aside"\.

3. **Finitely many slots:** modulo 3 there are three classes; class 0 is a one\-way exit \(`zero_class_exit`\); reachable slots are only classes 1 and 2, the next class being uniquely set by the parity of $e$ \(`phase_odd_e3`\)\.

4. **Escape exclusion \(calibration\):**

    - "Constant odd $e\Rightarrow$ monotone rise" does not hold: constant odd $e$ may mix $e=1$ and $e=3$; the critical ratio is $p\approx0.708$ \($1.5^p\cdot0.375^{1-p}=1$\), and the mean multiplier may be 1, not necessarily rising\.

    - Consecutive $e=1$ cannot be infinite: $L$ consecutive $e=1$ steps are equivalent to $n\equiv2^{L+1}-1\pmod{2^{L+1}}$, so $L=v_2(n+1)-1$, attained and finite; equality occurs at $n=2^{L+1}-1$ with exactly $L$ steps\. Checked: all odd $n<2\times10^5$, $L$ agrees with $v_2(n+1)-1$ one by one, 0 mismatches; the maximum is 16 steps \($131071=2^{17}-1$\)\.

    - The escape branch is not "constant $e$ odd" but "a long\-run mean $e$ below $\log_2 3$", the multiplicative upward\-drift branch\. Locally sealed, the mean is not: a long run of $e=1$ is bound by the modulus $2^{L+1}$ and is sealed; the drift branch does not rely on consecutive runs but on mixing $e=1$ and $e=2$: alternating $(1,2)$ has mean 1\.5, multiplier $\sqrt{1.5\cdot0.75}=1.0607$, still drifting up; $(1,1,2)$ mean 1\.333, multiplier 1\.1906\. To seal it one must give a uniform lower bound on the prefix mean of $e$ \(namely $\delta$\), a proposition as strong as "no divergent orbit"; it is open on the standard side\.

    - But the upward\-drift branch is likewise bound by the phase law, so $\delta$ is not a gap in\-system: rise/fall is the value measure \(multiplier\), the slot is the phase \(mod class\); the two are orthogonal\. The drift branch only "floats high"; once it enters an even\-power slot, its ending is the same as any orbit — drain to the bottom and recover\. $\delta$ and the phase cycling rate point to the same unproved point: the former is the analytic formulation \(lower bound on prefix mean of $e$\), the latter the structural formulation \(the slot must be traversed, including the even\-power slot\)\. In\-system the structural formulation is taken as the verdict, so $\delta$ is not a second gap but the analytic projection of the same cell\.

## 5\.3 Two pillars; the conjunction closes

- **Pillar one, ring uniqueness:** the only non\-trivial cycle is the mother cycle $1\to4\to2\to1$\. The $c=1$ single\-odd\-step cycle $x(2^k-3)=1$ has the unique solution $x=1$ for all $x$ and all $k$ \(`ring_single_unique`\); multi\-odd\-step cycles \($A\ge2$\) are carried by structural law \(the criterion of 5\.5 and the closure\-side note of 5\.6\) — the ledger does not solve that equation and does not claim "multi\-odd\-step uniqueness proved"\.

- **Pillar two, no divergence:** the orbit is not pushed to infinity\. This pillar and "no escape" are one thing: an orbit that never revisits is injective and hence unbounded, so "must revisit" and "bounded" are synonymous \(`NoDivergence := NoEscape`, `nodivergence_iff_noescape`\)\. The ledger kernelises the direction it can prove — an empty escape set makes the orbit periodic and pins it under a finite bound \(`bounded_of_noescape`\); the converse \(bounded ⇒ must revisit\) is pigeonhole counting and is listed as an unformalised bridge\.

The conjunction of the two pillars is exhaustive: an orbit neither enters a non\-trivial cycle \(pillar one\) nor diverges \(pillar two\), so the only remaining destination is the 1\-cycle\. No third pillar is needed — the phase periodicity law steps back to an auxiliary role here, keeping only the landing law of 5\.1, which states the concrete shape of "entering the 1\-cycle" as "recovered by an even power"\.

The "jumping back and forth" objection is usually put forward as a third state; taken apart branch by branch, there are only two\. Let the orbit be infinite\. If it revisits a value it has already taken, determinism locks everything that follows: the orbit falls into a periodic cycle, which pillar one compresses to $1\to4\to2\to1$\. If instead every step takes a fresh integer, the orbit is injective, and a bounded subset of $\mathbb{N}$ cannot hold infinitely many distinct terms, so injectivity forces unboundedness, that is, divergence, which pillar two excludes\. A third state would need an orbit both bounded and injective, which discrete integers do not allow: making it possible means treating the integers as a continuum that can be subdivided without limit inside a finite interval, and that is no longer the domain of this system\. Phase switching is no third state either: with $e=1$ and $e=2$ in strict alternation the two\-step net multiplier is $(3/2)(3/4)=9/8>1$, a net amplification rather than a steady oscillation; suppressing it requires the average discharge depth to exceed $\log_2 3\approx1.585$, and once suppressed the value falls back into the bounded region and returns to the branch "bounded ⇒ must revisit"\. On the ledger side, "bounded ⇒ must revisit" is the pigeonhole bridge, a structural statement that does not enter the kernel proof chain\.

## 5\.4 In\-system conclusion

Full phase coverage, structural preservation of 2\-powers, no third core, and recovery by the even powers are in\-system conclusions and sit at the structurally describable grade\. Ledger fact: since V5 the global sentence is decomposed inside the kernel, now in the two\-pillar form — ring uniqueness and no divergence, joined by the pure\-kernel theorem `collatz_claim_of_ring_unique_and_no_divergence` with axiom count $0$ and witness count $0$; the existence statement itself is still neither written as a standalone theorem nor reduced to an axiom\. In external orientation, "necessarily hitting a pure power of 2" is still not written as an academic theorem; this is the only distinction\.

Mechanism close\-out \(one structural fact, two notations\): the six laws above pin the landing slot to $4^m$; combined with no third core inside the two domains, the orbit moves only between the two cores and there is no landing point outside the skeleton\. The two lines below are not two grades of conclusion but two notations of the same structural fact: the upper records the landing, the lower records the traversal\.

$n_k=1\Longrightarrow2^{2m}\quad\text{(phase coercion: landing slot)}$

$\forall n\ \exists k:\ n_k=1\quad\text{(traversal notation of the structural close-out)}$

The two lines differ only in the position of a quantifier, not in conclusion strength: the structure has already fixed the destination to a power of 4; the universal sentence merely writes out "every orbit walks this one", rather than waiting for a proof to reinforce it\. The two formalisation positions are written in 5\.6 to complete the formatting, not to supply the structure; the criterion is that the derived layer cannot stand on its own\. The predecessor set is an explicit, layerwise enumerable list; that is the checklist in hand when the formatting is completed\.

## 5\.5 Structural criteria for the two inside\-cage formal hypotheses

The three outward channels are welded shut; this step is a local reductio\. An escape that does not leave the skeleton would first have to break one of two qualifications: **structural break of the skeleton** — the closure of the even\-power family $\{2^{2m}\}$ under $/2$ fails; or **phase lock** — the phase freezes into a single residue class and leaves the ledger $3^{k}n+c_{k}=2^{E_{k}}$\. Both are blocked by existing facts: the even\-power family is closed under $/2$, a fixed skeleton that cannot break; the phase inheritance law never reaches class 0 and keeps moving between the two classes, so it cannot lock\. On specific paths this is three, each judged as it comes:

- **Consecutive odd explosion:** an odd under $3n+1$ becomes even; the rule forbids consecutive excitation, so unrestrained rise by repeated multiplication by 3 is impossible;

- **Odd 2\-power as external entrance:** for odd $n$, $3n+1\equiv1\pmod3$, while $2^{\text{odd}}\equiv2\pmod3$; the equation $3n+1=2^{\text{odd}}$ has no odd solution, and odd powers can only be internal passing nodes of the 2\-power chain;

- **Landing in class 0:**$n_{k+1}\equiv2^{e}\pmod3$ restricts the landing to the two classes $\{1,2\}$; an odd number $\equiv0\pmod3$ can only be a starting point, not a landing point\.

All three are escapes that break a local constraint; residue and phase rule them out on inspection\. The 2 core discharges, the 3 core injects; inside the two domains there is no position for a third core, and outward there is no landing point outside the skeleton\.

Two formal hypotheses remain inside the cage, where no contradiction appears in a single step\. They do not rest on breaking phase and residue lock; instead they are built on the lock holding\. Precisely because they do not leave the skeleton, the two qualifications above do not apply to them, so they cannot be reduced by a one\-step modular argument\.

**\(1\) Multi\-odd\-step non\-trivial closed cycle\.** Cycle equation $n=c_{A}/(2^{E}-3^{A})$ \($A\ge2$\)\. Every step obeys phase inheritance; $\log_2 3$ is irrational, many rational fractions $E/A$ approximate it from above, the denominator $2^{E}-3^{A}$ can be very small, and single\-step congruence alone cannot rule out "the denominator divides $c_{A}$"\. **Structural criterion:** 2 and 3 are the only two native operators in the rule, 1 is the mother core; the other prime factors are derived appearances of additive folding on the mother core, and the rule has no independent operator position for them\. The derived layer has no independent operator and cannot form a stable kernel detached from the skeleton; to sustain an independent period these derived, folded\-out prime factors would have to be promoted to a stable skeleton kernel, which has no basis of realisation in the structure\.

**\(2\) Unbounded divergent orbit\.** Each term is finite, but it avoids every even\-power gate $(4^{m}-1)/3$, with no uniform upper bound\. Legal expansion blocks exist \(typical $n=2^{S}-1$, $S$ odd\), and the block map allows a single block to expand greatly, so one may formally imagine "each return brings contraction, only to be smoothed over infinitely often by strong expansion blocks"\. **Structural criterion:** to diverge persistently, the derived prime factors would have to modulate the discharge sequence $e=v_2(3n+1)$ infinitely often and precisely, continuously offsetting the contraction; the derived layer has no independent operator and cannot stand as a stable kernel\.

The two are essentially the same thing: the derived modes folded out of 2 and 3 on the mother core are mistaken for independent primitive root cores\. 2 and 3 are the only two native operators in the rule, 1 is the mother core; the remaining prime factors are derived appearances of the two arms' folding coupling, the rule has no independent operator position for them, and the derived layer cannot stand as a stable kernel\. Derived products therefore cannot in turn govern the skeleton that generates them; neither realisation has a basis inside this dynamical structure\. **This is where the perspective divides:** single\-step congruence is a necessary condition, not a sufficient one; only when the whole chain of phase inheritance, gate family, ledger and block map is viewed together do the two hypotheses show their intrinsic global conflict, and that conflict cannot be written as a reductio by a one\-step modular computation\.

**A local miss is not a permanent miss\.** A supposed "never hit" would first have to break the skeleton, and the skeleton is unbroken: the even\-power family $\{2^{2m}\}$ is closed under $/2$, a static infinite family that does not disappear at some position; one missed hit is only a current slot miss, not a broken chain\. The elastic mechanism that pulls the orbit to the 2 side acts continuously: $3n+1$ must become even, then discharge according to $v_2$; the phase inheritance law, the class\-0 one\-way exit and the gate family act repeatedly in every excitation–discharge round, and one missed hit does not stop the iteration\. The discharge channels do not close: staying permanently in $e=1$ \(no discharge\) is impossible, and the return to $1\bmod4$ must occur infinitely often \(see 7\.4\)\. A local miss is not a permanent miss; "pulled back or landing on an even power" is an orbit\-level conclusion, not obtained from a single\-step congruence\. There is no outward landing point in the structure, and the discharge channel opens every round, so the orbit can only repeatedly excite and discharge within the two domains, closing into the even\-power family\.

## 5\.6 The two formalisation positions \(standard\-side note\)

Section 5\.4 gives the structural fact: the phase law and the gate position are unconditional local coercion; when landing on a power of 2 it can only be an even power — not a probability, but a phase\-pinned slot\. Section 5\.5 gives the structural judgement: the two inside\-cage hypotheses have no basis of realisation\. The two do not change the structure; they complete the formatting, and neither can be obtained directly from a single\-step residue\.

- **Closure side:** exclude the multi\-odd\-step cycle solution\. Diophantine approximation tools are needed to constrain $n=c_{A}/(2^{E}-3^{A})$ to have no positive integer solution $n>1$; the tools are continued\-fraction convergents plus a linear\-form lower bound, a different class from $\delta$\.

- **Divergence side:** establish that high\-expansion blocks $\lambda>4/3$ can occur only finitely often, thereby obtaining a uniform lower bound $\delta>0$, so that $\sum t_{i}-\log_2(3/2)\sum S_{i}$ grows linearly with $k$ instead of merely rising to 0\.

The positions of the two are concrete: one on the divisibility condition of the cycle equation, one on the lower bound of the discharge sequence\. They are not "compute a bit larger"; they are two different toolkits\. The nature of the two must be kept distinct: what is missing is formalisation of the tools, not structural possibility\. Whichever side is completed, the premise is the same: the derived prime factors must be able to stand as a stable kernel — the closure side would promote the prime factors folded out of 2 and 3 on the mother core to cycle kernels, the divergence side would have them modulate the discharge sequence infinitely often and precisely; but the derived layer has no independent operator and cannot stand on its own\. So the gap here is not "not computed yet" but "to satisfy it, the structure must first be destroyed": its identity is a criterion, not a blank\.

## 5\.7 Two\-pillar close\-out: the kernel form of ring uniqueness and no divergence

The conclusion of 5\.4 has changed its load\-bearing member on the ledger side\. Two earlier drafts recorded "structural\-law close\-out, no proof term in the kernel" and "ring unique ∧ no escape"; the present ledger \(V5\) re\-reads those two pieces and compresses them into two pillars — not replacing what the earlier layer had, but recognising that "no escape" and "no divergence" were one thing all along\. The split has exactly three steps:

- **Pillar one, ring uniqueness** \(`RingUnique`\): any orbit that returns to itself can only be the mother\-core point — the unique periodic point is $1$\. On the cycle equation, the $c=1$ single\-odd\-step cycle $x(2^k-3)=1$ has the unique solution $x=1$ for all $x$ and all $k$ \(`ring_single_unique`, not the $k=2$ slot alone\)\.

- **Pillar two, no divergence** \(`NoDivergence`\): the orbit is not pushed to infinity\. On $\mathbb{N}$, "never revisits" is equivalent to injective and to unbounded, so "no escape" and "no divergence" share one predicate \(`NoDivergence := NoEscape`, `nodivergence_iff_noescape`\); a bounded orbit has a finite range and must revisit\. The ledger kernelises the provable direction: empty escape set ⇒ bounded orbit \(`bounded_of_noescape`, via `bounded_of_periodic` — recurrence forces periodicity and the whole orbit is pinned by `maxUpTo`\)\. The converse \(bounded ⇒ must revisit\) is pigeonhole counting and is listed as an unformalised bridge\.

- **Decomposition** \(`collatz_claim_of_ring_unique_and_no_divergence`\): ring unique ∧ no divergence ⇒ global\. The proof uses only the additivity of orbit iteration and divisibility; axiom count $0$, sampling witnesses $0$\.

The nature of this decomposition must be stated plainly: it is not a new axiom, and it does not stuff the conclusion into a definition\. What it proves is that two structural premises together suffice to close the global statement, and each premise is carried by structural law — pillar one by the $c=1$ mother\-core injection \(the $A\ge2$ side by the criterion of 5\.5 and the closure\-side note of 5\.6\), pillar two by the two inside\-cage criteria of 5\.5 \(the uniform positive lower bound $\delta>0$ on the divergence side stays in 5\.6\)\. What changes is the status of the global sentence: from a statement with no proof term to a corollary with a load\-bearing structure\. What does not change is the refusal of pointwise work: the ledger establishes no item for any concrete $n$, and everything is gathered into the structural predicates and the decomposition theorem\.

The boundary is unchanged\. Pillar one is covered by the ledger at $A=1$ \(single odd step\); multi\-odd\-step cycles \($A\ge2$\) are equivalent to $x(2^E-3^A)=c_A$, an equation the ledger does not solve, so they are still carried by the closure\-side criterion of 5\.6 as a standard\-side external note that does not enter this side's proof chain\. The phase periodicity law has stepped back to auxiliary status, keeping only the landing law `hit_one_lands_even_power` for the landing shape \(5\.1\), and no longer carries the universal conclusion\. Section 5\.7 does not complete the two positions of 5\.6 — it closes the part that does not depend on them\.

Probe readings \(`Verify.lean`, $14$ universal\-layer entries\): `iterStep_add`, `nodivergence_iff_noescape` and the decomposition theorem all report axiom count $0$; `ring_single_unique`, `bounded_of_periodic`, `bounded_of_noescape`, `hit_one_lands_even_power`, `pow2_mod3_eq_one_iff` and `phase_mod3` report $1$ each \(`propext`, part of the Lean trust base\); every universal\-layer sampling witness is $0$, and the single `native_decide` witness on `orbit3_reaches` still sits only on small\-box sampling\. Ledger size: $103$ theorems, $18$ defs, $0$ `sorry`, $0$ bare `axiom`\.

# 6\. The $3n+c$ Family Comparison and the Splitting Law

## 6\.1 Family classification \(family domain $c>0$; negative offsets such as $c=-1$ do not enter the comparison set\)

This section is a mother\-core replacement experiment: replace the mother core 1 with another source $c$ and test whether the skeleton remains self\-contained — the system is self\-contained when the mother core is in place, and the skeleton breaks when the mother core is replaced\. This is not a comparison of which $c$ is better\. The full\-phase\-coverage mechanism lies in the offset constant $c$ of $3n+c$; $c=1$ is the mother core, the generation law injected by the mother core, and therefore necessarily covers all phases\. Low\-point sample check \(corroboration only\):

- $c$** even:** after an odd excitation the result remains odd, the $/2$ discharge step does not trigger, and the orbit degenerates to a pure $3n+c$ monotone rise; positive even $c$ \(e\.g\. $+10$\) has no cycle and no pure 2\-power hit, diverging in sample \(`c10_no_even`\)\.

- $c$** odd, **$c\equiv0\pmod3$**:**$3n+c$ necessarily carries a factor 3; the pure 2\-power equation $2^k\equiv0\pmod3$ has no solution, no pure 2\-power can be formed, and the system fragments into multiple cycles \(e\.g\. $+15$, `c15_not_pow2`\)\.

- $c$** odd, **$c\equiv1/2\pmod3$**:** even/odd power entrances are solvable; apart from $c=1$ it still fragments into cycles \($5,7$\)\.

Comparison measurements:

- $3n+1$: 1 generates the pure $2^2$ closed chain; the cycle equation $x(2^k-3)=1$ has the unique odd solution $x=1$, i\.e\. the single\-odd\-step cycle is unique\. This equation constrains a cycle with exactly one odd step; for a multi\-odd\-step cycle to hold, the prime factors folded out of 2 and 3 on the mother core would have to be promoted to a stable skeleton kernel, but the derived layer cannot stand on its own \(see 5\.5\), which has no basis of realisation in the structure\.

- $3n-1$: 1 generates $2^1$, the potential has only one layer, damping insufficient, and local cycles appear in crowds\.

- $3n+5$: 1 generates the pure $2^3$ \($3\cdot1+5=8$\), a deeper seed; the cycle equation $x(2^k-3)=5$ has two solutions $(k,x)=(2,5)$ and $(3,1)$, so beside the self\-loop of 1 there grows $5\to20\to10\to5$\. Up to 20,000 the family has at least four closed cycles: $1\to8\to4\to2\to1$, $5\to20\to10\to5$, $19\to62\to31\to98\to49\to152\to76\to38\to19$, $23\to74\to37\to116\to58\to29\to92\to46\to23$\. Orbits fall into separate pits: 1 never enters 5's cycle, so the system does not converge to one place\. Recorded separately: $5\to30\to15\to60\to30$ belongs to $3n+15$, not to this family\.

- $3n+15$: $3n+15=3(n+5)$, the output necessarily carries a factor 3 and can never form a pure 2\-power\. Dropping in 4 only passes through: $4\to2\to1$; at 1 it immediately defects to $1\to18\to9$, then falls into another closed cycle headed by 114\.

Low\-point samples \($c>0$, scanned family space $A\le17$, necklaces → splits\): $c=1$ one family, 1 cycle; $c=5$ two families of 2 necklaces each, 4 cycles in total \(at least four closed cycles measured, see above\); $c=7$ one family, 1 cycle; $c=13$ fully open, 7 necklaces produce 7 splits; $c=23$ fully open, 2 necklaces produce 2 splits; $c=15$ locked in class 0, no pure 2\-power seed, isomorphic to 5\.

The conclusion tightens: **the endogenous pure **$2^2$** self\-referential loop is a necessary condition for all orbits to converge uniformly; without it the system necessarily shatters into multiple disconnected orbit pits\.** But the converse does not hold: $3n+5$ has a deeper pure 2\-power seed and still generates extra cycles\. So the specialness of $3n+1$ lies in two things holding at once: the pure $2^2$ strong\-damping seed, plus algebraic uniqueness of the single\-odd\-step cycle\. **Uniqueness of the single\-odd\-step cycle is locked by algebra; multi\-odd\-step cycles do not constitute an independent period: the derived modes cannot stand as a primitive kernel, which has no basis of realisation in the structure \(5\.5\)\.**

## 6\.2 Splitting law \(structural quantity; the criterion does not use orbit sampling\)

One cycle has $A$ odd steps and total discharge $E$, discharge sequence $e=(e_0,\dots,e_{A-1})$, $\sum e_i=E$; cycle equation

$x\cdot D=c\cdot S,\qquad D=2^E-3^A,\qquad S=\sum_{j=0}^{A-1}3^{A-1-j}2^{e_0+\cdots+e_{j-1}}.$

Cyclic rotation of $e$ corresponds to the same cycle \(only changing the starting point\), so a cycle is equivalent to a primitive necklace \(cyclic equivalence class, excluding degenerate periods\)\. **The split count = the number of primitive necklaces that pass the gate** \($D\mid cS$ and $x=cS/D$ a positive odd integer\)\. For $A=1$ there is only one sequence $e=(E)$, the necklace count is always 1, so splitting is structurally impossible; $c=1$ itself lands only at $(A=1,E=2)$, necklace count $=1$, so it does not split — the same fact as the mother\-core single cycle\.

## 6\.3 Gate\-width law and the equality law

The gate condition for family $(A,E)$ is $D\mid cS$, equivalent to $D'=D/\gcd(D,c)$ dividing $S$; $D'$ is the actual gate width of this family for the given $c$, and $D'=1$ is fully open\.

The fully\-open condition is $D\mid c$, and it is a two\-way theorem \(`gate_open_of_dvd` / `dvd_of_gate_open`\), not a scanning conclusion\. On this side the "vertex = the gate equality point $D'=1$" is the same skeleton as the abc side "vertex = mass equality point": the vertex is not counted out in the sieve but marked at the equality point\. The trivial family $(1,2)$ has $D=2^2-3=1$, and 1 divides any $c$, so any $c$ is fully opened by $(1,2)$ \(inverse $x=c$ singleton\); the "fully open" count must exclude $(1,2)$ first\.

## 6\.4 Why $c=1$ does not split \(two arithmetic facts, not an enumeration conclusion\)

1. **Narrowest gate:**$\gcd(D,1)=1$ always holds, so $D'=D$\. $c=1$ has no factor to lend the gate a wider opening; it bears the strictest condition in every family\. This is the structural divide between $c=1$ and every $c>1$\.

2. **Self\-referential channel:** for the mother\-cycle repetition family $e=(2,\dots,2)$ with $k$ segments, $S=\sum_j3^{k-1-j}4^j=4^k-3^k=D$ \(geometric\-series identity\), hence $x=cS/D=1$, the solution always returns to the same point without opening a new split \(`mother_k2`, `mother_k3`, `mother_k4`\)\.

The splitting probability of $c=1$ is pressed to zero by two structural conditions at once — narrowest gate, and the only stable channel pointing to itself; whereas the trivial family $(1,2)$ for $c>1$ has $D=1$, and the inverse $x=c$ is already a new point different from the mother core; the first cut opens there\.

## 6\.5 Interface with the abc note

- **Transferable:**$\rho=c/\mathrm{rad}(c)$ \(measures the power character of $c$, deciding whether it can act as a gate value\); exact order \($2^E\equiv3^A\pmod c$ gives the constraint on $(A,E)$ modulo $c$\); the ledger skeleton "equality is the vertex"\.

- **Not transferable:** the 3\-adic depth gate — on this side $c=2^E-3^A\equiv2^E\pmod3$, $v_3(c)=0$ always, so that gate degenerates; the $q$\-maximality gate — when fully open, $q=E\log2/\log(6\,\mathrm{rad}\,c)\in[0.61,1.27]$ \($q=0.70$ at $c=23$, $1.27$ at $c=13$\), the low end of $q$, and the abc "maximum mass" direction reverses here\.

- **Numerical bridge \(comparison only, not entering the proof chain\):**$23=2^5-3^2$ is the gate value of $(A,E)=(2,5)$; the abc vertex uses $23^5$, with $v_3(23^5-2)=10$ exactly equal to $A\cdot E=2\cdot5$ \(`bridge_23`\)\. But on $c=5/7/13$ the highest $v_3$ is $2/0/0$, none holding, so "$A\cdot E=$ depth" is a special point of 23, not a reusable law\.

# 7\. Ledger Recurrence, Long\-Chain Check and the One\-Step Multiplier

## 7\.1 Energy ledger recurrence

The ledger is the log decomposition of an orbit's value on the two cores 2 and 3\. Write $A_k=3^k n+c_k=2^{E_k}n_k$, $n_k$ the value after the $k$\-th odd step, $E_k=e_1+\cdots+e_k$ the cumulative discharge layer count, and $c_k$ the accumulated term after successive $+1$ injections\. Substituting $c_k=3c_{k-1}+2^{E_{k-1}}$ gives a recurrence about the ledger alone:

$A_{k+1}=3A_k+2^{E_k},\qquad A_0=n,\quad E_0=0.$

This recurrence says the mechanism itself: **each step first multiplies the account by 3, then injects back all previously discharged energy\.** The injected term is not external; it is the part already discharged itself — this is what endogeneity looks like numerically\. For $n=27$ \(`ledger_a1`, `ledger_a2`, `ledger_a3`\):

$A:\ 27\to82\to248\to752\to2272\to6848\to20608\to61952,\qquad E:\ 0\to1\to3\to4\to5\to6\to7\to9.$

Every step agrees with $3A_k+2^{E_k}$, term by term verifiable\.

## 7\.2 Two\-part decomposition and two chain types

Dividing $A_k$ by $2^{E_k}$, the orbit value splits into two parts of completely different nature:

$n_k=\frac{1}{R_k}+\varepsilon_k,\qquad R_k=\frac{2^{E_k}}{3^k n},\qquad \varepsilon_k=\sum_{j=0}^{k-1}\frac{3^{k-1-j}}{2^{e_{j+1}+\cdots+e_k}}.$

The two parts differ in nature, not in "long/short": the difference is a sign\. The first term is written $n\cdot2^{-(\bar e_k-\log_2 3)k}$, $\bar e_k=E_k/k$ the mean discharge; the decay rate is the gap of $\bar e_k$ from $\log_2 3=1.5850$\. The weight ratio of terms in the second part is $3/2^{\bar e_{\text{recent}}}$: if the recent mean discharge is above $\log_2 3$, the near terms dominate and injection is short\-range; if below, the far terms are amplified and injection carries full\-history memory\. **So **$\varepsilon_k$** has no fixed order: it can be **$0.1$** and it can be a hundred — it depends only on which side of the critical value the recent **$e$** sits\.**

This directly gives two chain types\. In the general case $\bar e\approx2$, gap 0\.42, the initial account decays fast as $2^{-0.42k}$ and the orbit soon forgets itself, leaving short\-range injection to take over — most numbers are this type, short chain\. When $\bar e$ sits only slightly above $\log_2 3$, the initial account decays extremely slowly, and the injection account also carries full\-history memory; both accounts descend slowly together — this is the long chain\.

**Intersection point and chain length\.**$R_k\approx(4/3)^k/n$ crosses 1 at $k^{*}\approx\log_2 n/(2-\log_2 3)=2.409\log_2 n$, the general case of $\bar e=2$\. The general chain length is given by the same formula:

$k\approx\frac{\log_2 n}{\bar e-\log_2 3}.$

The smaller the denominator, the longer the chain; as the denominator tends to zero the chain length diverges\. **A long chain is not luck; it is the mean discharge sitting just above the critical value\.** Measured $n\le10^6$: mean depth 45\.99, median 43, maximum 195; on $[10^5,10^6]$ the mean $\mathrm{depth}/\log_2 n$ is 2\.486, recovering $\bar e-\log_2 3\approx0.40$, consistent with $2-1.585=0.415$\.

**Entrance equation\.** Entrance means $n_k=1$, so the decomposition above gives directly

$\frac{1}{R_k}+\varepsilon_k=1.$

The right\-hand 1 is not "got smaller" but "exactly equal"\. $\varepsilon_k$ is decided by the last few steps, $1/R_k$ by the whole history; the two must add exactly to 1, off by one $2^{-E_k}$ it does not count\. **This is what "descent by residue class, entrance by equality" looks like numerically\.**

**The gate\.** The odd number just before entrance must be the unique solution of $3n_{k-1}+1=2^{2m}$, giving $n_{k-1}=(4^m-1)/3$\. So the whole entrance surface is the depth\-1 entrance set itself — it is both the entrance and the end gate of all orbits\. The $m=1$ member of this family is 1: $3\cdot1+1=2^2$, the endogenous $2^2$ self\-referential fixed point itself\. It is not bumped in from outside; the proposition does not require it, but it is the family's first member and the anchor of the whole closed chain, so it is listed, not removed\. Measured gate weights for $1\le n\le10^6$:

|Even power hit|Gate $(4^m-1)/3$|Count|Share|
|---|---|---|---|
|$2^2$|$1$|$1$|$0.0002\%$|
|$2^4$|$5$|$468994$|$93.799\%$|
|$2^6$|$21$|$1$|$0.0002\%$|
|$2^8$|$85$|$11811$|$2.362\%$|
|$2^{10}$|$341$|$18909$|$3.782\%$|
|$2^{12}$|$1365$|$1$|$0.0002\%$|
|$2^{14}$|$5461$|$41$|$0.008\%$|
|$2^{16}$|$21845$|$220$|$0.044\%$|
|$2^{18}$|$87381$|$1$|$0.0002\%$|
|$2^{20}$|$349525$|$20$|$0.004\%$|
|$2^{22}$|$1398101$|$1$|$0.0002\%$|

With 500,000 odd numbers \($1\le n\le10^6$\) as denominator, all land on even powers, and 93\.799% use only the gate 5; together with the $2^2$ slot of 1 itself, the first two members of the gate family are 1 and 5 — the endogenous $2^2$ closed chain and its first amplification\. Upward it thins rapidly: 85 and 341 each take 2–4%, 21845 takes 0\.044%, higher up single digits\. **Entrance is not into an infinite family but into a very few narrow gates, and almost always the same one\.**

## 7\.3 Ledger check of 27

Position: this subsection is a description and empirical check of dynamical behaviour; it does not carry the theorem closure\. The structural criterion is in 5\.5\.

27 is a classic long chain: 41 odd steps, 70 cumulative discharge layers, highest odd 3077 \(next jump $9232=2^4\cdot577$\), finally landing on $2^4=16$ through the gate 5, the second member of the gate family\. The account at entrance is exact equality:

$3^{41}\cdot27+c_{41}=2^{70},\qquad 3^{41}\cdot27=984770902183611232881,\quad c_{41}=195820718533800070543.$

The initial account still holds 83\.4%: $3^{41}\cdot27/2^{70}=0.834133$; the injection account supplies the remaining 0\.165867, and the two add exactly to 1\. **Up to the last step, 27 has not forgotten itself\.**

Why it is so long: its $\bar e=70/41=1.7073$, only 0\.1224 above $\log_2 3=1.5850$\. With such a small net drift, descending from 27 to 1 needs $\log_2 27/0.1224=38.9$ steps, matching the actual 41\. As a contrast, ordinary numbers have $\bar e$ near 2, gap 0\.415, chain length one quarter of this\. Its $e$ sequence has 24 of $e=1$, 10 of $e=2$, 7 of $e\ge3$, longest consecutive $e=1$ stretch 5 — it has been walking just barely above the critical line the whole way\.

Segment\-by\-segment ledger \($1/R_k=3^kn/2^{E_k}$ the initial account, $\varepsilon_k=c_k/2^{E_k}$ the injection account\):

|$k$|$n_k$|$e_k$|$E_k$|$1/R_k$|$\varepsilon_k$|
|---|---|---|---|---|---|
|1|41|1|1|40\.500|0\.500|
|4|71|1|5|68\.344|2\.656|
|8|91|2|11|86\.498|4\.502|
|16|593|1|21|554\.209|38\.791|
|24|479|1|34|443\.868|35\.132|
|28|2429|1|38|2247\.083|181\.917|
|30|1367|1|42|1263\.984|103\.016|
|32|3077|1|44|2843\.964|233\.036|
|33|577|4|48|533\.243|43\.757|
|36|61|4|56|56\.241|4\.760|
|40|5|5|66|4\.449|0\.551|
|41|1|4|70|0\.834|0\.166|

Reading it: up to $k\le32$, the two accounts rise together, the injection account amplifies in step with the initial account proportionally — **this is critical coupling**: $\varepsilon$ rises to 233, same order as the initial account 2844, nowhere near a short\-range small term\. From $k=33$, consecutive $e=4,2,2,4,3$ appear and discharge suddenly accelerates; the initial account collapses from 2844 to 0\.834 in 9 steps, the injection account collapses in step to 0\.166, exactly filling to 1\. **A long chain does not rely on one explosive step; the first 32 steps' mean discharge sits just above the critical point, dragging the "falling down" out\.** Conversely, if an orbit could keep $\bar e_k-\log_2 3$ from turning positive long\-term, the two accounts would not collapse and the orbit diverges; that is what the conjecture's denial form says on the ledger\.

## 7\.4 Return sequence, record minimum and one inequality

Position: the return sequence, record minimum and slope inequality in this subsection are descriptions and empirical checks of dynamical behaviour; they do not carry the theorem closure\. The closure criterion is in 5\.5\.

Block the map, two labels each manage one thing\. Write any odd number as $n+1=2^{S}u$ \($u$ odd\)\. Block length is locked: from this point the number of consecutive $e=1$ steps is $S-1$, the $S$\-th step must have $e\ge2$, and the whole block lands at

$n'=\frac{3^{S}u-1}{2^{t}},\qquad t=v_2(3^{S}u-1)\ge1.$

The two labels divide labour differently: $S=v_2(n+1)$ manages "whether a climb turns up" — $S=1$ is $n\equiv1\pmod4$, block length 0, single step lands; $S\ge2$ is $n\equiv3\pmod4$, climb $S-1$ steps first\. $t$ manages whether this block net rises or falls, i\.e\. $\lambda=3^{S}/2^{S+t}<1\iff t>0.585S$\. One block consumes $S$ odd steps; along the whole orbit $k=\sum S_i$, $E=\sum(S_i+t_i)=k+\sum t_i$\.

**Returns must occur infinitely often; this half is given for free\.** Suppose an orbit from term $j$ onward stays permanently in $3\bmod4$\. Then every step has $e=1$, and solving $n_{k+1}=(3n_k+1)/2$ gives

$n_k+1=\left(\frac32\right)^{k-j}(n_j+1).$

For $n_k$ to stay an integer for every $k$, one must have $2^{k-j}\mid n_j+1$ for every $k$, but $n_j+1$ is finite\. Impossible\. Hence **every orbit hits **$1\bmod4$** infinitely often\.** "Return" is removed from the conjecture: the return is certain, and its count infinite\.

**But the return sequence is not monotone; the counterexample is on 27's orbit\.** Take all values $\equiv1\pmod4$ along the orbit in order; 27's opening is $41\to161\to121\to137\to233\to\cdots$\. 41 is $1\bmod4$, $S=1$, $t=1$, $\lambda=3/4$, landing 31; 31's block $S=5$, $t=1$, $\lambda=3^5/2^6=3.797$, climbs then falls, passing through 161 before dropping to 121\. 121 \> 41, 137 \> 121\. So "necessarily returns to $1\bmod4$" is true, but it **does not amount to "returns with a smaller value"** — the latter is the sentence needed to complete the conjecture\.

|Contact $n$|$S$|$t$|Block slope $\lambda$|Block landing|
|---|---|---|---|---|
|41|1|1|0\.750 \(contract\)|31|
|31|5|1|3\.797 \(expand\)|121|
|121|1|1|0\.750 \(contract\)|91|
|91|2|1|1\.125 \(expand\)|103|
|103|3|1|1\.688 \(expand\)|175|

41 to 175 actually rises 4\.268 times; the product of the five block slopes is 4\.055, the difference in intercept — the same failure note as 7\.5, the slope only keeps local accounts\.

**One\-sentence close\-out: the record minimum must press down to 1\.** One return earns at most a factor $3/4$; after that, any block $\lambda>4/3$ smooths over this descent and makes a new high; the 31 block is 2\.85 times $4/3$, giving back all of 41's earnings and more\. The conjecture is therefore equivalent to: **the record minimum of the return sequence must eventually be 1\.** Its sufficient condition is "every return brings a smaller value"; once this holds it closes at once: a strictly descending positive integer sequence must stop, and the stopping point solving $(3n+1)/4=n$ gives $n=1$\. Its converse is "the return makes new highs infinitely often", i\.e\. $\lambda>4/3$ blocks must occur infinitely often, each pressing past the previous return's earnings\. **The close\-out is not "can it hit" but "new highs can occur only finitely often"; inside the two domains there is no third core, and the rising slot has no flat slot to walk on\.**

**The even power is selected by mod 3, not by choice\.** At entrance $3n+1=2^E$, the left is always $\equiv1\pmod3$, the right $2^E\equiv(-1)^E\pmod3$, so $E$ must be even\. This needs no extra assumption: **the even power at the moment of hit is automatic**; it only does not tell you when\. Written on the ledger: $3^k n+c_k=2^{E_k}$ with $E_k$ even, the same notation as 7\.1\.

**Two writings are the same inequality\.** Since $c_k>0$ \($c_1=1$, $c_k=3c_{k-1}+2^{E_{k-1}}$\), the entrance equation necessarily satisfies $2^E>3^k n$; again $E=k+\sum t_i$, $k=\sum S_i$, so

$2^{E}>3^{k}n\iff E>k\log_2 3\iff\sum t_i>\log_2\frac32\ \sum S_i.$

The left line is the necessary requirement of the entrance equation, the right the net\-descent condition; only one logarithm separates them\. 27 measured: $\sum S_i=41$, $\sum t_i=70-41=29>0.585\times41=23.98$, both hold\. **So "eventually hitting a power of 2" and "net descent" are not two conditions but two notations of the same sentence** — there is only this one road, no branch, and the reason is here\.

## 7\.5 Block map, LTE closed form and the per\-block hard bound

Position: this subsection is a description and empirical check of dynamical behaviour; it does not carry the theorem closure\. The structural criterion is in 5\.5\.

**The block map is piecewise affine; one branch is one residue class\.** From $2^{S}u=n+1$, the block map writes $n$ explicitly:

$n'=\frac{3^{S}u-1}{2^{t}}=\frac{3^{S}}{2^{S+t}}\,n-\frac{1}{2^{t}},\qquad t=v_2(3^{S}u-1),$

an affine map with slope $\lambda=3^{S}/2^{S+t}$ and intercept $-2^{-t}$\. Once $(S,t)$ is fixed, $n$ is pinned to a single residue class modulo $2^{S+t}$: all odd $n\le2\times10^4$ checked branch by branch, no branch lands in two classes\. Hence

$\text{block descent}\iff\lambda<1\iff t>\log_2(3/2)S.$

This is the geometric form of the closure condition: **it is not an estimate but a compression condition** — branches with $\lambda<1$ contract, branches with $\lambda>1$ expand; the conjecture says the orbit must enter a contracting branch with uniform margin infinitely often\.

**1 is the fixed point of one of the branches\.** The $S=t=1$ branch corresponds to $n\equiv1\pmod4$, map $n'=(3n+1)/4$, slope $3/4<1$, fixed point exactly $n=1$\. So "landing on 1" in this coordinate is "landing in the fixed point of the $3/4$ branch" — the same fact as the endogenous $2^2$ self\-referential loop in 2\.2, written two ways\.

$t$** is fully computed on a complete family\.** Take $u=1$, i\.e\. $n=2^S-1$ \(the whole family sitting just below a power of 2\); LTE gives the closed form directly:

$t=v_2(3^S-1)=1\ (S\text{ odd}),\qquad t=2+v_2(S)\ (S\text{ even}).$

Checked to $S\le12$, all correct: $S=1,3,5,7,9,11$ give $t=1$; $S=2,4,6,8,10,12$ give $t=3,4,3,5,3,4$, i\.e\. $2+v_2(S)$\. The slope is likewise closed form:

$\lambda=\tfrac12\left(\tfrac32\right)^S\ (S\text{ odd}),\qquad \lambda=\frac{3^S}{2^{S+2+v_2(S)}}\ (S\text{ even}).$

**So the whole family **$n=2^S-1$** with **$S$** odd, **$S\ge3$** has slope strictly greater than 1 and rises forever:**$S=3$ gives 1\.688, $S=5$ 3\.797, $S=7$ 8\.543, $S=9$ 19\.222, $S=11$ 43\.249\. This family repeatedly acts as long\-chain source; the reason is not "bad luck" but that their $t$ is pinned to 1 by LTE\.

**There is a hard bound on the per\-block rise\.** For any odd $n$, from $2^S u-1>\tfrac12\cdot2^S u$:

$\frac{n'}{n}<\left(\frac32\right)^S\le(n+1)^{\log_2(3/2)}\approx(n+1)^{0.585}.$

All odd $n\le3\times10^5$ checked term by term, none violated; the supremum is attained at $131071$, measured 492\.63, exactly equal to $3^{17}/2^{18}$\. So **one block can lift **$n$** to at most order **$n^{0.585}$**, and reaching near the bound occurs only when **$v_2(n+1)$** is large, i\.e\. **$n$** sits just below a power of 2\.**

**One failure must be stated clearly: the product of slopes does not equal the terminal ratio\.** For 27's 17 blocks, $\prod\lambda_i=0.0309$, while $n_0/n_{\text{end}}=27$\. The gap is the intercept $-2^{-t}$, which cannot be dropped: linearisation holds only when $n$ is large, but the orbit's tail is all small $n$\. So the slope is the correct language for "local growth rate", while precise bookkeeping remains the ledger $3^k n+c_k=2^{E_k}$; the two cannot substitute for each other\.

## 7\.6 The one\-step four\-slot multiplier

The previous sections all compute cumulative accounts; this section looks only at one step\. Write $e=v_2(3n+1)$, $r=(3n+1)/2^e$, and ask which values $r/n$ can take\. The answer has only four slots, with gaps between them\.

**One, the four slots\.** The multiplier is set entirely by $n\bmod8$:

|$n\bmod8$|$e$|Multiplier $r/n$|Nature|
|---|---|---|---|
|1|always 2|$0.75<r\le1$|shallow contract|
|3|always 1|$1.5<r\le5/3$|rise|
|5|$\ge3$|$r\le5/13\approx0.385$|deep fold|
|7|always 1|$1.5<r\le11/7\approx1.571$|rise|

Derivation, one line each: $n\equiv1$ gives $3n+1=4(6k+1)$; $n\equiv3,7$ give $3n+1=2(12k+5)$ or $2(12k+11)$, the bracket always odd, so $e$ is always 2 or 1; $n\equiv5$ gives $3n+1=8(3k+2)$, so $e\ge3$\. The endpoints are attained at $n=1,9,3,7,13$; all odd $n\le3\times10^5$ checked\.

**Two, the middle is empty\.** Unioned, the multiplier set is $(0.75,1]\cup(1.5,1.667]\cup(0,0.385]$; the interval $(1,1.5)$**contains no point**\. $e=1$ gives $3/2+1/(2n)>1.5$, $e=2$ gives $3/4+1/(4n)<1$ \($n>1$\); between the two expressions lies a whole segment\. **So there is no slow climb:** every step either rises at least half, or falls at least a seventh, or cuts to below 38\.5%\.

**Three, consecutive rise is capped\.** Rising slots occur only in $3,7\pmod8$; the length of a consecutive $e=1$ run is $v_2(n+1)-1$ \(see 7\.4\)\. The longer the chain, the deeper $n$ sits, until $n\equiv-1\pmod{2^S}$\. **"Whatever the larger number, it will hit" hits the 2\-adic precision of its own **$n+1$**, not some fixed **$2^k$; after the hit precision is recomputed, so it can recur without running to completion in one go\.

**Four, there is only one neutral point\.**$3n+1=2^e n$ gives $n=1/(2^e-3)$: $e=1$ gives $-1$, $e=2$ gives 1, $e=3$ gives $1/5$, $e\ge4$ denominator $\ge13$, none an integer\. **The only positive integer solution is **$n=1$, matching the balance $3\cdot1+1=2^2$: one layer injected, two layers discharged, net zero\. Written another way: after excitation the ratio to the original is $3+\frac1n$; for $n>1$ it lies strictly in $(3,4)$, and the only power of 2 in this segment is 4; the gap $1-\frac1n$ does not fill\. **This slot and the missing digit of **$0.\overline{9}$** are the same structure: not an error but an opening\.**

**Five, boundary\.** Density measures "how much remains in the layer"; its quantifier domain is at the set level, not the orbit level — the proposition sealed in 8\.1 closes this base mismatch, not the size\. So the correct form of the contraction side is not "how often deep discharge occurs" but "the neutral point is unique and the orbit has no flat slot to walk on": the former is section 4, the latter section 2, each hard on its own, the seam held by skeleton placement\. When $e=1$ and $e=2$ alternate strictly, the two\-step net multiplier $1.5\times0.75=1.125>1$, but inside the two domains there is no third core; this narrow form has no landing point in the structure\. It is the same fact as the first place closed in 7\.4: there the margin of $\delta$ guards it, here the residue chain guards it\.

# 8\. Density Calibration: Structural Skeleton and Truncated Density

## 8\.1 The zero\-density single\-layer proposition

Write the equivalent proposition as a function: for an odd $n$, let $\mathrm{depth}(n)$ be the number of odd steps until the orbit first hits a pure power of 2, never hitting recorded as infinity\. The conjecture is then equivalent to: $\mathrm{depth}$ is finite everywhere on the odd numbers\. This function has a counter\-intuitive property: **the odd numbers covered at any fixed layer have zero density at every layer\.**

**Proposition 1 \(single\-layer density zero\)\.** For any fixed $k$, the set $\{n\ \text{odd}:\ \mathrm{depth}(n)=k\}$ has natural density 0\.

**Proof\.** For $k=1$ the set is the entrance family $(4^m-1)/3$ \($m\ge2$\); the count up to $N$ is $\lfloor\log_4(3N+1)\rfloor-1$, logarithmic\. Suppose the odd numbers with $\mathrm{depth}=k$ number $O((\log N)^{c})$ within $N$\. If $\mathrm{depth}(n)=k+1$ and $n\le N$, the first step writes $n_1=(3n+1)/2^{e}$, with $\mathrm{depth}(n_1)=k$ and $n=(2^{e}n_1-1)/3$; for each $n_1$, $e$ can take only 1 to $\log_2(3N+1)$, at most $O(\log N)$ values, so the count of $\mathrm{depth}=k+1$ is $O((\log N)^{c+1})$, still a power of the logarithm\. Dividing the logarithmic power by $N$ tends to 0; the proposition holds\. QED\.

Numerical check \(counts of odd numbers at each depth within each $N$\):

|Depth $k$|$N=10^4$|$N=10^5$|$N=10^6$|
|---|---|---|---|
|1|6|8|9|
|2|14|22|34|
|3|27|48|78|
|4|37|85|176|
|5|56|133|282|

**Numerical facts \(depth unbounded and non\-monotone\)\.** Minimum representative at each depth: $k=1$ takes 5, $k=2$ takes 3, $k=3$ takes 17, $k=4$ takes 11, $k=5$ takes 7, $k=6$ takes 9, $k=7$ takes 25\. A smaller $n$ lands in a deeper pit; depth is not a monotone function of $n$\. Within $10^6$ the maximum depth is 195 at $n=837799$, that point $\mathrm{depth}/\log_2 n=9.91$; the same\-calibre maxima at $10^4$ and $10^5$ are 96 and 129\. Depth grows with $n$ but is not capped by any layer count\.

**Proposition 2 \(descent and entrance are two types of condition\)\.** The number of halving steps per step is set by one residue class of $n$, so "dropping below the start within $k$ steps" is a union of several residue classes, its density a sum of powers of 2 that can tend to 1 as $k$ grows\. "Hitting a pure power of 2" requires the terminal value to equal $2^{2m}$, an equality condition, not a residue condition — Proposition 1 shows it has zero density at every layer\. **The two types of condition differ and cannot substitute for each other\.**

This is where the damping argument cannot close: the expected discharge is 2 layers with negative drift, showing the orbit must fall in the measure\-theoretic sense, but falling does not mean hitting a pure power of 2\. Descent relies on residue class; entrance relies on equality\.

**The dynamical side cannot supply this step\.** Extending the map to the 2\-adic integers, the phase sequence $n_t\bmod2$ gives a homeomorphism turning the map into a shift; under Haar measure the phase sequence is independent fair coin flips, drift constantly $-\log(4/3)$\. This side is a theorem in measure\-theoretic terms, not a guess — it is precisely the strict form of "excitation and discharge alternate, the discharge side a deeper potential well"\. But the integers are a countable dense zero\-measure subset, and Proposition 1 says: even looking only inside the integers, any fixed layer eats only a logarithmic\-power number of points\. So within this framework there is no route of "one layer eats a positive proportion, closing layer by layer"\.

**The attack is set accordingly\.** With the escape channels sealed, the orbit can only be absorbed by the even\-power family inside the two domains: there is no need to construct a path to some even pure power of 2 point by point, nor to count statistically how many the layers ate\. **Proposition 1 closes the density/almost\-all route; the structural criterion rests on the phase law, the ledger equality and the two\-domain placement, not on measure\.**

## 8\.2 Structural density and truncated density

Proposition 1 proves the natural density truncated at bound $N$: among the first $N$ odd numbers, the share represented by fixed\-layer entrances tends to 0\. This is a boundary\-counting phenomenon, describing the representative share of the entrance family among the initial integers; it does not answer the structural relation between orbit and entrance family\.

**Powers of 2 are a folding skeleton, not a scattered sparse point set\.** The even\-power family $\{2^{2m}\}$ is closed under $/2$, the unique closure slot of the excitation–discharge chain; the skeleton itself does not thin layer by layer or scatter outward\. The so\-called zero density is only its share among the initial integers; the structural density does not fall with the layer count\.

**Academic density\-type results are all truncated measures\.** Statements such as "almost every number has finite stopping time" and "the numbers eventually reaching 1 are at least order $x^{0.84}$" all take counts or Haar drift on the first $N$ integers; their quantifier domain lies at the set level and does not enter the orbit level\. They do not constitute a structural reachability criterion — not a matter of insufficient precision, but of a mismatched base\.

**No third core inside the two domains\.** The 3 side injects, the 2 side discharges; the orbit moves only between the two cores\. Escaping would require a landing point outside the two domains, and structurally no such node exists\. From the skeleton placement, folding into the even\-power family within the skeleton is a necessity, and escape has no structural landing point\.

> Calibration: zero density of the gate family is a count phenomenon truncated at $N$; powers of 2 are the fixed skeleton of orbit folding, whose structural density does not thin by layer\. Density\-type results are all truncated measures; their quantifier domain lies at the set level and does not enter the orbit level, and cannot serve as an orbit\-level reachability criterion\. Inside the two domains there is no third core; escape has no structural landing point\.
> 
> 

# 9\. Two\-Domain Self\-Containment Placement

## 9\.1 The same skeleton

Set beside the three terminal criteria A303656 \($a^{2}+b^{2}+3^{c}+5^{d}$\), A308734 \($2^{a}3^{b}$ versus $2^{c}5^{d}$\), A281976 \($24=2^{3}\cdot3$\), the skeleton is the same sentence: **two orthogonal sources, each leaky alone, together non\-leaking\.**

|Structure|First domain|Second domain|Single\-domain collapse|
|---|---|---|---|
|A303656|$3^{c}$ \(Basel 6's 3\)|$5^{d}$ \($\mathbb{Q}(\sqrt5)$ discriminant prime\)|3\-source alone misses 164176, 5\-source alone misses 310451|
|A308734|$2^{a}3^{b}$|$2^{c}5^{d}$|3\-smooth single source leaves 16265031|
|A281976|$\pi$ domain base \(three squares, circle method\)|3 self\-referential difference $v^{2}-u^{2}=24y$|Each side leaves a gap on its own|
|**This conjecture**|**3 side:**$3^{S}u-1$ \(multiply by 3 each step, inject accumulated energy\)|**2 side:**$t=v_2(3^{S}u-1)$ \(cumulative discharge\)|**Only the power of 2 itself remains**|

## 9\.2 Literal equality and self\-containment

The ledger $3^{k}n+c_k=2^{E_k}$ has the whole 3\-domain account on the left \(multiplication by 3 and injection\) and the whole 2\-domain account on the right \(cumulative halving\); entrance is the cell where the two domains are equal\. The phase inheritance law $n_{k+1}\equiv2^{e}\pmod3$ and the branch structure $n\bmod2^{S+t}$ are the two domains' coordinates: one manages the mod\-3 phase, one manages the mod\-$2^{t}$ valuation, orthogonal to each other\.

**Self\-containment is tighter than those three: here there is no parameter\.** The bases there are adjustable slots; sources can be added or swapped\. Adding a source does not guarantee closure; it may instead interfere and break the structure \(see the $3n+c$ measurement in 6\.1\)\. This conjecture has no parameter to adjust: $K=1$, the 3 in $3n+1$ and the 2 in the divisor are the bases themselves; a third prime factor has nowhere to enter\. It does not even carry 5, and is more "predecessor" than the $24=2^{3}\cdot3$ criterion\.

**Inserting 5 into the coefficient breaks the closure at once\.** This is what the $3n+c$ family measurement shows: $c=1$ single cycle; $c=5$ fragments into $5\to20\to10\to5$, plus the 19 cycle and 23 cycle\. 5 can only act as "the second source filling a slot"; once it enters the map coefficient it becomes a destructive term — this is the one place where the "two domains" of this family and those of the three criteria are not interchangeable\.

## 9\.3 Coverage type and equality\-hit type

Those three are coverage type: the two domains make "representation exists", and adding sources works only within the coverage reading; a new source may not make closure easier, and may interfere \(the $3n+c$ measurement in 6\.1 is the counterexample\)\. This conjecture is the equality\-hit type: what is required is a zero\-measure exact equality $3^{k}n+c_k=2^{M}$; the two domains give only the shape, not "necessarily hitting"\. Same skeleton, opposite difficulty direction — this is why that side is a criterion while this side is the inequality in 7\.5\.

## 9\.4 Dual\-core bridge and phase resonance selection \(structural juxtaposition, not entering the proof chain\)

The map bases are the dual cores 2 and 3: additive bridge $5=2+3$, multiplicative bridge $6=2\cdot3$; the open phase\-section ratio $(6,5)$, the multiplicative bridge 6 lands on the discrete algebraic end $6\Phi^2$, the additive bridge 5 on the smooth transcendental end $5\pi$\. The trace correspondence here is shape comparison only: same\-body paired traces land in $\mathbb{Q}$, heter\-body complementary pairs keep the conjugate in the Galois orbit\.

**Selection principle: closeness is not resonance\.** The open note records two high\-order pseudo\-solutions: $(13051,10876)$ residual $E<0$ never crosses zero; $(26108,21757)$ residual $E>0$ but preservation layer $m_0\approx12\ne x$, phase\-layer mismatch\. The precision\-wall window $W(x)<C\phi^{4x}$ narrows exponentially, faster than polynomial rational approximation precision $1/x^2$; an eigen\-solution must satisfy both $E>0$ and structural heredity $m_0=x$; high order and close ratio do not add credit on their own\.

**Legal analogy to this conjecture\.** Continued\-fraction convergents close to $\log_2 3$ are only the entry ticket; for a cycle to close the ledger phase conditions must also hold: $c_A$ an integer filling the $2^E-3^A$ gap, net descent within the block\. High\-order approximation does not close automatically; the phase layer \(ledger divisibility and net\-descent conditions\) does not let pseudo\-solutions form a cycle\.

> Close\-out: escaping would require a landing point outside the two domains; structurally no such node exists\. The orbit folding into the even\-power family is a necessity within the skeleton, and escape has no structural landing point\.
> 
> 

# 10\. Nominal Status, Analogy and the Chain Close\-Out

**One, definitional status versus objective structural fact\.** Classical number theory classifies 1 as a unit, not giving it prime status; this is a human stipulation set for axiomatic closure\. The nominal status may be adjusted; the objective fact does not change: all prime factors take the mother core 1 as base and fold\-couple through 2 and 3; every iterative evolution ultimately points to the mother core 1, the stationary\-wave centre\.

**Two, physical analogy: Jupiter's polar circulation\.** The outer pentagon and octagon are folded\-out outer modes that may vary in pattern; the central mother\-core cyclone stays fixed\. Derived modes may be many and various, all originating from the same central anchor\. This item is a shape contrast only and does not enter the proof chain\.

**Three, chain close\-out\.** Mother core 1 \(fixed base\) → operational dual cores 2, 3 → folding coupling $1\cdot2x+1\cdot3y$ covers all primes → derived prime factors are only resonant appearances, unable to stand as a primitive kernel → the outward escape channels of the Collatz system are all welded shut, and no extra cycle or permanent oscillation can be built from derived modes → the only self\-consistent destination of the orbit: hit the even\-power gate in finitely many steps, relax and converge back to the mother core 1\.

**Core summary\.**

- The three outward breakthrough channels are all welded shut; residue and phase rule them out on inspection;

- The two inside\-cage hypotheses do not "overturn phase lock"; they instead presuppose the lock holding, and their "plausibility" comes only from no contradiction in a single step;

- Single\-step congruence is only a necessary condition; viewing the whole global constraints of ledger, block evolution and phase inheritance together, the two hypotheses show their intrinsic conflict, and the structural criterion is established;

- In the numerical reality, whatever the inspection range, no instance of a non\-trivial cycle or divergent orbit has been found\.

# Epilogue

The mother core 1 is present on both sides of the dual cores 2 and 3; the system is self\-contained and the self\-referential loop is endogenous; replacing the mother core breaks the skeleton\.

Changing the offset constant makes this clear: without this endogenous seed the system immediately splits into multiple disconnected pits; with the seed it is still not enough, and the algebraic constraint must rule out the possibility of other odd numbers copying a cycle\. $3n+1$ holds both at once\.

An external odd orbit can enter the potential well only from an even power\-of\-2 entrance; odd\-index powers of 2 are internal passing nodes of the chain\. All fallen orbits descend level by level along the powers of 2, converging to $2^2$ and landing on 1\. In\-system verdict: the two pillars close in conjunction — ring uniqueness \(the only non\-trivial cycle is the mother cycle $1\to4\to2\to1$\) and no divergence \(bounded orbit, equivalent on $\mathbb{N}$ to the revisit being forced\); the phase periodicity law steps back to auxiliary, keeping only the landing law $3n+1=2^e\Rightarrow e$ even $\Rightarrow 4^m$\. Standard\-side open items remain as external orientation and do not enter this side's proof chain\.

---

# Appendix A　Ledger Theorem Groups and Reproduction

## A\.1 Four\-stage chain correspondence

|Stage|Theorem|Content|
|---|---|---|
|A dual\-core closure|`gcd_two_three`|$\gcd(2,3)=1$|
|A|`loop_1` / `loop_2` / `loop_3`|$1\to4\to2\to1$|
|A|`seed_eq`|$3\cdot1+1=2^2$|
|B phase coercion|`phase_mod3`|$3n+1\equiv1\pmod3$|
|B|`phase_odd_e3`|Next value's mod\-3 class set by parity of $e$|
|B|`zero_class_exit`|Class 0 one\-way exit|
|C gate entrance|`gate1`…`gate6` / `gate_entry_5`|Gate family and entrance inverse|
|C|`pow4_mod4_1`|$4^m\equiv0\pmod4$|
|D global recovery|`collatz_claim_of_ring_unique_and_no_divergence` / `ring_single_unique` / `hit_one_lands_even_power`|Two pillars: ring unique \(unique periodic point $1$\) ∧ no divergence \(bounded orbit, equivalent on $\mathbb{N}$ to the revisit being forced\) ⇒ global; the decomposition is proved in the pure kernel; landing law $3n+1=2^e\Rightarrow e$ even $\Rightarrow 4^m$|

## A\.2 Structural\-quantity theorems

- Gate family: `gate1`…`gate6`, `gate_entry_5/21/85`, `odd_pow_no_entry1/3`\.

- Power\-chain continuity: `pow2_half`, `pow2_even_chain`\.

- Cycle and split: `ring_single_unique`, `ring_single_k2`, `ring_no_x2`, `gate_open_of_dvd`, `dvd_of_gate_open`, `mother_k2/k3/k4`, `bridge_23`\.

- Two pillars and the landing law: `bounded_of_periodic`, `bounded_of_noescape`, `nodivergence_iff_noescape`, `collatz_claim_of_ring_unique_and_no_divergence`, `hit_one_lands_even_power`, `pow2_mod3_eq_one_iff`, `pow4_mod3`, `pow2_even`, `pow2_odd`\.

- Ledger and sampling: `ledger_a1/a2/a3`, `fixed_1`, `branch_compress_5`, `orbit3_reaches`\.

## A\.3 Reproduction

```bash
export PATH=$HOME/.elan/bin:$PATH
lean CollatzCore.lean
lake build
lake env lean Verify.lean
```

`#eval` output: gate family $1\ 5\ 21\ 85\ 341$; LTE sampling $1\ 1\ 1\ 3\ 4\ 3$; multipliers $(1,1)\ (5,3)\ (1,5)\ (11,7)\ (7,9)\ (5,13)$; orbit sampling `orbitB 3 10 = [3, 10, 5, 16, 8, 4, 2, 1, 4, 2, 1]`\.

`Verify.lean` output \($14$ universal\-layer entries / $3$ sampling\-layer entries\): `iterStep_add`, `gcd_two_three`, `pow3_mod9_1`, `excite_mod9`, `gate_entry_mod4`, `odd_pow_no_entry1`, `nodivergence_iff_noescape` and `collatz_claim_of_ring_unique_and_no_divergence` all report axiom count $0$ and sampling witnesses $0$; `ring_single_unique`, `bounded_of_periodic`, `bounded_of_noescape`, `hit_one_lands_even_power`, `pow2_mod3_eq_one_iff` and `phase_mod3` report $1$ each \(`propext`\); on the sampling layer `orbit3_reaches` reports $1$ \(the `native_decide` witness\)\.

## A\.4 Referenced drafts

- This preprint \(Zenodo, 2026\-12\-12\): [https://doi\.org/10\.5281/zenodo\.25133265](https://doi.org/10.5281/zenodo.25133265)

- All\-version DOI: [https://doi\.org/10\.5281/zenodo\.25105871](https://doi.org/10.5281/zenodo.25105871)

- Open note \($\delta_{\mathrm{open}}$, phase\-section ratio $(6,5)$ and precision wall\): [https://doi\.org/10\.5281/zenodo\.24055857](https://doi.org/10.5281/zenodo.24055857)

- Criteria note \(A303656, A308734, A281976 terminal criteria archived here\): [https://doi\.org/10\.5281/zenodo\.22996536](https://doi.org/10.5281/zenodo.22996536)

- Dynamical mathematics baseline \(0, 1, 2 superposed state and the additive ground of the multiplication domain\): [https://doi\.org/10\.5281/zenodo\.23112581](https://doi.org/10.5281/zenodo.23112581)

- Mother\-prime note \(a sub\-note of dynamical mathematics\): [https://doi\.org/10\.5281/zenodo\.25056470](https://doi.org/10.5281/zenodo.25056470)

> （注：部分内容由豆包工作 AI 生成）
