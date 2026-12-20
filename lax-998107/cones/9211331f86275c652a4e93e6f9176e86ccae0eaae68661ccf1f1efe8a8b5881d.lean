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

def Many (S : Finset (Perm V)) (R : ℕ) : Prop :=
  ∃ g ∈ Setup.ball S R, g ≠ 1 ∧
    (Fintype.card V : ℝ) ^ (1 - (1 : ℝ) / 10^160) ≤
      ((Finset.univ.filter fun x => g x = x).card : ℝ)

end Lax998107.Stage

end
end
