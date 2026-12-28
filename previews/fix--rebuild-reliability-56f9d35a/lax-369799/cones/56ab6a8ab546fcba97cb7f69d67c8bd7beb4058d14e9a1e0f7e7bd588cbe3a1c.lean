-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Option
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation
import Mathlib.SetTheory.Cardinal.Finite

-- Lax369799.RankedSystems
section
namespace Lax369799.RankedSystems

abbrev RankedSet := ℕ → Type

abbrev Symbol (A : RankedSet) := (n : ℕ) × A n

end Lax369799.RankedSystems
end

-- Lax369799.Flattening
section
namespace Lax369799.Flattening
end Lax369799.Flattening
end

-- Lax369799.Algebras
section
namespace Lax369799.Algebras
end Lax369799.Algebras
end

-- Lax369799.DeterministicPieces
section
namespace Lax369799.DeterministicPieces
end Lax369799.DeterministicPieces
end

-- Lax369799.DeterministicNormalForms
section
namespace Lax369799.DeterministicNormalForms

open RankedSystems Flattening Algebras DeterministicPieces

/-- Missing unary pieces are copies of the distinguished vertex. -/
def label {A : RankedSet} {k : ℕ} (a : A k) (P : Fin (k + 1) → Option (A 1)) :
    Fin (k + 2) → Symbol A :=
  Fin.cases ⟨k, a⟩ (fun i => match P i with
    | none => ⟨k, a⟩
    | some b => ⟨1, b⟩)

end Lax369799.DeterministicNormalForms
end
