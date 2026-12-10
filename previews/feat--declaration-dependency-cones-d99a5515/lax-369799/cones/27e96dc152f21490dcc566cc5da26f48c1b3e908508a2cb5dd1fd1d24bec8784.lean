-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Ring.Parity
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation
import Mathlib.Order.CompleteLattice.Basic

-- Lax369799.RankedSystems
section
namespace Lax369799.RankedSystems.sum
end Lax369799.RankedSystems.sum

namespace Lax369799.RankedSystems

abbrev RankedSet := ℕ → Type

abbrev Symbol (A : RankedSet) := (n : ℕ) × A n

structure Presentation (A : RankedSet) (n : ℕ) (V : Type) where
  label : V → Symbol A
  initial : Set V
  root : Set V
  edge : V → ℕ → V ⊕ Fin n → Prop
  direction_valid : ∀ v d t, edge v d t → d < (label v).1

def Presentation.Step {A : RankedSet} {n : ℕ} {V : Type}
    (S : Presentation A n V) (v w : V) : Prop :=
  ∃ d, S.edge v d (.inl w)

def Presentation.Reachable {A : RankedSet} {n : ℕ} {V : Type}
    (S : Presentation A n V) (v : V) : Prop :=
  ∃ r, (r ∈ S.initial ∨ r ∈ S.root) ∧ Relation.ReflTransGen S.Step r v

structure SetSystem (A : RankedSet) (n : ℕ) where
  size : ℕ
  graph : Presentation A n (Fin size)
  reachable : ∀ v, graph.Reachable v

abbrev SetSystem.Vertex {A : RankedSet} {n : ℕ} (S : SetSystem A n) := Fin S.size

def SetSystem.Deterministic {A : RankedSet} {n : ℕ} (S : SetSystem A n) : Prop :=
  (∃ i, S.graph.initial = {i}) ∧ S.graph.root = ∅ ∧
  ∀ v d, d < (S.graph.label v).1 → ∃! t, S.graph.edge v d t

abbrev System (A : RankedSet) (n : ℕ) := {S : SetSystem A n // S.Deterministic}

end Lax369799.RankedSystems
end

-- Lax369799.Morphisms
section
namespace Lax369799.Morphisms
end Lax369799.Morphisms

namespace Lax369799.Morphisms.Morphism
end Lax369799.Morphisms.Morphism
end

-- Lax369799.TransitionSystems
section
namespace Lax369799.TransitionSystems
end Lax369799.TransitionSystems

namespace Lax369799.TransitionSystems.TransitionSystem
end Lax369799.TransitionSystems.TransitionSystem
end

-- Lax369799.TransitionEncoding
section
namespace Lax369799.TransitionEncoding

open RankedSystems Morphisms TransitionSystems

abbrev TransitionAlphabet (P : Type) : RankedSet := fun _ => Set P

end Lax369799.TransitionEncoding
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

-- Lax369799.Algebras
section
namespace Lax369799.Algebras
end Lax369799.Algebras

namespace Lax369799.Algebras.Algebra
end Lax369799.Algebras.Algebra

namespace Lax369799.Algebras.AlgebraMorphism
end Lax369799.Algebras.AlgebraMorphism
end

-- Lax369799.UnfoldAutomata
section
namespace Lax369799.UnfoldAutomata.FiniteBranch
end Lax369799.UnfoldAutomata.FiniteBranch

namespace Lax369799.UnfoldAutomata.InfiniteBranch
end Lax369799.UnfoldAutomata.InfiniteBranch

namespace Lax369799.UnfoldAutomata.Labelling
end Lax369799.UnfoldAutomata.Labelling

namespace Lax369799.UnfoldAutomata.WordCondition.run
end Lax369799.UnfoldAutomata.WordCondition.run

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

abbrev Rank {A : RankedSet} {n : ℕ} (S : System A n) (v : S.val.Vertex) :=
  (S.val.graph.label v).1

structure Run {A : RankedSet} (M : UnfoldAutomaton A) (S : System A 0) where
  edgeType : ∀ v, Fin (Rank S v) → Fin M.unary
  leafType : ∀ v, Rank S v = 0 → Fin M.nullary
  transitions : ∀ v k (h : Rank S v = k + 1),
    (fun i => edgeType v (Fin.cast h.symm i)) ∈
      M.transition k (h ▸ (S.val.graph.label v).2)
  leaves : ∀ v (h : Rank S v = 0),
    leafType v h ∈ M.leafTransition (h ▸ (S.val.graph.label v).2)

end Lax369799.UnfoldAutomata
end

-- Lax369799.BisimAutomata
section
namespace Lax369799.BisimAutomata
end Lax369799.BisimAutomata
end

-- Lax369799.ModalMuCalculus
section
namespace Lax369799.ModalMuCalculus
end Lax369799.ModalMuCalculus

namespace Lax369799.ModalMuCalculus.Formula
end Lax369799.ModalMuCalculus.Formula

namespace Lax369799.ModalMuCalculus.Formula.bot
end Lax369799.ModalMuCalculus.Formula.bot

namespace Lax369799.ModalMuCalculus.Formula.box
end Lax369799.ModalMuCalculus.Formula.box

namespace Lax369799.ModalMuCalculus.Formula.conj
end Lax369799.ModalMuCalculus.Formula.conj

namespace Lax369799.ModalMuCalculus.Formula.diamond
end Lax369799.ModalMuCalculus.Formula.diamond

namespace Lax369799.ModalMuCalculus.Formula.disj
end Lax369799.ModalMuCalculus.Formula.disj

namespace Lax369799.ModalMuCalculus.Formula.eval
end Lax369799.ModalMuCalculus.Formula.eval

namespace Lax369799.ModalMuCalculus.Formula.mu
end Lax369799.ModalMuCalculus.Formula.mu

namespace Lax369799.ModalMuCalculus.Formula.negProposition
end Lax369799.ModalMuCalculus.Formula.negProposition

namespace Lax369799.ModalMuCalculus.Formula.nu
end Lax369799.ModalMuCalculus.Formula.nu

namespace Lax369799.ModalMuCalculus.Formula.proposition
end Lax369799.ModalMuCalculus.Formula.proposition

namespace Lax369799.ModalMuCalculus.Formula.top
end Lax369799.ModalMuCalculus.Formula.top

namespace Lax369799.ModalMuCalculus.Formula.variable
end Lax369799.ModalMuCalculus.Formula.variable
end

-- Lax369799.ModalTransitions
section
namespace Lax369799.ModalTransitions

open TransitionEncoding TransitionSystems UnfoldAutomata ModalMuCalculus

def marking {P : Type} (M : UnfoldAutomaton (TransitionAlphabet P))
    {S : RankedSystems.System (TransitionAlphabet P) 0} (r : Run M S)
    (q : Fin M.condition.states) (v : S.val.Vertex) :
    Fin M.condition.states → Set S.val.Vertex :=
  fun p => {w | ∃ i, S.val.graph.edge v i.val (.inl w) ∧
    M.condition.step q (.inl (r.edgeType v i)) = p}

end Lax369799.ModalTransitions
end
