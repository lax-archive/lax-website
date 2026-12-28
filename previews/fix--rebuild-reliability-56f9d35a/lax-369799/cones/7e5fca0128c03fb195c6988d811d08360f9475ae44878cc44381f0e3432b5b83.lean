-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Ring.Parity
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation

-- Lax369799.RankedSystems
section
namespace Lax369799.RankedSystems

abbrev RankedSet := ℕ → Type

end Lax369799.RankedSystems
end

-- Lax369799.SetAlgebras
section
namespace Lax369799.SetAlgebras
end Lax369799.SetAlgebras
end

-- Lax369799.AutomatonProperty
section
namespace Lax369799.AutomatonProperty
end Lax369799.AutomatonProperty
end

-- Lax369799.UnfoldAutomata
section
namespace Lax369799.UnfoldAutomata
end Lax369799.UnfoldAutomata
end

-- Lax369799.AlgebraicTransitions
section
namespace Lax369799.AlgebraicTransitions

open RankedSystems SetAlgebras AutomatonProperty UnfoldAutomata

noncomputable def decodeTypes {B : RankedSet} [Fintype (B 1)] {n : ℕ}
    (b : Fin n → Fin (Fintype.card (B 1))) : Fin n → B 1 :=
  fun i => (Fintype.equivFin (B 1)).symm (b i)

end Lax369799.AlgebraicTransitions
end
