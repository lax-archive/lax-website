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

def PreciseAt (S : Finset (Perm V)) (W k : ℕ) : Prop :=
  ∃ p : Perm V → ℝ, Setup.IsLaw p ∧ Setup.Supported p S W ∧ Setup.Precise p k

def Sparse (S : Finset (Perm V)) (U W k b : ℕ) (ρ : ℝ) : Prop :=
  let n := Fintype.card V
  Start S U ∧ U * n^b ≤ W ∧
    Setup.mark n ≤ k ∧ (k : ℝ) ≤ (n : ℝ)^((1 : ℝ)/10000) ∧
    Setup.exponent S W ≤ (n : ℝ)^((1 : ℝ)/10000) ∧
    PreciseAt S W k ∧
    ((Setup.ball S (30*W)).card : ℝ) ≤ ((Setup.ball S W).card : ℝ) ^ (1+ρ) ∧
    ¬ Many S (30*W)

end Lax998107.Stage

end
end

-- Lax998107.ShortLists
section
open Equiv

open scoped Classical

noncomputable section

namespace Lax998107.ShortLists

axiom lists :
    ∃ (b n₀ : ℕ) (ρ : ℝ), 0 < ρ ∧ ρ ≤ (1 : ℝ)/1000 ∧
      ∀ (V : Type) [Fintype V] [DecidableEq V] (S : Finset (Perm V)) (U W k : ℕ),
        n₀ ≤ Fintype.card V → Stage.Sparse S U W k b ρ →
        ∃ (A : Finset (Perm V)) (E : Finset V), A ⊆ Setup.ball S W ∧
          ((Setup.ball S W).card : ℝ) ^ ((99 : ℝ)/100) ≤ A.card ∧
          (Fintype.card V : ℝ) ^ ((49 : ℝ)/100) ≤ E.card ∧
          ∀ y ∈ E, ((A.image fun a => a y).card : ℝ) ≤
            (Fintype.card V : ℝ) ^ (1 / (10 : ℝ)^180)

end Lax998107.ShortLists

end
end
