-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Max
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.List.OfFn
import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Positivity

-- Lax641446.FiniteCuts
section
namespace Lax641446.FiniteCuts

/-- An undirected rational-capacity graph.  Zero capacities encode absent edges.
There are no input demand weights: all distinct pairs have demand one. -/
structure Graph where
  n : ℕ
  two_le : 2 ≤ n
  capacity : Fin n → Fin n → ℚ
  nonnegative : ∀ i j, 0 ≤ capacity i j
  symmetric : ∀ i j, capacity i j = capacity j i
  diagonal : ∀ i, capacity i i = 0

/-- A nonempty proper subset of the vertices. -/
def IsCut {n : ℕ} (S : Finset (Fin n)) : Prop := 0 < S.card ∧ S.card < n

instance {n : ℕ} (S : Finset (Fin n)) : Decidable (IsCut S) :=
  inferInstanceAs (Decidable (0 < S.card ∧ S.card < n))

def cuts (n : ℕ) : Finset (Finset (Fin n)) := Finset.univ.filter IsCut

@[simp] theorem mem_cuts {n : ℕ} {S : Finset (Fin n)} : S ∈ cuts n ↔ IsCut S := by
  simp [cuts]

theorem cuts_nonempty (G : Graph) : (cuts G.n).Nonempty := by
  have hn : 0 < G.n := lt_of_lt_of_le (by decide : 0 < 2) G.two_le
  refine ⟨{⟨0, hn⟩}, mem_cuts.mpr ?_⟩
  simpa [IsCut] using (show 0 < 1 ∧ 1 < G.n from ⟨by decide, by have := G.two_le; omega⟩)

/-- Each unordered separated pair occurs once, with its endpoint in `S` first. -/
def Graph.cutCapacity (G : Graph) (S : Finset (Fin G.n)) : ℚ :=
  ∑ i ∈ S, ∑ j ∈ Finset.univ \ S, G.capacity i j

def Graph.cutRatio (G : Graph) (S : Finset (Fin G.n)) : ℚ :=
  G.cutCapacity S / ((S.card : ℚ) * (G.n - S.card : ℕ))

/-- The actual minimum over all nonempty proper cuts, not a relaxation. -/
def Graph.phi (G : Graph) : ℚ :=
  ((cuts G.n).image G.cutRatio).min' ((cuts_nonempty G).image _)

end Lax641446.FiniteCuts
end

-- Lax641446.GapReduction
section
namespace Lax641446.GapReduction

open Lax641446.FiniteCuts

abbrev BitString := List Bool

/-- A self-delimiting binary block: unary length, terminator, then the bits. -/
def block (s : BitString) : BitString := List.replicate s.length true ++ false :: s

/-- Binary, not unary, representation of a natural number, with a length prefix. -/
def encodeNat (n : ℕ) : BitString := block (Computability.encodeNat n)

/-- Signed numerator and positive denominator, both in binary. -/
def encodeRat (q : ℚ) : BitString :=
  decide (q.num < 0) :: (encodeNat q.num.natAbs ++ encodeNat q.den)

def encodePair (p : BitString × BitString) : BitString := block p.1 ++ p.2

def encodeBool (b : Bool) : BitString := [b]

/-- A finite-stack, finite-alphabet Turing machine with a polynomial step bound.

Mathlib's `FinTM2` only supplies alphabet finiteness for the input stack.  The
extra condition here requires *every* stack alphabet to be finite.  Thus one
cannot store an arbitrary natural number or a function in a single stack symbol.
-/
def Polytime {α β : Type} (ea : α → BitString) (eb : β → BitString)
    (f : α → β) : Prop :=
  ∃ M : Turing.TM2ComputableInPolyTime ea eb f, ∀ k, Finite (M.tm.Γ k)

def encodeGraph (G : Graph) : BitString :=
  encodeNat G.n ++ (List.finRange G.n).flatMap (fun i =>
    (List.finRange G.n).flatMap (fun j => encodeRat (G.capacity i j)))

/-- A cut is returned as one bit per vertex, in vertex order. -/
def cutOfBits (G : Graph) (s : BitString) : Finset (Fin G.n) :=
  Finset.univ.filter (fun i => s[i.val]?.getD false = true)

/-- The approximation algorithm must return a feasible cut, not just an estimated value. -/
def ApproxAnswer (C : ℝ) (G : Graph) (s : BitString) : Prop :=
  s.length = G.n ∧ IsCut (cutOfBits G s) ∧
    (G.cutRatio (cutOfBits G s) : ℝ) ≤ C * (G.phi : ℝ)

abbrev Language := BitString → Prop

/-- NP via a deterministic polynomial-time verifier and a polynomial-length certificate. -/
def InNP (L : Language) : Prop :=
  ∃ (V : BitString × BitString → Bool) (p : Polynomial ℕ),
    Polytime encodePair encodeBool V ∧
    ∀ x, L x ↔ ∃ w, w.length ≤ p.eval x.length ∧ V (x, w) = true

/-- NP-hardness of the factor-`C` search problem, under one-call polynomial-time
oracle reductions.  The postprocessor must work for *every* valid approximate
answer, not just for a helpful choice of answer. -/
def ApproximationNPHard (C : ℝ) : Prop :=
  ∀ L : Language, InNP L →
    ∃ (query : BitString → Graph) (decideAnswer : BitString × BitString → Bool),
      Polytime id encodeGraph query ∧
      Polytime encodePair encodeBool decideAnswer ∧
      ∀ x s, ApproxAnswer C (query x) s → (decideAnswer (x, s) = true ↔ L x)

end Lax641446.GapReduction
end
