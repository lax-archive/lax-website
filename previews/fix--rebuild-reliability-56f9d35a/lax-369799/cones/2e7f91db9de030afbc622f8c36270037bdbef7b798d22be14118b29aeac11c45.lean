-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Group.Nat.Even
import Mathlib.Algebra.Ring.Parity
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation
import Mathlib.Order.CompleteLattice.Basic
import Mathlib.Order.FixedPoints

-- Lax369799.RankedSystems
section
namespace Lax369799.RankedSystems

abbrev RankedSet := ℕ → Type

end Lax369799.RankedSystems
end

-- Lax369799.Morphisms
section
namespace Lax369799.Morphisms
end Lax369799.Morphisms
end

-- Lax369799.TransitionSystems
section
namespace Lax369799.TransitionSystems

structure TransitionSystem (P : Type) where
  size : ℕ
  initial : Fin size
  edge : Fin size → Fin size → Prop
  valuation : Fin size → Set P
  reachable : ∀ v, Relation.ReflTransGen edge initial v

abbrev TransitionSystem.Vertex {P : Type} (S : TransitionSystem P) := Fin S.size

end Lax369799.TransitionSystems
end

-- Lax369799.TransitionEncoding
section
namespace Lax369799.TransitionEncoding

open RankedSystems Morphisms TransitionSystems

abbrev TransitionAlphabet (P : Type) : RankedSet := fun _ => Set P

end Lax369799.TransitionEncoding
end

-- Lax369799.Algebras
section
namespace Lax369799.Algebras
end Lax369799.Algebras
end

-- Lax369799.UnfoldAutomata
section
namespace Lax369799.UnfoldAutomata

open RankedSystems Morphisms Algebras

structure WordCondition (unary nullary : ℕ) where
  states : ℕ
  initial : Fin states
  step : Fin states → (Fin unary ⊕ Fin nullary) → Fin states
  priority : Fin states → ℕ
  final : Set (Fin states)

structure UnfoldAutomaton (A : RankedSet) where
  unary : ℕ
  nullary : ℕ
  transition : ∀ n, A (n + 1) → Set (Fin (n + 1) → Fin unary)
  leafTransition : A 0 → Set (Fin nullary)
  condition : WordCondition unary nullary

end Lax369799.UnfoldAutomata
end

-- Lax369799.ModalTransitions
section
namespace Lax369799.ModalTransitions
end Lax369799.ModalTransitions
end

-- Lax369799.FiniteParityGames
section
namespace Lax369799.FiniteParityGames
end Lax369799.FiniteParityGames
end

-- Lax369799.ParityWinningRegions
section
namespace Lax369799.ParityWinningRegions
end Lax369799.ParityWinningRegions
end

-- Lax369799.ParityFixedPoints
section
namespace Lax369799.ParityFixedPoints

open FiniteParityGames ParityWinningRegions

attribute [local instance] Classical.propDecidable

end Lax369799.ParityFixedPoints
end

-- Lax369799.ParityGameEquations
section
namespace Lax369799.ParityGameEquations

open FiniteParityGames ParityWinningRegions ParityFixedPoints

attribute [local instance] Classical.propDecidable

end Lax369799.ParityGameEquations
end

-- Lax369799.ModalAcceptanceGame
section
namespace Lax369799.ModalAcceptanceGame

open TransitionEncoding TransitionSystems UnfoldAutomata ModalTransitions FiniteParityGames

abbrev Marking {P : Type} (M : UnfoldAutomaton (TransitionAlphabet P))
    (S : TransitionSystem P) := Fin M.condition.states → Set S.Vertex

abbrev Vertex {P : Type} (M : UnfoldAutomaton (TransitionAlphabet P))
    (S : TransitionSystem P) :=
  (Fin M.condition.states × S.Vertex) ⊕ ((S.Vertex × Marking M S) ⊕ Bool)

end Lax369799.ModalAcceptanceGame
end

-- Lax369799.ModalGameEquations
section
namespace Lax369799.ModalGameEquations

open TransitionSystems TransitionEncoding UnfoldAutomata ModalTransitions ModalAcceptanceGame

open FiniteParityGames ParityWinningRegions ParityFixedPoints

attribute [local instance] Classical.propDecidable

def lift {P : Type} (M : UnfoldAutomaton (TransitionAlphabet P)) (S : TransitionSystem P) :
    Marking M S →o Set (Vertex M S) where
  toFun := fun X t => match t with
    | .inl (q, v) => v ∈ X q
    | .inr (.inl (v, ρ)) => ∀ q w, S.edge v w → w ∈ ρ q → w ∈ X q
    | .inr (.inr b) => b = true
  monotone' := by
    intro X Y h t ht
    rcases t with ⟨q, v⟩ | (⟨v, ρ⟩ | b)
    · exact h q ht
    · exact fun q w hw hρ => h q (ht q w hw hρ)
    · exact ht

end Lax369799.ModalGameEquations
end
