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

def hit {b : ℕ} (H : Finset V) (x : Setup.Tuple V b) : ℝ :=
  if ∀ j, x j ∈ H then 1 else 0

end Lax998107.Comparison

end
end
