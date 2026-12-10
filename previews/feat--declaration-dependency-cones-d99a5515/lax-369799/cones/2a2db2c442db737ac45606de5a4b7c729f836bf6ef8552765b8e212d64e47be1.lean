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
namespace Lax369799.RankedSystems.Presentation
end Lax369799.RankedSystems.Presentation

namespace Lax369799.RankedSystems.SetSystem
end Lax369799.RankedSystems.SetSystem

namespace Lax369799.RankedSystems.sum
end Lax369799.RankedSystems.sum

namespace Lax369799.RankedSystems

abbrev RankedSet := ℕ → Type

def RankwiseFinite (A : RankedSet) : Prop := ∀ n, Finite (A n)

end Lax369799.RankedSystems
end

-- Lax369799.Flattening
section
namespace Lax369799.Flattening
end Lax369799.Flattening

namespace Lax369799.Flattening.SetContext
end Lax369799.Flattening.SetContext

namespace Lax369799.Flattening.substitution
end Lax369799.Flattening.substitution
end

-- Lax369799.Morphisms
section
namespace Lax369799.Morphisms
end Lax369799.Morphisms

namespace Lax369799.Morphisms.Morphism
end Lax369799.Morphisms.Morphism
end

-- Lax369799.Algebras
section
namespace Lax369799.Algebras
end Lax369799.Algebras

namespace Lax369799.Algebras.Algebra
end Lax369799.Algebras.Algebra

namespace Lax369799.Algebras.AlgebraMorphism
end Lax369799.Algebras.AlgebraMorphism
end

-- Lax369799.PolynomialContexts
section
namespace Lax369799.PolynomialContexts
end Lax369799.PolynomialContexts

namespace Lax369799.PolynomialContexts.Polynomial
end Lax369799.PolynomialContexts.Polynomial
end

-- Lax369799.NonemptyPowersets
section
namespace Lax369799.NonemptyPowersets

open RankedSystems Algebras PolynomialContexts

abbrev Carrier (B : RankedSet) : RankedSet := fun n => {s : Set (B n) // s.Nonempty}

axiom finite_carrier {B : RankedSet} (hB : RankwiseFinite B) : RankwiseFinite (Carrier B)

end Lax369799.NonemptyPowersets
end
