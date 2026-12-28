-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.Fintype.Prod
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

-- Lax369799.InitialAlgebra
section
namespace Lax369799.InitialAlgebra
end Lax369799.InitialAlgebra
end

-- Lax369799.PathAlgebra
section
namespace Lax369799.PathAlgebra

open RankedSystems Algebras InitialAlgebra

abbrev Result (Q : Type) (n : ℕ) := Q ⊕ (Fin n × Q)

abbrev Carrier (Q : Type) : RankedSet := fun n => Q → Set (Result Q n)

axiom finite_carrier (Q : Type) [Finite Q] : RankwiseFinite (Carrier Q)

end Lax369799.PathAlgebra
end
