-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Option
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Quot
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation
import Mathlib.SetTheory.Cardinal.Finite

-- Lax369799.RankedSystems
section
namespace Lax369799.RankedSystems

abbrev RankedSet := ℕ → Type

end Lax369799.RankedSystems
end

-- Lax369799.FinitePresentations
section
namespace Lax369799.FinitePresentations
end Lax369799.FinitePresentations
end

-- Lax369799.Flattening
section
namespace Lax369799.Flattening
end Lax369799.Flattening
end

-- Lax369799.FiniteContexts
section
namespace Lax369799.FiniteContexts
end Lax369799.FiniteContexts
end

-- Lax369799.FiniteContextualOrder
section
namespace Lax369799.FiniteContextualOrder
end Lax369799.FiniteContextualOrder
end

-- Lax369799.FiniteSyntacticAlgebra
section
namespace Lax369799.FiniteSyntacticAlgebra
end Lax369799.FiniteSyntacticAlgebra
end

-- Lax369799.SetAlgebras
section
namespace Lax369799.SetAlgebras
end Lax369799.SetAlgebras
end

-- Lax369799.FiniteAcceptance
section
namespace Lax369799.FiniteAcceptance
end Lax369799.FiniteAcceptance
end

-- Lax369799.AutomatonProperty
section
namespace Lax369799.AutomatonProperty
end Lax369799.AutomatonProperty
end

-- Lax369799.ExtremalContexts
section
namespace Lax369799.ExtremalContexts

open RankedSystems Flattening SetAlgebras AutomatonProperty

structure Boundary (k : ℕ) where
  root : Prop
  loops : Set (Fin k)

abbrev Data (A : RankedSet) (k : ℕ) := Boundary k × (Fin (k + 1) → A 1)

end Lax369799.ExtremalContexts
end

-- Lax369799.ExpandedSyntacticAlgebra
section
namespace Lax369799.ExpandedSyntacticAlgebra
end Lax369799.ExpandedSyntacticAlgebra
end

-- Lax369799.ExtendedContexts
section
namespace Lax369799.ExtendedContexts

open RankedSystems (RankedSet)

open FinitePresentations FiniteContexts FiniteContextualOrder FiniteSyntacticAlgebra

open FiniteAcceptance ExpandedSyntacticAlgebra

open ExtremalContexts (Data)

inductive Marker where
  | initial
  | root
  deriving DecidableEq

abbrev Piece (A : RankedSet) := A 1 × Set Marker

abbrev Pieces (A : RankedSet) (k : ℕ) := Fin (k + 1) → Piece A

def canonical {A : RankedSet} {k : ℕ} (x : Data A k) : Pieces A k :=
  fun i => ⟨x.2 i, {m | match m with
    | .root => x.1.root
    | .initial => Fin.cases x.1.root (fun j => j ∈ x.1.loops) i}⟩

end Lax369799.ExtendedContexts
end
