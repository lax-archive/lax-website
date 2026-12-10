-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Group.Nat.Even
import Mathlib.Algebra.Ring.Parity
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Encodable.Pi
import Mathlib.Logic.Relation
import Mathlib.Order.CompleteLattice.Basic
import Mathlib.Order.FixedPoints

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

-- Lax369799.ModalMuCalculus
section
namespace Lax369799.ModalMuCalculus

open TransitionSystems

inductive Formula (P : Type) : ℕ → Type
  | top {n} : Formula P n
  | bot {n} : Formula P n
  | proposition {n} : P → Formula P n
  | negProposition {n} : P → Formula P n
  | variable {n} : Fin n → Formula P n
  | conj {n} : Formula P n → Formula P n → Formula P n
  | disj {n} : Formula P n → Formula P n → Formula P n
  | diamond {n} : Formula P n → Formula P n
  | box {n} : Formula P n → Formula P n
  | mu {n} : Formula P (n + 1) → Formula P n
  | nu {n} : Formula P (n + 1) → Formula P n

def Formula.eval {P : Type} (S : TransitionSystem P) :
    {n : ℕ} → Formula P n → (Fin n → Set S.Vertex) → Set S.Vertex
  | _, .top, _ => Set.univ
  | _, .bot, _ => ∅
  | _, .proposition p, _ => {v | p ∈ S.valuation v}
  | _, .negProposition p, _ => {v | p ∉ S.valuation v}
  | _, .variable x, ρ => ρ x
  | _, .conj φ ψ, ρ => φ.eval S ρ ∩ ψ.eval S ρ
  | _, .disj φ ψ, ρ => φ.eval S ρ ∪ ψ.eval S ρ
  | _, .diamond φ, ρ => {v | ∃ w, S.edge v w ∧ w ∈ φ.eval S ρ}
  | _, .box φ, ρ => {v | ∀ w, S.edge v w → w ∈ φ.eval S ρ}
  | _, .mu φ, ρ => sInf {X | φ.eval S (Fin.cases X ρ) ⊆ X}
  | _, .nu φ, ρ => sSup {X | X ⊆ φ.eval S (Fin.cases X ρ)}

abbrev Sentence (P : Type) := Formula P 0

def Models {P : Type} (S : TransitionSystem P) (φ : Sentence P) : Prop :=
  S.initial ∈ φ.eval S Fin.elim0

end Lax369799.ModalMuCalculus
end

-- Lax369799.MuSubstitution
section
namespace Lax369799.MuSubstitution

open ModalMuCalculus TransitionSystems

def lift {n m : ℕ} (f : Fin n → Fin m) : Fin (n + 1) → Fin (m + 1) :=
  Fin.cases 0 (fun i => (f i).succ)

def rename {P : Type} {n m : ℕ} (f : Fin n → Fin m) : Formula P n → Formula P m
  | .top => .top
  | .bot => .bot
  | .proposition p => .proposition p
  | .negProposition p => .negProposition p
  | .variable i => .variable (f i)
  | .conj φ ψ => .conj (rename f φ) (rename f ψ)
  | .disj φ ψ => .disj (rename f φ) (rename f ψ)
  | .diamond φ => .diamond (rename f φ)
  | .box φ => .box (rename f φ)
  | .mu φ => .mu (rename (lift f) φ)
  | .nu φ => .nu (rename (lift f) φ)

def liftSubstitution {P : Type} {n m : ℕ} (θ : Fin n → Formula P m) :
    Fin (n + 1) → Formula P (m + 1) :=
  Fin.cases (.variable 0) (fun i => rename Fin.succ (θ i))

def substitute {P : Type} {n m : ℕ} (θ : Fin n → Formula P m) : Formula P n → Formula P m
  | .top => .top
  | .bot => .bot
  | .proposition p => .proposition p
  | .negProposition p => .negProposition p
  | .variable i => θ i
  | .conj φ ψ => .conj (substitute θ φ) (substitute θ ψ)
  | .disj φ ψ => .disj (substitute θ φ) (substitute θ ψ)
  | .diamond φ => .diamond (substitute θ φ)
  | .box φ => .box (substitute θ φ)
  | .mu φ => .mu (substitute (liftSubstitution θ) φ)
  | .nu φ => .nu (substitute (liftSubstitution θ) φ)

end Lax369799.MuSubstitution
end

-- Lax369799.FiniteMuEquations
section
namespace Lax369799.FiniteMuEquations.value
end Lax369799.FiniteMuEquations.value

namespace Lax369799.FiniteMuEquations

open ModalMuCalculus TransitionSystems MuSubstitution

inductive Binder where | least | greatest

def bind {P : Type} {m : ℕ} : Binder → Formula P (m + 1) → Formula P m
  | .least, φ => .mu φ
  | .greatest, φ => .nu φ

def move (n m : ℕ) : Fin ((n + 1) + m) → Fin (n + (m + 1)) :=
  Fin.addCases (Fin.cases (Fin.natAdd n 0) (fun i => Fin.castAdd (m + 1) i))
    (fun j => Fin.natAdd n j.succ)

def solve {P : Type} (b : Binder) : {n m : ℕ} → (Fin n → Formula P (n + m)) → Fin n → Formula P m
  | 0, _, _ => Fin.elim0
  | n + 1, m, φ =>
    let g := solve b (fun i : Fin n => rename (move n m) (φ i.succ))
    let a := bind b (substitute
      (Fin.addCases (Fin.cases (.variable 0) g) (fun j => .variable j.succ)) (φ 0))
    Fin.cases a (fun i => substitute (Fin.cases a Formula.variable) (g i))

end Lax369799.FiniteMuEquations
end

-- Lax369799.FixedPointRetraction
section
namespace Lax369799
end Lax369799

namespace Lax369799.FixedPointRetraction
end Lax369799.FixedPointRetraction
end

-- Lax369799.Morphisms
section
namespace Lax369799.Morphisms
end Lax369799.Morphisms

namespace Lax369799.Morphisms.Morphism
end Lax369799.Morphisms.Morphism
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

def conjunction {P : Type} {n : ℕ} (l : List (Formula P n)) : Formula P n :=
  l.foldr Formula.conj .top

def disjunction {P : Type} {n : ℕ} (l : List (Formula P n)) : Formula P n :=
  l.foldr Formula.disj .bot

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
namespace Lax369799.ModalGameEquations.boundary
end Lax369799.ModalGameEquations.boundary

namespace Lax369799.ModalGameEquations.lift
end Lax369799.ModalGameEquations.lift

namespace Lax369799.ModalGameEquations.solve
end Lax369799.ModalGameEquations.solve

namespace Lax369799.ModalGameEquations

open TransitionSystems TransitionEncoding UnfoldAutomata ModalTransitions ModalAcceptanceGame

open FiniteParityGames ParityWinningRegions ParityFixedPoints

attribute [local instance] Classical.propDecidable

end Lax369799.ModalGameEquations
end

-- Lax369799.PriorityCompilation
section
namespace Lax369799.PriorityCompilation

open ModalMuCalculus MuSubstitution TransitionEncoding TransitionSystems UnfoldAutomata

open ModalAcceptanceGame

def boundary {P : Type} {d m : ℕ} (n : ℕ)
    (θ : ℕ → Fin d → Formula P m) : ℕ → Fin d → Formula P (d+m) :=
  fun p q => if p = n then .variable (Fin.castAdd m q)
    else rename (Fin.natAdd d) (θ p q)

def compile {P : Type} {d : ℕ} (priority : Fin d → ℕ)
    (transition : Fin d → Formula P d) :
    (n : ℕ) → {m : ℕ} → (ℕ → Fin d → Formula P m) → Fin d → Formula P m
  | 0, _, θ => fun q => substitute (θ (priority q)) (transition q)
  | n+1, _, θ => FiniteMuEquations.solve
      (if n % 2 = 0 then .greatest else .least) (compile priority transition n (boundary n θ))

def sentence {P : Type} {d : ℕ} (priority : Fin d → ℕ)
    (transition : Fin d → Formula P d) (depth : ℕ) (initial : Fin d) : Sentence P :=
  compile priority transition depth (fun _ _ => .bot) initial

end Lax369799.PriorityCompilation
end

-- Lax369799.FiniteModalData
section
namespace Lax369799.FiniteModalData

open ModalMuCalculus ModalTransitions UnfoldAutomata

def elements (α : Type) [Fintype α] [Encodable α] : List α :=
  letI : LinearOrder α := LinearOrder.lift' (fun a : α => Encodable.encode a) Encodable.encode_injective
  Finset.univ.sort (· ≤ ·)

abbrev Data (P : Type) (u z d p : ℕ) :=
  Fin d × (Fin d → (Fin u ⊕ Fin z) → Fin d) ×
    (Fin d → Fin (p+1)) × (Fin d → Bool) ×
    ((P → Bool) → Fin z → Bool) × ((P → Bool) → (Fin u → Bool) → Bool)

def word {P : Type} {u z d p : ℕ} (t : Data P u z d p) : WordCondition u z where
  states := d
  initial := t.1
  step := t.2.1
  priority := fun q => (t.2.2.1 q).val
  final := {q | t.2.2.2.1 q = true}

def valuationFormula {P : Type} [Fintype P] [Encodable P] {n : ℕ} (ν : P → Bool) : Formula P n :=
  conjunction ((elements P).map (fun a => if ν a then .proposition a else .negProposition a))

def supportFormula {P : Type} {u z d p : ℕ} (t : Data P u z d p) (q : Fin d)
    (B : Fin u → Bool) : Formula P d :=
  let bs := (elements (Fin u)).filter (fun b => B b = true)
  .conj (conjunction (bs.map (fun b => .diamond (.variable (t.2.1 q (.inl b))))))
    (.box (disjunction (bs.map (fun b => .variable (t.2.1 q (.inl b))))))

def transition {P : Type} [Fintype P] [Encodable P] [DecidableEq P] {u z d p : ℕ}
    (t : Data P u z d p) (q : Fin d) : Formula P d :=
  disjunction ((elements (P → Bool)).map (fun ν : P → Bool =>
    .conj (valuationFormula ν) (.disj
      (if ∃ a : Fin z,t.2.2.2.2.1 ν a = true ∧ t.2.2.2.1 (t.2.1 q (.inr a)) = true
        then .box .bot else .bot)
      (disjunction (((elements (Fin u → Bool)).filter (fun B => t.2.2.2.2.2 ν B = true)).map (supportFormula t q))))))

def compile {P : Type} [Fintype P] [Encodable P] [DecidableEq P] {u z d p : ℕ}
    (t : Data P u z d p) : Sentence P :=
  let D := word t
  PriorityCompilation.sentence (fun q => ModalAcceptanceGame.ceiling D - D.priority q)
    (transition t) (ModalAcceptanceGame.ceiling D+1) D.initial

open TransitionEncoding TransitionSystems

axiom exists_table {P : Type} [Fintype P] [Encodable P] [DecidableEq P]
    (M : UnfoldAutomaton (TransitionAlphabet P)) (p : ℕ)
    (hp : ∀ q,M.condition.priority q ≤ p) :
    ∃ t : Data P M.unary M.nullary M.condition.states p,
      ∀ S,Models S (compile t) ↔ ParityWinningRegions.Winning (ModalAcceptanceGame.game M S) true
        (ModalAcceptanceGame.position M.condition.initial S.initial)

end Lax369799.FiniteModalData
end
