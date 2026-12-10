-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Group.List.Basic
import Mathlib.Algebra.Group.Nat.Even
import Mathlib.Algebra.Group.WithOne.Basic
import Mathlib.Algebra.Ring.Parity
import Mathlib.Computability.DFA
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finite.Defs
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Option
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.List.ProdSigma
import Mathlib.Data.Quot
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Data.Set.Lattice
import Mathlib.Logic.Encodable.Pi
import Mathlib.Logic.Relation
import Mathlib.Order.CompleteLattice.Basic
import Mathlib.Order.FixedPoints
import Mathlib.Order.Monotone.Basic
import Mathlib.SetTheory.Cardinal.Finite
import Mathlib.SetTheory.Cardinal.NatCard

-- Lax369799.RankedSystems
section
namespace Lax369799
end Lax369799

namespace Lax369799.RankedSystems
end Lax369799.RankedSystems

namespace Lax369799.RankedSystems.Presentation
end Lax369799.RankedSystems.Presentation

namespace Lax369799.RankedSystems.SetSystem
end Lax369799.RankedSystems.SetSystem

namespace Lax369799.RankedSystems.sum
end Lax369799.RankedSystems.sum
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

def Bisimulation {P : Type} (S T : TransitionSystem P)
    (R : S.Vertex → T.Vertex → Prop) : Prop :=
  R S.initial T.initial ∧ ∀ v w, R v w →
    S.valuation v = T.valuation w ∧
    (∀ v', S.edge v v' → ∃ w', T.edge w w' ∧ R v' w') ∧
    (∀ w', T.edge w w' → ∃ v', S.edge v v' ∧ R v' w')

def Bisimilar {P : Type} (S T : TransitionSystem P) : Prop :=
  ∃ R, Bisimulation S T R

def BisimulationInvariant {P : Type} (L : Set (TransitionSystem P)) : Prop :=
  ∀ S T, Bisimilar S T → (S ∈ L ↔ T ∈ L)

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

namespace Lax369799.UnfoldAutomata.UnfoldAutomaton
end Lax369799.UnfoldAutomata.UnfoldAutomaton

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

def conjunction {P : Type} {n : ℕ} (l : List (Formula P n)) : Formula P n :=
  l.foldr Formula.conj .top

def disjunction {P : Type} {n : ℕ} (l : List (Formula P n)) : Formula P n :=
  l.foldr Formula.disj .bot

end Lax369799.ModalTransitions
end

-- Lax369799.FiniteParityGames
section
namespace Lax369799
end Lax369799

namespace Lax369799.FiniteParityGames
end Lax369799.FiniteParityGames

namespace Lax369799.FiniteParityGames.Game
end Lax369799.FiniteParityGames.Game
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
namespace Lax369799.ParityGameEquations.solve
end Lax369799.ParityGameEquations.solve

namespace Lax369799.ParityGameEquations

open FiniteParityGames ParityWinningRegions ParityFixedPoints

attribute [local instance] Classical.propDecidable

end Lax369799.ParityGameEquations
end

-- Lax369799.ModalAcceptanceGame
section
namespace Lax369799.ModalAcceptanceGame.Edge
end Lax369799.ModalAcceptanceGame.Edge

namespace Lax369799.ModalAcceptanceGame.eve
end Lax369799.ModalAcceptanceGame.eve

namespace Lax369799.ModalAcceptanceGame.priority
end Lax369799.ModalAcceptanceGame.priority

namespace Lax369799.ModalAcceptanceGame.target
end Lax369799.ModalAcceptanceGame.target

namespace Lax369799.ModalAcceptanceGame

open TransitionEncoding TransitionSystems UnfoldAutomata ModalTransitions FiniteParityGames

def ceiling {u z : ℕ} (D : WordCondition u z) : ℕ :=
  2 * (Finset.univ.sup D.priority + 1)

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

end Lax369799.FiniteModalData
end

-- Lax369799.MonadicSecondOrder
section
namespace Lax369799.MonadicSecondOrder

open TransitionSystems

inductive Formula (P : Type) : ℕ → ℕ → Type
  | equal {m n} : Fin m → Fin m → Formula P m n
  | initial {m n} : Fin m → Formula P m n
  | proposition {m n} : P → Fin m → Formula P m n
  | edge {m n} : Fin m → Fin m → Formula P m n
  | member {m n} : Fin m → Fin n → Formula P m n
  | neg {m n} : Formula P m n → Formula P m n
  | disj {m n} : Formula P m n → Formula P m n → Formula P m n
  | existsVertex {m n} : Formula P (m + 1) n → Formula P m n
  | existsSet {m n} : Formula P m (n + 1) → Formula P m n

def Formula.eval {P : Type} (S : TransitionSystem P) :
    {m n : ℕ} → Formula P m n → (Fin m → S.Vertex) →
    (Fin n → Set S.Vertex) → Prop
  | _, _, .equal x y, ρ, _ => ρ x = ρ y
  | _, _, .initial x, ρ, _ => ρ x = S.initial
  | _, _, .proposition p x, ρ, _ => p ∈ S.valuation (ρ x)
  | _, _, .edge x y, ρ, _ => S.edge (ρ x) (ρ y)
  | _, _, .member x X, ρ, σ => ρ x ∈ σ X
  | _, _, .neg φ, ρ, σ => ¬ φ.eval S ρ σ
  | _, _, .disj φ ψ, ρ, σ => φ.eval S ρ σ ∨ ψ.eval S ρ σ
  | _, _, .existsVertex φ, ρ, σ => ∃ v, φ.eval S (Fin.cases v ρ) σ
  | _, _, .existsSet φ, ρ, σ => ∃ X, φ.eval S ρ (Fin.cases X σ)

abbrev Sentence (P : Type) := Formula P 0 0

def Models {P : Type} (S : TransitionSystem P) (φ : Sentence P) : Prop :=
  φ.eval S Fin.elim0 Fin.elim0

end Lax369799.MonadicSecondOrder
end

-- Lax369799.UnrestrictedTransitionSystems
section
namespace Lax369799.UnrestrictedTransitionSystems
end Lax369799.UnrestrictedTransitionSystems

namespace Lax369799.UnrestrictedTransitionSystems.TransitionSystem
end Lax369799.UnrestrictedTransitionSystems.TransitionSystem
end

-- Lax369799.UnrestrictedLogic
section
namespace Lax369799.UnrestrictedLogic.msoEval
end Lax369799.UnrestrictedLogic.msoEval

namespace Lax369799.UnrestrictedLogic.muEval
end Lax369799.UnrestrictedLogic.muEval

namespace Lax369799.UnrestrictedLogic

open UnrestrictedTransitionSystems

def conjunction {P : Type} {m n : ℕ}
    (φ ψ : MonadicSecondOrder.Formula P m n) : MonadicSecondOrder.Formula P m n :=
  .neg (.disj (.neg φ) (.neg ψ))

def implication {P : Type} {m n : ℕ}
    (φ ψ : MonadicSecondOrder.Formula P m n) : MonadicSecondOrder.Formula P m n :=
  .disj (.neg φ) ψ

def allVertex {P : Type} {m n : ℕ}
    (φ : MonadicSecondOrder.Formula P (m + 1) n) : MonadicSecondOrder.Formula P m n :=
  .neg (.existsVertex (.neg φ))

def allSet {P : Type} {m n : ℕ}
    (φ : MonadicSecondOrder.Formula P m (n + 1)) : MonadicSecondOrder.Formula P m n :=
  .neg (.existsSet (.neg φ))

/-- Translate satisfaction at a designated first-order variable. -/
def translate {P : Type} : {n : ℕ} → ModalMuCalculus.Formula P n →
    {m : ℕ} → Fin m → MonadicSecondOrder.Formula P m n
  | _, .top, _, x => .equal x x
  | _, .bot, _, x => .neg (.equal x x)
  | _, .proposition p, _, x => .proposition p x
  | _, .negProposition p, _, x => .neg (.proposition p x)
  | _, .variable i, _, x => .member x i
  | _, .conj φ ψ, _, x => conjunction (translate φ x) (translate ψ x)
  | _, .disj φ ψ, _, x => .disj (translate φ x) (translate ψ x)
  | _, .diamond φ, _, x => .existsVertex (conjunction (.edge x.succ 0) (translate φ 0))
  | _, .box φ, _, x => allVertex (implication (.edge x.succ 0) (translate φ 0))
  | _, .mu φ, _, x => allSet (implication
      (allVertex (implication (translate φ 0) (.member 0 0))) (.member x 0))
  | _, .nu φ, _, x => .existsSet (conjunction (.member x 0)
      (allVertex (implication (.member 0 0) (translate φ 0))))

def sentence {P : Type} (φ : ModalMuCalculus.Sentence P) : MonadicSecondOrder.Sentence P :=
  .existsVertex (conjunction (.initial 0) (translate φ 0))

end Lax369799.UnrestrictedLogic
end

-- Lax369799.FiniteModelChecking
section
namespace Lax369799.FiniteModelChecking

abbrev Graph (P : Type) (k : ℕ) :=
  Fin (k+1) × (Fin (k+1) → Fin (k+1) → Bool) × (Fin (k+1) → P → Bool)

def msoCheck {P : Type} {k : ℕ} (G : Graph P k) :
    {m n : ℕ} → MonadicSecondOrder.Formula P m n → (Fin m → Fin (k+1)) →
      (Fin n → Fin (k+1) → Bool) → Bool
  | _, _, .equal x y, ρ, _ => decide (ρ x = ρ y)
  | _, _, .initial x, ρ, _ => decide (ρ x = G.1)
  | _, _, .proposition p x, ρ, _ => G.2.2 (ρ x) p
  | _, _, .edge x y, ρ, _ => G.2.1 (ρ x) (ρ y)
  | _, _, .member x X, ρ, σ => σ X (ρ x)
  | _, _, .neg φ, ρ, σ => !(msoCheck G φ ρ σ)
  | _, _, .disj φ ψ, ρ, σ => msoCheck G φ ρ σ || msoCheck G ψ ρ σ
  | _, _, .existsVertex φ, ρ, σ => decide (∃ v,msoCheck G φ (Fin.cases v ρ) σ = true)
  | _, _, .existsSet φ, ρ, σ => decide (∃ X : Fin (k+1) → Bool,msoCheck G φ ρ (Fin.cases X σ) = true)

def muCheck {P : Type} {k : ℕ} (G : Graph P k) :
    {n : ℕ} → ModalMuCalculus.Formula P n → (Fin n → Fin (k+1) → Bool) → Fin (k+1) → Bool
  | _, .top, _, _ => true
  | _, .bot, _, _ => false
  | _, .proposition p, _, v => G.2.2 v p
  | _, .negProposition p, _, v => !(G.2.2 v p)
  | _, .variable i, ρ, v => ρ i v
  | _, .conj φ ψ, ρ, v => muCheck G φ ρ v && muCheck G ψ ρ v
  | _, .disj φ ψ, ρ, v => muCheck G φ ρ v || muCheck G ψ ρ v
  | _, .diamond φ, ρ, v => decide (∃ w,G.2.1 v w = true ∧ muCheck G φ ρ w = true)
  | _, .box φ, ρ, v => decide (∀ w,G.2.1 v w = true → muCheck G φ ρ w = true)
  | _, .mu φ, ρ, v => decide (∀ X : Fin (k+1) → Bool,
      (∀ w,muCheck G φ (Fin.cases X ρ) w = true → X w = true) → X v = true)
  | _, .nu φ, ρ, v => decide (∃ X : Fin (k+1) → Bool,
      X v = true ∧ ∀ w,X w = true → muCheck G φ (Fin.cases X ρ) w = true)

def mso {P : Type} {k : ℕ} (G : Graph P k) (φ : MonadicSecondOrder.Sentence P) : Bool :=
  msoCheck G φ Fin.elim0 Fin.elim0

def mu {P : Type} {k : ℕ} (G : Graph P k) (φ : ModalMuCalculus.Sentence P) : Bool :=
  muCheck G φ Fin.elim0 G.1

end Lax369799.FiniteModelChecking
end

-- Lax369799.FiniteTesting
section
namespace Lax369799.FiniteTesting

open FiniteModelChecking

def valid {P : Type} {k : ℕ} (G : Graph P k) : Bool :=
  decide (∀ X : Fin (k+1) → Bool,X G.1 = true →
    (∀ v w,X v = true → G.2.1 v w = true → X w = true) → ∀ v,X v = true)

def agree {P : Type} {k : ℕ} (G : Graph P k) (φ : MonadicSecondOrder.Sentence P)
    (ψ : ModalMuCalculus.Sentence P) : Bool :=
  if valid G then (mso G φ == mu G ψ) else true

def test {P : Type} [Fintype P] [Encodable P] [DecidableEq P] (K : ℕ)
    (φ : MonadicSecondOrder.Sentence P) (ψ : ModalMuCalculus.Sentence P) : Bool :=
  (List.range K).all (fun k => (FiniteModalData.elements (Graph P k)).all (fun G => agree G φ ψ))

open TransitionSystems

end Lax369799.FiniteTesting
end

-- Lax369799.ModalSmallModels
section
namespace Lax369799.ModalSmallModels
end Lax369799.ModalSmallModels
end

-- Lax369799.FinitePresentations
section
namespace Lax369799.FinitePresentations
end Lax369799.FinitePresentations

namespace Lax369799.FinitePresentations.FiniteSystem
end Lax369799.FinitePresentations.FiniteSystem

namespace Lax369799.FinitePresentations.PresentationIso
end Lax369799.FinitePresentations.PresentationIso

namespace Lax369799.FinitePresentations.sumPresentation
end Lax369799.FinitePresentations.sumPresentation
end

-- Lax369799.Resolutions
section
namespace Lax369799.Resolutions
end Lax369799.Resolutions

namespace Lax369799.Resolutions.FlattenResolution
end Lax369799.Resolutions.FlattenResolution
end

-- Lax369799.FlatteningTheorems
section
namespace Lax369799.FlatteningTheorems
end Lax369799.FlatteningTheorems
end

-- Lax369799.Renaming
section
namespace Lax369799.Renaming
end Lax369799.Renaming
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

namespace Lax369799.SupportedAlgebras.Algebra
end Lax369799.SupportedAlgebras.Algebra
end

-- Lax369799.BisimAutomatonTheorem
section
namespace Lax369799.BisimAutomatonTheorem
end Lax369799.BisimAutomatonTheorem
end

-- Lax369799.FiniteContexts
section
namespace Lax369799.FiniteContexts
end Lax369799.FiniteContexts

namespace Lax369799.FiniteContexts.Context
end Lax369799.FiniteContexts.Context

namespace Lax369799.FiniteContexts.substitution
end Lax369799.FiniteContexts.substitution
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

namespace Lax369799.FiniteSyntacticAlgebra.Algebra
end Lax369799.FiniteSyntacticAlgebra.Algebra
end

-- Lax369799.SetAlgebras
section
namespace Lax369799.SetAlgebras
end Lax369799.SetAlgebras

namespace Lax369799.SetAlgebras.SetAlgebra
end Lax369799.SetAlgebras.SetAlgebra

namespace Lax369799.SetAlgebras.SetAlgebraMorphism
end Lax369799.SetAlgebras.SetAlgebraMorphism
end

-- Lax369799.SyntacticOrder
section
namespace Lax369799.SyntacticOrder
end Lax369799.SyntacticOrder

namespace Lax369799.SyntacticOrder.SyntacticAlgebra
end Lax369799.SyntacticOrder.SyntacticAlgebra
end

-- Lax369799.FiniteAcceptance
section
namespace Lax369799.FiniteAcceptance
end Lax369799.FiniteAcceptance
end

-- Lax369799.MSORecognition
section
namespace Lax369799.MSORecognition
end Lax369799.MSORecognition
end

-- Lax369799.SetLogic
section
namespace Lax369799.SetLogic.Formula.eval
end Lax369799.SetLogic.Formula.eval

namespace Lax369799.SetLogic

open TransitionSystems

inductive Formula (P : Type) : Type → Type 1
  | subset {X} : X → X → Formula P X
  | initial {X} : X → Formula P X
  | proposition {X} : P → X → Formula P X
  | edge {X} : X → X → Formula P X
  | neg {X} : Formula P X → Formula P X
  | disj {X} : Formula P X → Formula P X → Formula P X
  | existsSet {X} : Formula P (Option X) → Formula P X

def Formula.conj {P X : Type} (φ ψ : Formula P X) : Formula P X :=
  .neg (.disj (.neg φ) (.neg ψ))

def Formula.empty {P X : Type} (x : X) : Formula P X :=
  .neg (.existsSet (.neg (.subset (.some x) .none)))

def Formula.singleton {P X : Type} (x : X) : Formula P X :=
  .conj (.neg (.empty x)) (.neg (.existsSet
    (.conj (.subset .none (.some x))
      (.conj (.neg (.empty .none)) (.neg (.subset (.some x) .none))))))

end Lax369799.SetLogic
end

-- Lax369799.SetLogicTranslation
section
namespace Lax369799.SetLogicTranslation

open TransitionSystems

def translate {P : Type} : {m n : ℕ} → MonadicSecondOrder.Formula P m n →
    {X : Type} → (Fin m → X) → (Fin n → X) → SetLogic.Formula P X
  | _, _, .equal x y, _, xv, _ => (SetLogic.Formula.subset (xv x) (xv y)).conj (.subset (xv y) (xv x))
  | _, _, .initial x, _, xv, _ => .initial (xv x)
  | _, _, .proposition p x, _, xv, _ => .proposition p (xv x)
  | _, _, .edge x y, _, xv, _ => .edge (xv x) (xv y)
  | _, _, .member x Y, _, xv, sv => .subset (xv x) (sv Y)
  | _, _, .neg φ, _, xv, sv => .neg (translate φ xv sv)
  | _, _, .disj φ ψ, _, xv, sv => .disj (translate φ xv sv) (translate ψ xv sv)
  | _, _, .existsVertex φ, _, xv, sv => .existsSet
      ((SetLogic.Formula.singleton .none).conj (translate φ (Fin.cases .none (fun i => .some (xv i))) (fun i => .some (sv i))))
  | _, _, .existsSet φ, _, xv, sv => .existsSet
      (translate φ (fun i => .some (xv i)) (Fin.cases .none (fun i => .some (sv i))))

end Lax369799.SetLogicTranslation
end

-- Lax369799.QuantitativeRecognition
section
namespace Lax369799.QuantitativeRecognition

open RankedSystems Algebras SetLogic

def logicBound {P : Type} : {X : Type} → Formula P X → ℕ → ℕ
  | _, .subset _ _, k => 2 ^ (4*(k+1))
  | _, .initial _, k => 2 ^ (4*(k+1))
  | _, .proposition _ _, k => 2 ^ (4*(k+1))
  | _, .edge _ _, k => 2 ^ (4*(k+1))
  | _, .neg φ, k => logicBound φ k
  | _, .disj φ ψ, k => logicBound φ k * logicBound ψ k
  | _, .existsSet φ, k => 2 ^ logicBound φ k

def msoBound {P : Type} (φ : MonadicSecondOrder.Sentence P) : ℕ → ℕ :=
  logicBound (SetLogicTranslation.translate φ (X := Empty) Fin.elim0 Fin.elim0)

end Lax369799.QuantitativeRecognition
end

-- Lax369799.QuantitativeProfiles
section
namespace Lax369799.QuantitativeProfiles

def entryBound (f : ℕ → ℕ) (bound n : ℕ) : ℕ :=
  ∑ k ∈ Finset.range (n*bound+1),f k*n^k

def quotientBound (f : ℕ → ℕ) (n : ℕ) : ℕ :=
  2 ^ (2*entryBound f (f 1+1) n)

open RankedSystems Algebras QuantitativeRecognition

end Lax369799.QuantitativeProfiles
end

-- Lax369799.OmegaDeterminization
section
namespace Lax369799.OmegaDeterminization
end Lax369799.OmegaDeterminization

namespace Lax369799.OmegaDeterminization.Buchi
end Lax369799.OmegaDeterminization.Buchi
end

-- Lax369799.InfiniteRamsey
section
namespace Lax369799
end Lax369799

namespace Lax369799.InfiniteRamsey
end Lax369799.InfiniteRamsey
end

-- Lax369799.WordFactorization
section
namespace Lax369799.WordFactorization
end Lax369799.WordFactorization
end

-- Lax369799.OmegaProducts
section
namespace Lax369799.OmegaProducts
end Lax369799.OmegaProducts
end

-- Lax369799.SemigroupFactorization
section
namespace Lax369799.SemigroupFactorization
end Lax369799.SemigroupFactorization
end

-- Lax369799.FiniteBranchWords
section
namespace Lax369799.FiniteBranchWords
end Lax369799.FiniteBranchWords

namespace Lax369799.FiniteBranchWords.chain
end Lax369799.FiniteBranchWords.chain

namespace Lax369799.FiniteBranchWords.machine
end Lax369799.FiniteBranchWords.machine
end

-- Lax369799.UnaryComposition
section
namespace Lax369799.UnaryComposition
end Lax369799.UnaryComposition
end

-- Lax369799.UnaryFactorization
section
namespace Lax369799.UnaryFactorization
end Lax369799.UnaryFactorization
end

-- Lax369799.AlgebraicOmegaWords
section
namespace Lax369799.AlgebraicOmegaWords
end Lax369799.AlgebraicOmegaWords
end

-- Lax369799.CombinedWordCondition
section
namespace Lax369799.CombinedWordCondition
end Lax369799.CombinedWordCondition
end

-- Lax369799.AlgebraicBranchCondition
section
namespace Lax369799.AlgebraicBranchCondition
end Lax369799.AlgebraicBranchCondition
end

-- Lax369799.QuantitativeDeterminization
section
namespace Lax369799.QuantitativeDeterminization

def safraBound (n : ℕ) : ℕ := (2^(n+1))^((n+2)^n)

def stateBound (n : ℕ) : ℕ := safraBound n * (safraBound n)^(safraBound n)

def priorityBound (n : ℕ) : ℕ := 2*safraBound n

open UnfoldAutomata OmegaDeterminization

end Lax369799.QuantitativeDeterminization
end

-- Lax369799.QuantitativeWordConditions
section
namespace Lax369799.QuantitativeWordConditions

def buchiBound (u : ℕ) : ℕ := 4*(u+1)^3

def stateBound (u z : ℕ) : ℕ :=
  QuantitativeDeterminization.stateBound (buchiBound u) * (z^z+z+1)

def priorityBound (u : ℕ) : ℕ :=
  QuantitativeDeterminization.priorityBound (buchiBound u)

open UnfoldAutomata

end Lax369799.QuantitativeWordConditions
end

-- Lax369799.QuantitativeAutomata
section
namespace Lax369799.QuantitativeAutomata

def unaryBound (f : ℕ → ℕ) := QuantitativeProfiles.quotientBound f 1

def nullaryBound (f : ℕ → ℕ) := QuantitativeProfiles.quotientBound f 0

def stateBound (f : ℕ → ℕ) :=
  QuantitativeWordConditions.stateBound (unaryBound f) (nullaryBound f)

def priorityBound (f : ℕ → ℕ) :=
  QuantitativeWordConditions.priorityBound (unaryBound f)

open TransitionEncoding UnfoldAutomata

end Lax369799.QuantitativeAutomata
end

-- Lax369799.QuantitativeFiniteTheorem
section
namespace Lax369799.QuantitativeFiniteTheorem

def modelBound {P : Type} (φ : MonadicSecondOrder.Sentence P) : ℕ :=
  QuantitativeAutomata.stateBound (QuantitativeRecognition.msoBound φ)

open TransitionEncoding TransitionSystems UnfoldAutomata ParityWinningRegions

open TransitionEncoding TransitionSystems UnfoldAutomata ParityWinningRegions

end Lax369799.QuantitativeFiniteTheorem
end

-- Lax369799.EffectiveFiniteTranslation
section
namespace Lax369799.EffectiveFiniteTranslation

open ModalMuCalculus

def candidates {P : Type} [Fintype P] [Encodable P] [DecidableEq P]
    (φ : MonadicSecondOrder.Sentence P) : List (Sentence P) :=
  let f := QuantitativeRecognition.msoBound φ
  (List.range (QuantitativeAutomata.unaryBound f+1)).flatMap (fun u =>
    (List.range (QuantitativeAutomata.nullaryBound f+1)).flatMap (fun z =>
      (List.range (QuantitativeAutomata.stateBound f+1)).flatMap (fun d =>
        (FiniteModalData.elements (FiniteModalData.Data P u z d (QuantitativeAutomata.priorityBound f))).map
          FiniteModalData.compile)))

def conjunction {P : Type} (φ ψ : MonadicSecondOrder.Sentence P) : MonadicSecondOrder.Sentence P :=
  .neg (.disj (.neg φ) (.neg ψ))

def difference {P : Type} (ψ χ : Sentence P) : MonadicSecondOrder.Sentence P :=
  .disj (conjunction (UnrestrictedLogic.sentence ψ) (.neg (UnrestrictedLogic.sentence χ)))
    (conjunction (.neg (UnrestrictedLogic.sentence ψ)) (UnrestrictedLogic.sentence χ))

def separationBound {P : Type} (cs : List (Sentence P)) : ℕ :=
  ((cs.product cs).map (fun e => QuantitativeFiniteTheorem.modelBound (difference e.1 e.2))).foldr max 0

def compile {P : Type} [Fintype P] [Encodable P] [DecidableEq P]
    (φ : MonadicSecondOrder.Sentence P) : Sentence P :=
  let cs := candidates φ
  (cs.find? (fun ψ => FiniteTesting.test (separationBound cs) φ ψ)).getD .bot

open TransitionSystems

end Lax369799.EffectiveFiniteTranslation
end

-- Lax369799.FiniteBisimulationTheorem
section
namespace Lax369799.FiniteBisimulationTheorem

open TransitionSystems

/-- A total executable translation, correct under the finite-invariance promise. -/
axiom effective_finite_bisimulation_invariant_mso {P : Type}
    [Fintype P] [Encodable P] [DecidableEq P]
    (φ : MonadicSecondOrder.Sentence P)
    (hφ : BisimulationInvariant {S | MonadicSecondOrder.Models S φ}) :
    ∀ S : TransitionSystem P, MonadicSecondOrder.Models S φ ↔
      ModalMuCalculus.Models S (EffectiveFiniteTranslation.compile φ)

end Lax369799.FiniteBisimulationTheorem
end
