-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation
import Mathlib.SetTheory.Cardinal.Finite

-- Lax369799.RankedSystems
section
namespace Lax369799.RankedSystems

abbrev RankedSet := ℕ → Type

abbrev RankedMap (A B : RankedSet) := ∀ n, A n → B n

end Lax369799.RankedSystems
end

-- Lax369799.Flattening
section
namespace Lax369799.Flattening

open RankedSystems

abbrev WithHole (A : RankedSet) (k : ℕ) : RankedSet := fun n => A n ⊕ PLift (k = n)

end Lax369799.Flattening
end

-- Lax369799.Algebras
section
namespace Lax369799.Algebras
end Lax369799.Algebras
end

-- Lax369799.Renaming
section
namespace Lax369799.Renaming
end Lax369799.Renaming
end

-- Lax369799.SystemEvaluation
section
namespace Lax369799.SystemEvaluation

open RankedSystems Algebras Renaming Flattening

/-- Replace the hole symbol by a letter of its rank. -/
def fillLetter {A : RankedSet} {k : ℕ} (a : A k) : RankedMap (WithHole A k) A :=
  fun _ b => match b with
    | .inl b => b
    | .inr ⟨h⟩ => h ▸ a

end Lax369799.SystemEvaluation
end
