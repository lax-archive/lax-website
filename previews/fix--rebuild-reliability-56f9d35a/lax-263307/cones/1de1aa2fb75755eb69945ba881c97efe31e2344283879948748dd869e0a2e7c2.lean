-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Analysis.SpecialFunctions.Log.Base
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Log.NegMulLog
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Finite
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Finsupp.Defs
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.List.Basic
import Mathlib.Data.List.Chain
import Mathlib.Data.List.Count
import Mathlib.Data.NNRat.Lemmas
import Mathlib.Data.NNReal.Basic
import Mathlib.Data.Nat.Bits
import Mathlib.Logic.Equiv.Prod
import Mathlib.Tactic.DeriveFintype

-- Lax263307.Entropy
section
namespace Lax263307.Entropy

/-- Entropy measured with natural logarithms. -/
noncomputable def naturalEntropy {n : ℕ} (π : Fin n → ℝ) : ℝ :=
  ∑ v, Real.negMulLog (π v)

/-- Shannon entropy in bits. -/
noncomputable def entropy {n : ℕ} (π : Fin n → ℝ) : ℝ :=
  naturalEntropy π / Real.log 2

/-- Total product probability of ordered adjacent vertex pairs. -/
noncomputable def adjacencyMass {n : ℕ} (G : SimpleGraph (Fin n))
    [DecidableRel G.Adj] (π : Fin n → ℝ) : ℝ :=
  ∑ u, ∑ v, if G.Adj u v then π u * π v else 0

/-- Sum of endpoint-cost products over unordered edges. -/
noncomputable def edgeCost {n : ℕ} (G : SimpleGraph (Fin n))
    [DecidableRel G.Adj] (x : Fin n → ℝ) : ℝ :=
  adjacencyMass G x / 2

end Lax263307.Entropy
end

-- Lax263307.PathSampling
section
namespace Lax263307.PathSampling

open Entropy (adjacencyMass edgeCost)

/-- Finite outcome probabilities and their associated vertex sets. -/
structure Distribution (n q : ℕ) where
  /-- Probability of each outcome. -/
  probability : Fin q → ℝ
  /-- Probabilities are nonnegative. -/
  nonnegative : ∀ i, 0 ≤ probability i
  /-- Total probability is one. -/
  normalized : (∑ i, probability i) = 1
  /-- The vertices used by each outcome. -/
  vertices : Fin q → Finset (Fin n)

/-- Probability of using a particular vertex. -/
noncomputable def load {n q : ℕ} (P : Distribution n q) (v : Fin n) : ℝ :=
  ∑ i, if v ∈ P.vertices i then P.probability i else 0

/-- Expected number of used vertices. -/
noncomputable def expectedSize {n q : ℕ} (P : Distribution n q) : ℝ :=
  ∑ i, P.probability i * ((P.vertices i).card : ℝ)

/-- Probability that independent outcomes have a common vertex. -/
noncomputable def collisionProbability {n q : ℕ} (P : Distribution n q) : ℝ :=
  ∑ i, ∑ j, if ¬Disjoint (P.vertices i) (P.vertices j) then
    P.probability i * P.probability j else 0

/-- Probability that a graph edge joins independent outcomes. -/
noncomputable def adjacencyProbability {n q : ℕ} (G : SimpleGraph (Fin n))
    [DecidableRel G.Adj] (P : Distribution n q) : ℝ :=
  ∑ i, ∑ j, if ∃ u ∈ P.vertices i, ∃ v ∈ P.vertices j, G.Adj u v then
    P.probability i * P.probability j else 0

end Lax263307.PathSampling
end

-- Lax263307.RoutingNormalization
section
namespace Lax263307.RoutingNormalization
end Lax263307.RoutingNormalization
end

-- Lax455465.ConcurrentFlow
section
namespace Lax455465.ConcurrentFlow
end Lax455465.ConcurrentFlow
end

-- Lax263307.VertexSplitting
section
namespace Lax263307.VertexSplitting
end Lax263307.VertexSplitting
end

-- Lax263307.RouteDistributions
section
namespace Lax263307.RouteDistributions

open PathSampling (load)

open scoped NNReal NNRat

open RoutingNormalization VertexSplitting

open Lax455465.ConcurrentFlow

structure Distribution {n : ℕ} (G : SimpleGraph (Fin n)) (q : ℕ) where
  probability : Fin q → ℝ
  nonnegative : ∀ i, 0 ≤ probability i
  normalized : (∑ i, probability i) = 1
  route : Fin q → List (Fin n)
  valid : ∀ i, 0 < probability i → (route i).Nodup ∧ (route i).IsChain G.Adj ∧ route i ≠ []
  uniform : ∀ u v, (∑ i, if (route i).head? = some u ∧ (route i).getLast? = some v then
    probability i else 0) = 1 / (n : ℝ) ^ 2

noncomputable def Distribution.toSampling {n q : ℕ} {G : SimpleGraph (Fin n)}
    (D : Distribution G q) : PathSampling.Distribution n q where
  probability := D.probability
  nonnegative := D.nonnegative
  normalized := D.normalized
  vertices i := (D.route i).toFinset

end Lax263307.RouteDistributions
end

-- Lax263307.ConditionalRoutes
section
namespace Lax263307.ConditionalRoutes

open RouteDistributions

noncomputable def conditional {n q : ℕ} {G : SimpleGraph (Fin n)}
    (D : Distribution G q) (u v : Fin n) (i : Fin q) : ℝ :=
  if (D.route i).head? = some u ∧ (D.route i).getLast? = some v then
    (n : ℝ) ^ 2 * D.probability i else 0

end Lax263307.ConditionalRoutes
end

-- Lax263307.FiniteProductSampling
section
namespace Lax263307.FiniteProductSampling

variable {ι κ : Type*} [Fintype ι] [Fintype κ] [DecidableEq ι]

noncomputable def weight (f : ι → κ → ℝ) (φ : ι → κ) : ℝ := ∏ a, f a (φ a)

end Lax263307.FiniteProductSampling
end

-- Lax263307.CoupledRouteSampling
section
namespace Lax263307.CoupledRouteSampling

open RouteDistributions ConditionalRoutes

open FiniteProductSampling

noncomputable def uniformWeight (n : ℕ) : Fin n → ℝ := fun _ => 1 / (n : ℝ)

noncomputable def jointWeight {n q t m : ℕ} {G : SimpleGraph (Fin n)}
    (D : Distribution G q) (a b : Fin m → Fin t)
    (φ : Fin t → Fin n) (ψ : Fin m → Fin q) : ℝ :=
  weight (fun _ : Fin t => uniformWeight n) φ *
    weight (fun e => conditional D (φ (a e)) (φ (b e))) ψ

end Lax263307.CoupledRouteSampling
end

-- Lax263307.CoupledSamplingBounds
section
namespace Lax263307.CoupledSamplingBounds

open scoped Classical

open PathSampling (adjacencyProbability collisionProbability expectedSize)

open RouteDistributions CoupledRouteSampling

def Interaction {n q : ℕ} (G : SimpleGraph (Fin n))
    (D : Distribution G q) (i j : Fin q) : Prop :=
  ¬Disjoint (D.route i).toFinset (D.route j).toFinset ∨
    ∃ u ∈ (D.route i).toFinset, ∃ v ∈ (D.route j).toFinset, G.Adj u v

noncomputable instance {n q : ℕ} (G : SimpleGraph (Fin n))
    (D : Distribution G q) (i j : Fin q) : Decidable (Interaction G D i j) := Classical.propDecidable _

noncomputable def badProbability {n q t m : ℕ} (G : SimpleGraph (Fin n))
    (D : Distribution G q) (a b : Fin m → Fin t) : ℝ :=
  ∑ φ, ∑ ψ, if ∃ e f, Function.Injective ![a e, b e, a f, b f] ∧ Interaction G D (ψ e) (ψ f)
    then jointWeight D a b φ ψ else 0

axiom bad_probability_bound {n q t m : ℕ} (G : SimpleGraph (Fin n)) [DecidableRel G.Adj]
    (D : Distribution G q) (hn : 0 < n) (a b : Fin m → Fin t) :
    badProbability G D a b ≤ (m : ℝ) ^ 2 *
      (collisionProbability D.toSampling +
        adjacencyProbability G D.toSampling)

end Lax263307.CoupledSamplingBounds
end
