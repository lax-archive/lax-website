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

-- Lax369799.FixedPointRetraction
section
namespace Lax369799
end Lax369799

namespace Lax369799.FixedPointRetraction
end Lax369799.FixedPointRetraction
end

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

namespace Lax369799.UnfoldAutomata.Run
end Lax369799.UnfoldAutomata.Run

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

def Realized {P : Type} (M : UnfoldAutomaton (TransitionAlphabet P))
    (ν : Set P) (B : Set (Fin M.unary)) : Prop :=
  ∃ (n : ℕ) (b : Fin (n + 1) → Fin M.unary), b ∈ M.transition n ν ∧ Set.range b = B

def OneStep {P : Type} (M : UnfoldAutomaton (TransitionAlphabet P))
    (q : Fin M.condition.states) (S : TransitionSystem P) (v : S.Vertex)
    (ρ : Fin M.condition.states → Set S.Vertex) : Prop :=
  ((∃ a ∈ M.leafTransition (S.valuation v), M.condition.step q (.inr a) ∈ M.condition.final) ∧
    ∀ w, ¬ S.edge v w) ∨
  ∃ B, Realized M (S.valuation v) B ∧
    (∀ b ∈ B, ∃ w, S.edge v w ∧ w ∈ ρ (M.condition.step q (.inl b))) ∧
    (∀ w, S.edge v w → ∃ b ∈ B, w ∈ ρ (M.condition.step q (.inl b)))

end Lax369799.ModalTransitions
end

-- Lax369799.FiniteParityGames
section
namespace Lax369799.FiniteParityGames

structure Game (V : Type) where
  eve : V → Prop
  edge : V → V → Prop
  priority : V → ℕ
  total : ∀ v, ∃ w, edge v w

def Game.IsPlay {V : Type} (G : Game V) (p : ℕ → V) : Prop :=
  ∀ n, G.edge (p n) (p (n + 1))

def Game.EveWins {V : Type} (G : Game V) (p : ℕ → V) : Prop :=
  ∃ c, ((∀ N, ∃ n, N ≤ n ∧ G.priority (p n) = c) ∧
    (∀ b, c < b → ¬ ∀ N, ∃ n, N ≤ n ∧ G.priority (p n) = b)) ∧ Even c

def Game.Legal {V : Type} (G : Game V) (eve : Bool) (f : V → V) : Prop :=
  ∀ v, (G.eve v ↔ eve = true) → G.edge v (f v)

def Game.Consistent {V : Type} (G : Game V) (eve : Bool)
    (f : V → V) (p : ℕ → V) : Prop :=
  ∀ n, (G.eve (p n) ↔ eve = true) → p (n + 1) = f (p n)

def Game.WinsFrom {V : Type} (G : Game V) (eve : Bool) (f : V → V) (v : V) : Prop :=
  ∀ p, G.IsPlay p → p 0 = v → G.Consistent eve f p → (G.EveWins p ↔ eve = true)

end Lax369799.FiniteParityGames
end

-- Lax369799.ParityWinningRegions
section
namespace Lax369799.ParityWinningRegions

open FiniteParityGames

def Winning {V : Type} (G : Game V) (player : Bool) (v : V) : Prop :=
  ∃ f, G.Legal player f ∧ G.WinsFrom player f v

end Lax369799.ParityWinningRegions
end

-- Lax369799.ParityFixedPoints
section
namespace Lax369799.ParityFixedPoints

open FiniteParityGames ParityWinningRegions

attribute [local instance] Classical.propDecidable

noncomputable def stop {V : Type} (G : Game V) (C W : Set V) : Game V where
  eve := G.eve
  edge := fun v w => if v ∈ C then w = v else G.edge v w
  priority := fun v => if v ∈ C then if v ∈ W then 0 else 1 else G.priority v
  total := by
    classical
    intro v
    by_cases h : v ∈ C
    · exact ⟨v, by simp [h]⟩
    · obtain ⟨w, hw⟩ := G.total v
      exact ⟨w, by simp [h, hw]⟩

end Lax369799.ParityFixedPoints
end

-- Lax369799.ParityGameEquations
section
namespace Lax369799.ParityGameEquations.solve
end Lax369799.ParityGameEquations.solve

namespace Lax369799.ParityGameEquations

open FiniteParityGames ParityWinningRegions ParityFixedPoints

attribute [local instance] Classical.propDecidable

end Lax369799.ParityGameEquations
end

-- Lax369799.ModalAcceptanceGame
section
namespace Lax369799.ModalAcceptanceGame.target
end Lax369799.ModalAcceptanceGame.target

namespace Lax369799.ModalAcceptanceGame

open TransitionEncoding TransitionSystems UnfoldAutomata ModalTransitions FiniteParityGames

abbrev Marking {P : Type} (M : UnfoldAutomaton (TransitionAlphabet P))
    (S : TransitionSystem P) := Fin M.condition.states → Set S.Vertex

abbrev Vertex {P : Type} (M : UnfoldAutomaton (TransitionAlphabet P))
    (S : TransitionSystem P) :=
  (Fin M.condition.states × S.Vertex) ⊕ ((S.Vertex × Marking M S) ⊕ Bool)

def position {P : Type} {M : UnfoldAutomaton (TransitionAlphabet P)} {S : TransitionSystem P}
    (q : Fin M.condition.states) (v : S.Vertex) : Vertex M S := .inl (q, v)

def selection {P : Type} {M : UnfoldAutomaton (TransitionAlphabet P)} {S : TransitionSystem P}
    (v : S.Vertex) (ρ : Marking M S) : Vertex M S := .inr (.inl (v, ρ))

def terminal {P : Type} {M : UnfoldAutomaton (TransitionAlphabet P)} {S : TransitionSystem P}
    (b : Bool) : Vertex M S := .inr (.inr b)

def Edge {P : Type} (M : UnfoldAutomaton (TransitionAlphabet P)) (S : TransitionSystem P) :
    Vertex M S → Vertex M S → Prop
  | .inl (q, v), .inr (.inl (w, ρ)) => v = w ∧ OneStep M q S v ρ
  | .inl (q, v), .inr (.inr false) => ¬ ∃ ρ, OneStep M q S v ρ
  | .inr (.inl (v, ρ)), .inl (q, w) => S.edge v w ∧ w ∈ ρ q
  | .inr (.inl (v, ρ)), .inr (.inr true) => ¬ ∃ q w, S.edge v w ∧ w ∈ ρ q
  | .inr (.inr b), .inr (.inr c) => b = c
  | _, _ => False

def eve {P : Type} (M : UnfoldAutomaton (TransitionAlphabet P)) (S : TransitionSystem P) :
    Vertex M S → Prop
  | .inl _ => True
  | .inr _ => False

def ceiling {u z : ℕ} (D : WordCondition u z) : ℕ :=
  2 * (Finset.univ.sup D.priority + 1)

def priority {P : Type} (M : UnfoldAutomaton (TransitionAlphabet P)) (S : TransitionSystem P) :
    Vertex M S → ℕ
  | .inl (q, _) => ceiling M.condition - M.condition.priority q
  | .inr (.inr false) => 1
  | _ => 0

noncomputable def game {P : Type} (M : UnfoldAutomaton (TransitionAlphabet P))
    (S : TransitionSystem P) : Game (Vertex M S) where
  eve := eve M S
  edge := Edge M S
  priority := priority M S
  total := by
    classical
    intro v
    rcases v with ⟨q, v⟩ | (⟨v, ρ⟩ | b)
    · by_cases h : ∃ ρ, OneStep M q S v ρ
      · exact ⟨selection v h.choose, rfl, h.choose_spec⟩
      · exact ⟨terminal false, h⟩
    · by_cases h : ∃ q w, S.edge v w ∧ w ∈ ρ q
      · obtain ⟨q, w, h⟩ := h
        exact ⟨position q w, h⟩
      · exact ⟨terminal true, h⟩
    · exact ⟨terminal b, rfl⟩

end Lax369799.ModalAcceptanceGame
end

-- Lax369799.ModalGameEquations
section
namespace Lax369799.ModalGameEquations.lift
end Lax369799.ModalGameEquations.lift

namespace Lax369799.ModalGameEquations

open TransitionSystems TransitionEncoding UnfoldAutomata ModalTransitions ModalAcceptanceGame

open FiniteParityGames ParityWinningRegions ParityFixedPoints

attribute [local instance] Classical.propDecidable

def project {P : Type} (M : UnfoldAutomaton (TransitionAlphabet P)) (S : TransitionSystem P) :
    Set (Vertex M S) →o Marking M S where
  toFun := fun X q => {v | position q v ∈ X}
  monotone' := fun _ _ h _ _ hv => h hv

def statePriority {P : Type} (M : UnfoldAutomaton (TransitionAlphabet P))
    (q : Fin M.condition.states) : ℕ := ceiling M.condition - M.condition.priority q

def boundary {P : Type} (M : UnfoldAutomaton (TransitionAlphabet P)) (S : TransitionSystem P)
    (B : Fin M.condition.states → S.Vertex → Prop) : Set (Vertex M S) :=
  {t | match t with
    | .inl (q, v) => B q v
    | _ => False}

noncomputable def stopped {P : Type} (M : UnfoldAutomaton (TransitionAlphabet P))
    (S : TransitionSystem P) (n : ℕ) (ρ : ℕ → Marking M S) : Game (Vertex M S) :=
  stop (game M S) (boundary M S (fun q _ => n ≤ statePriority M q))
    (boundary M S (fun q v => OneStep M q S v (ρ (statePriority M q))))

noncomputable def solve {P : Type} (M : UnfoldAutomaton (TransitionAlphabet P))
    (S : TransitionSystem P) : ℕ → (ℕ → Marking M S) → Marking M S
  | 0, ρ => fun q => {v | OneStep M q S v (ρ (statePriority M q))}
  | n + 1, ρ => if Even n then
      sSup {X : Marking M S | X ≤ solve M S n (Function.update ρ n X)}
    else sInf {X : Marking M S | solve M S n (Function.update ρ n X) ≤ X}

axiom solve_stopped {P : Type} (M : UnfoldAutomaton (TransitionAlphabet P))
    (S : TransitionSystem P) (n : ℕ) (ρ : ℕ → Marking M S) :
    project M S (Winning (stopped M S n ρ) true) = solve M S n ρ

end Lax369799.ModalGameEquations
end
