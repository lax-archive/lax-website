-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finite.Sigma
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation
import Mathlib.SetTheory.Cardinal.Finite

-- Lax369799.RankedSystems
section
namespace Lax369799.RankedSystems

abbrev RankedSet := ℕ → Type

def RankwiseFinite (A : RankedSet) : Prop := ∀ n, Finite (A n)

end Lax369799.RankedSystems
end

-- Lax369799.SupportedSystems
section
namespace Lax369799.SupportedSystems
end Lax369799.SupportedSystems
end

-- Lax369799.SupportedAlgebras
section
namespace Lax369799.SupportedAlgebras
end Lax369799.SupportedAlgebras
end

-- Lax369799.SupportEvaluation
section
namespace Lax369799.SupportEvaluation

open RankedSystems (RankedSet RankwiseFinite)

open SupportedSystems SupportedAlgebras

structure Observation (B : RankedSet) (n : ℕ) where
  arity : Fin (n+1)
  ports : Fin arity.val ↪ Fin n
  value : B arity.val

axiom finite_observations {B : RankedSet} (hB : RankwiseFinite B) (n : ℕ) :
    Finite (Observation B n)

end Lax369799.SupportEvaluation
end
