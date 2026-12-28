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

def ball (S : Finset (Perm V)) (W : ℕ) : Finset (Perm V) :=
  Finset.univ.filter fun g =>
    ∃ w : List (Perm V), (∀ a ∈ w, a ∈ S) ∧ w.length ≤ W ∧ w.prod = g

def exponent (S : Finset (Perm V)) (W : ℕ) : ℝ :=
  log (ball S W).card / log (Fintype.card V)

def Small (S : Finset (Perm V)) (W : ℕ) : Prop :=
  ∃ g ∈ ball S W, g ≠ 1 ∧ 100 * g.support.card ≤ 51 * Fintype.card V

abbrev Tuple (X : Type) (k : ℕ) := Fin k ↪ X

def onTuple (k : ℕ) (g : Perm V) : Perm (Tuple V k) :=
  (Equiv.refl (Fin k)).embeddingCongr g

def Nine (S : Finset (Perm V)) : Prop :=
  ∀ x y : Tuple V 9, ∃ g ∈ Subgroup.closure (S : Set (Perm V)), ∀ i, g (x i) = y i

def Prepared (S : Finset (Perm V)) : Prop :=
  (∀ g ∈ S, g⁻¹ ∈ S) ∧ Subgroup.closure (S : Set (Perm V)) = alternatingGroup V ∧
  S.card ≤ (Fintype.card V)^3 ∧ Nine S ∧ 10^16 ≤ Fintype.card V ∧
  100000000 ≤ log (Fintype.card V)

def Frame (S : Finset (Perm V)) : Prop :=
  (∀ g ∈ S, g⁻¹ ∈ S) ∧ Nine S ∧ 10^16 ≤ Fintype.card V ∧
  100000000 ≤ log (Fintype.card V) ∧ 100000 ≤ log (log (Fintype.card V))

def IsLaw (p : Perm V → ℝ) : Prop := (∀ g, 0 ≤ p g) ∧ ∑ g, p g = 1

def Supported (p : Perm V → ℝ) (S : Finset (Perm V)) (W : ℕ) : Prop :=
  ∀ g, p g ≠ 0 → g ∈ ball S W

def imageMass (p : Perm V → ℝ) {k : ℕ} (x y : Tuple V k) : ℝ :=
  ∑ g : Perm V, if onTuple k g x = y then p g else 0

def Ready (S : Finset (Perm V)) (W k : ℕ) : Prop :=
  ∃ p : Perm V → ℝ, IsLaw p ∧ Supported p S W ∧ (∀ g, p g⁻¹ = p g) ∧
    ∀ x : Tuple V k, (∑ y : Tuple V k,
      |imageMass p x y - (Fintype.card (Tuple V k) : ℝ)⁻¹|) / 2 ≤ exp (-10 * k)

def Precise (p : Perm V → ℝ) (k : ℕ) : Prop :=
  ∀ j ≤ k, ∀ x y : Tuple V j, |(Fintype.card (Tuple V j) : ℝ) * imageMass p x y - 1|
    ≤ (Fintype.card V : ℝ) ^ (-100 * (k : ℝ))

def base (n : ℕ) : ℕ := ⌈(100 / ((1 / 10^12 : ℝ) / 10^5)) * log n⌉₊

end

end Lax998107.Setup
end

-- Lax998107.InitialMixing
section
namespace Lax998107.InitialMixing

open Equiv Real

axiom start :
    ∃ A : ℝ, 0 ≤ A ∧ ∀ H : ℝ, 10^66 < H →
      ∀ {V : Type} [Fintype V] [DecidableEq V] (S : Finset (Perm V)),
        let n := Fintype.card V
        Setup.Frame S → ∀ R : ℕ, 1 ≤ R → H * log n ≤ Setup.exponent S R →
          ∃ W : ℕ, R ≤ W ∧ log W ≤ log R + A * log n ∧
            (Setup.Small S W ∨ Setup.Ready S W (Setup.base n))

end Lax998107.InitialMixing
end
