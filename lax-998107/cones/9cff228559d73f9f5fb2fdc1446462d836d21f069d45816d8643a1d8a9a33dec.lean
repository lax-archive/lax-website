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

def Covers (S : Finset (Perm V)) (W : ℕ) : Prop :=
  ∀ g ∈ alternatingGroup V, g ∈ ball S W

def exponent (S : Finset (Perm V)) (W : ℕ) : ℝ :=
  log (ball S W).card / log (Fintype.card V)

def radius (n W : ℕ) (C : ℝ) : ℕ := ⌊(W : ℝ) * exp (C * log n)⌋₊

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

def mark (n : ℕ) : ℕ := ⌈log n ^ 4⌉₊

end

end Lax998107.Setup
end

-- Lax998107.Stage
section
open Equiv

open scoped Classical

noncomputable section

namespace Lax998107.Stage

variable {V : Type} [Fintype V] [DecidableEq V]

def Start (S : Finset (Perm V)) (U : ℕ) : Prop :=
  Setup.Frame S ∧ 1 ≤ U ∧
    4 * (Setup.mark (Fintype.card V) : ℝ) ≤ Setup.exponent S U ∧
    Setup.Ready S U (Setup.mark (Fintype.card V))

def Many (S : Finset (Perm V)) (R : ℕ) : Prop :=
  ∃ g ∈ Setup.ball S R, g ≠ 1 ∧
    (Fintype.card V : ℝ) ^ (1 - (1 : ℝ) / 10^160) ≤
      ((Finset.univ.filter fun x => g x = x).card : ℝ)

end Lax998107.Stage

end
end

-- Lax998107.FixedPoints
section
open Equiv

open scoped Classical

noncomputable section

namespace Lax998107.FixedPoints

axiom finish :
    ∃ (C : ℝ) (n₀ : ℕ), ∀ (V : Type) [Fintype V] [DecidableEq V]
      (S : Finset (Perm V)) (U R : ℕ),
      n₀ ≤ Fintype.card V → Stage.Start S U → U ≤ R → Stage.Many S R →
      Setup.Covers S (Setup.radius (Fintype.card V) R C)

end Lax998107.FixedPoints

end
end
