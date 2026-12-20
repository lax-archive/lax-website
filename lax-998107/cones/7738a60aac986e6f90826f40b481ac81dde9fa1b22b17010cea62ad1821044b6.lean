-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.List.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Data.Fintype.CardEmbedding
import Mathlib.Data.Fintype.Perm
import Mathlib.GroupTheory.SpecificGroups.Alternating
import Mathlib.Logic.Equiv.Fintype

-- Lax998107.Setup
section
namespace Lax998107.Setup

open Real Equiv

open scoped Classical

noncomputable section

variable {V : Type} [Fintype V] [DecidableEq V]

abbrev Tuple (X : Type) (k : ℕ) := Fin k ↪ X

def onTuple (k : ℕ) (g : Perm V) : Perm (Tuple V k) :=
  (Equiv.refl (Fin k)).embeddingCongr g

def IsLaw (p : Perm V → ℝ) : Prop := (∀ g, 0 ≤ p g) ∧ ∑ g, p g = 1

def imageMass (p : Perm V → ℝ) {k : ℕ} (x y : Tuple V k) : ℝ :=
  ∑ g : Perm V, if onTuple k g x = y then p g else 0

def Precise (p : Perm V → ℝ) (k : ℕ) : Prop :=
  ∀ j ≤ k, ∀ x y : Tuple V j, |(Fintype.card (Tuple V j) : ℝ) * imageMass p x y - 1|
    ≤ (Fintype.card V : ℝ) ^ (-100 * (k : ℝ))

def mark (n : ℕ) : ℕ := ⌈log n ^ 4⌉₊

end

end Lax998107.Setup
end

-- Lax998107.Comparison
section
open Equiv

open scoped Classical

noncomputable section

namespace Lax998107.Comparison

variable {V : Type} [Fintype V] [DecidableEq V]

def mean (p : Perm V → ℝ) (f : Perm V → ℝ) : ℝ :=
  ∑ g, p g * f g

def hit {b : ℕ} (H : Finset V) (x : Setup.Tuple V b) : ℝ :=
  if ∀ j, x j ∈ H then 1 else 0

def TestBound (p : Perm V → ℝ) (E : Finset V) (b m : ℕ) (δ : ℝ) : Prop :=
  let uniform := fun _ : Perm V => (Fintype.card (Perm V) : ℝ)⁻¹
  let mass := (E.card.descFactorial b : ℝ) / (Fintype.card V).descFactorial b
  ∀ (R : Setup.Tuple V b) (B : Finset V), B.card ≤ m → (∀ j, R j ∉ B) →
    ∀ F : Perm V → Perm V → ℝ, (∀ h g, |F h g| ≤ 1) →
    (∀ h g g' : Perm V, (∀ x ∈ B, g x = g' x) → F h g = F h g') →
    |mean p (fun h => mean p (fun g =>
        hit (E.image h) (Setup.onTuple b g R) * F h g)) -
      mean p (fun h => mean uniform (fun g =>
        hit (E.image h) (Setup.onTuple b g R) * F h g))| ≤ mass * δ

axiom compare :
    ∃ n₀ : ℕ, ∀ (V : Type) [Fintype V] [DecidableEq V]
      (p : Perm V → ℝ) (k : ℕ) (E : Finset V),
      let n := Fintype.card V
      Setup.IsLaw p → n₀ ≤ n → 100000000 ≤ Real.log n →
      Setup.mark n ≤ k → (k : ℝ) ≤ (n : ℝ)^((1 : ℝ)/10000) →
      Setup.Precise p k → (n : ℝ)^((49 : ℝ)/100) ≤ E.card →
      TestBound p E (k/4) (k - k/4 + 4*(k/100000)) ((n : ℝ)^(-(k : ℝ)/100))

end Lax998107.Comparison

end
end
