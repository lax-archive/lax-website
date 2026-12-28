-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation

-- Lax369799.RankedSystems
section
namespace Lax369799.RankedSystems

abbrev RankedSet := ℕ → Type

def RankwiseFinite (A : RankedSet) : Prop := ∀ n, Finite (A n)

end Lax369799.RankedSystems
end

-- Lax369799.Algebras
section
namespace Lax369799.Algebras
end Lax369799.Algebras
end

-- Lax369799.PolynomialContexts
section
namespace Lax369799.PolynomialContexts
end Lax369799.PolynomialContexts
end

-- Lax369799.NonemptyPowersets
section
namespace Lax369799.NonemptyPowersets

open RankedSystems Algebras PolynomialContexts

abbrev Carrier (B : RankedSet) : RankedSet := fun n => {s : Set (B n) // s.Nonempty}

axiom finite_carrier {B : RankedSet} (hB : RankwiseFinite B) : RankwiseFinite (Carrier B)

end Lax369799.NonemptyPowersets
end
