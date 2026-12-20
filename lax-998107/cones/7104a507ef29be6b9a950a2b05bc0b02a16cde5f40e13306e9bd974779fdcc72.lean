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

abbrev Tuple (X : Type) (k : ℕ) := Fin k ↪ X

def Nine (S : Finset (Perm V)) : Prop :=
  ∀ x y : Tuple V 9, ∃ g ∈ Subgroup.closure (S : Set (Perm V)), ∀ i, g (x i) = y i

def Prepared (S : Finset (Perm V)) : Prop :=
  (∀ g ∈ S, g⁻¹ ∈ S) ∧ Subgroup.closure (S : Set (Perm V)) = alternatingGroup V ∧
  S.card ≤ (Fintype.card V)^3 ∧ Nine S ∧ 10^16 ≤ Fintype.card V ∧
  100000000 ≤ log (Fintype.card V)

end

end Lax998107.Setup
end

-- Lax998107.BoundedOrder
section
namespace Lax998107.BoundedOrder

open Equiv Real

axiom growth :
    ∀ H : ℝ, 0 < H → ∃ b n₀ : ℕ, 1 ≤ b ∧
      ∀ {X : Type} [Fintype X] [DecidableEq X] (S : Finset (Perm X)),
        let n := Fintype.card X
        n₀ ≤ n → Setup.Prepared S → ¬ Setup.Covers S ((n^b)^40) →
          (∀ g ∈ Setup.ball S (n^b), orderOf g ≤ n^2) →
            H * (log n)^2 ≤ log (Setup.ball S (n^b)).card

end Lax998107.BoundedOrder
end
