-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Data.PNat.Basic
import Mathlib.Probability.Distributions.Uniform
import Mathlib.Probability.ProbabilityMassFunction.Constructions
import Mathlib.Topology.Algebra.InfiniteSum.ENNReal

-- Lax637351.Algorithm
section
namespace Lax637351.Algorithm

open scoped ENNReal Classical

noncomputable section

/-- A bit string in $\{0,1\}^n$. `Fin n` indexes positions $0,\ldots,n-1$;
`Fin 2` consists of the values zero and one. -/
abbrev BitString (n : ℕ) := Fin n → Fin 2

/-- A population of positive size $\mu$, listed as $\mu$ individuals with indices, so that equal
individuals count separately. An iteration writes the offspring into the slot of the deleted
individual, or leaves the population unchanged if the offspring itself is deleted or discarded;
up to the order of the individuals, this is adding it and then deleting. -/
abbrev Population (n : ℕ) (μ : ℕ+) := Fin μ → BitString n

/-- The number of one-bits in a string. -/
def ones {n : ℕ} (x : BitString n) : ℕ :=
  ∑ j : Fin n, (x j : ℕ)

/-- The function $\mathrm{Jump}_k$ with jump size `k`, usually considered for $n\ge2$ and
$1\le k\le n/2$. Fitness values are real numbers; natural-number subtraction is truncated
at zero. -/
def jump {n : ℕ} (k : ℕ) (x : BitString n) : ℝ :=
  if ones x ≤ n - k ∨ ones x = n then (k + ones x : ℕ) else (n - ones x : ℕ)

/-- The all-one string $1^n$, the unique optimum of $\mathrm{Jump}_k$ when $1\le k\le n$. -/
def optimum (n : ℕ) : BitString n := fun _ ↦ 1

/-- A coin flip, `true` with probability $p$ for $0\le p\le1$.
Outside this interval it always returns `false`; all algorithm claims use valid probabilities. -/
def coin (p : ℝ) : PMF Bool :=
  if h : 0 ≤ p ∧ p ≤ 1 then
    PMF.ofFintype (fun b : Bool ↦ ENNReal.ofReal (if b then p else 1 - p))
      -- Lean checks this proof that the probabilities sum to one; readers can skip it.
      (by simp_all [← ENNReal.ofReal_add])
  else PMF.pure false

/-- Independent random bits, each equal to one with probability $p$: a string $x$ has
probability $p^{|x|_1}(1-p)^{n-|x|_1}$ for $0\le p\le1$. Here `coin p (x j = 1)` is $p$ if
$x_j=1$ and $1-p$ if $x_j=0$. -/
def independentBits (n : ℕ) (p : ℝ) : PMF (BitString n) :=
  PMF.ofFintype (fun x ↦ ∏ j, coin p (x j = 1))
    -- Lean checks this proof that the probabilities sum to one; readers can skip it.
    (by
      have h := (coin p).tsum_coe
      rw [tsum_fintype] at h
      rw [← Fintype.prod_sum (fun (_ : Fin n) (b : Fin 2) ↦ coin p (b = 1))]
      simp [Fin.sum_univ_two, add_comm] at h ⊢
      simp [h])

/-- Uniform crossover: at each position an independent fair mask bit selects one parent.
Sampling the mask uniformly among all bit strings gives independent fair choices. -/
def crossover {n : ℕ} (x y mask : BitString n) : BitString n :=
  fun j ↦ if mask j = 1 then x j else y j

/-- Flip exactly the positions where the mutation mask is one. -/
def mutate {n : ℕ} (x mask : BitString n) : BitString n :=
  fun j ↦ if mask j = 1 then 1 - x j else x j

/-- Uniform deletion among the individuals of minimal `fitness` in `Q`, the $\mu+1$ individuals of
the population with the offspring added. Such an individual exists because `Q` is finite and
nonempty. -/
def deletionIndex {n : ℕ} (fitness : BitString n → ℝ) {μ : ℕ+}
    (Q : Fin ((μ : ℕ) + 1) → BitString n) : PMF (Fin ((μ : ℕ) + 1)) :=
  PMF.uniformOfFinset
    (Finset.univ.filter fun i ↦ ∀ j, fitness (Q i) ≤ fitness (Q j))
    -- Lean checks this proof that a minimal individual exists; readers can skip it.
    (by simpa [Finset.filter_nonempty_iff] using Finite.exists_min fun j ↦ fitness (Q j))

/-- One iteration of the $(\mu+1)$ GA, maximizing `fitness`.
Crossover parents are independent uniform draws with replacement; the parent in a
mutation-only iteration is uniform. Mutation flips each bit independently with probability $1/n$.
The offspring is inserted even if it equals an existing individual, before a worst individual is
deleted. If `avoidReplications` is `true`, an offspring of a mutation-only iteration that equals
its parent is discarded instead.
Each `←` draws a sample from the distribution on its right. -/
def step {n : ℕ} (fitness : BitString n → ℝ) {μ : ℕ+} (p_c : ℝ) (avoidReplications : Bool)
    (P : Population n μ) : PMF (Population n μ) := do
  let useCrossover ← coin p_c
  -- `y` is the uniform crossover of two parents (if branch) or a single parent (else branch).
  let y ← if useCrossover then do
      let (u, v) ← PMF.uniformOfFintype (Fin μ × Fin μ)
      let crossMask ← PMF.uniformOfFintype (BitString n)
      pure (crossover (P u) (P v) crossMask)
    else do
      let u ← PMF.uniformOfFintype (Fin μ)
      pure (P u)
  let flipMask ← independentBits n (1 / (n : ℝ))
  let z := mutate y flipMask
  -- Avoidance of replications: discard a mutation-only offspring equal to its parent y.
  if avoidReplications ∧ ¬useCrossover ∧ z = y then
    pure P
  else
    -- `Q` lists the μ + 1 individuals: the population `P`, followed by the offspring `z`.
    let Q := Fin.lastCases z P
    let d ← deletionIndex fitness Q
    -- Deleting an old individual puts z into its slot; deleting the offspring (the last
    -- individual in `Q`) leaves P unchanged.
    pure (if h : d.val < (μ : ℕ) then Function.update P ⟨d.val, h⟩ z else P)

end

end Lax637351.Algorithm
end

-- Lax637351.Runtime
section
namespace Lax637351.Runtime

open Lax637351.Algorithm

open scoped ENNReal Classical

noncomputable section

/-- The population distribution after $t$ iterations of the $(\mu+1)$ GA.
Initialization is uniform over all populations, equivalently independent uniform initial
individuals. Each subsequent iteration uses `step` with fitness $\mathrm{Jump}_k$. -/
def populationDistribution (n k : ℕ) (μ : ℕ+) (p_c : ℝ) (avoidReplications : Bool) (t : ℕ) :
    PMF (Population n μ) :=
  match t with
  | 0 => PMF.uniformOfFintype (Population n μ)
  | s + 1 => do
      let P ← populationDistribution n k μ p_c avoidReplications s
      step (jump k) p_c avoidReplications P

/-- The expected optimization time $\mathbb E[T]=\sum_{t=0}^{\infty}\Pr[T>t]$. The inner sum is
the probability that the population after $t$ iterations does not contain $1^n$; for
$1\le k\le n$ it equals $\Pr[T>t]$, since $1^n$ has the unique maximal fitness and is never
lost once present. The sum is in nonnegative extended reals and may equal infinity. An optimum
already present in the initial population is found at time zero. -/
def expectedOptimizationTime (n k : ℕ) (μ : ℕ+) (p_c : ℝ) (avoidReplications : Bool) : ℝ≥0∞ :=
  ∑' t : ℕ, ∑ P : Population n μ with (∀ i, P i ≠ optimum n),
    populationDistribution n k μ p_c avoidReplications t P

end

end Lax637351.Runtime
end

-- Lax637351.Theorem2i
section
namespace Lax637351.Theorem2i

open Lax637351.Algorithm Lax637351.Runtime

open scoped ENNReal

/-- $\mathbb E[T]\ge(np_c)^{k-\eta}/p_c$ for $0<p_c\le1$ with $p_c\ge N/n$ and
$2\le\mu\le\varepsilon\ln(np_c)$. -/
axiom bound :
    ∀ k : ℕ, 2 ≤ k →
    ∀ η : ℝ, 0 < η →
      ∃ ε : ℝ, 0 < ε ∧
      ∃ N : ℕ,
        ∀ n ≥ N,
        ∀ p_c : ℝ, 0 < p_c → p_c ≤ 1 → (N : ℝ) / n ≤ p_c →
        ∀ μ : ℕ+, 2 ≤ μ → μ ≤ ε * Real.log (n * p_c) →
          expectedOptimizationTime n k μ p_c (avoidReplications := true) ≥
            ENNReal.ofReal ((n * p_c) ^ ((k : ℝ) - η) / p_c)

end Lax637351.Theorem2i
end
