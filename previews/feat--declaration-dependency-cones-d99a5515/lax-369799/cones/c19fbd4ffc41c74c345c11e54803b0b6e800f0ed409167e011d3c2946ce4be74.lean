-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation
import Mathlib.Order.CompleteLattice.Basic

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

def value {P : Type} (b : Binder) (S : TransitionSystem P) {n m : ℕ}
    (φ : Fin n → Formula P (n + m)) (ρ : Fin m → Set S.Vertex) : Fin n → Set S.Vertex :=
  match b with
  | .least => sInf {X | ∀ i, (φ i).eval S (Fin.addCases X ρ) ⊆ X i}
  | .greatest => sSup {X | ∀ i, X i ⊆ (φ i).eval S (Fin.addCases X ρ)}

axiom solve_correct {P : Type} (b : Binder) (S : TransitionSystem P) {n m : ℕ}
    (φ : Fin n → Formula P (n + m)) (ρ : Fin m → Set S.Vertex) :
    (fun i => (solve b φ i).eval S ρ) = value b S φ ρ

end Lax369799.FiniteMuEquations
end
