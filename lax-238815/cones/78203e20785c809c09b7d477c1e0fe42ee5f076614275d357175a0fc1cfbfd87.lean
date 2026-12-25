-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Card
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Set.Card
import Mathlib.Data.Set.Lattice
import Mathlib.Logic.Function.Basic
import Mathlib.SetTheory.Cardinal.Finite

-- Lax238815.Syntax
section
namespace Lax238815.Syntax

/-- The two variables. -/
inductive Var
  | x
  | y
  deriving DecidableEq

/-- A term is a variable or a constant symbol. -/
inductive Term (κ : Type)
  | var (v : Var)
  | const (c : κ)

/-- The distinguished binary symbols: `le i` is the symbol `⪯ᵢ` of a linear
order and `succ i` is the symbol `Sᵢ` of its successor relation. -/
inductive OrdSym
  | le (i : ℕ)
  | succ (i : ℕ)

/-- An atom: an equality, a distinguished symbol applied to two terms, or a
predicate name applied to a list of terms, whose length is its arity. -/
inductive Atom (ν κ : Type)
  | eq (s t : Term κ)
  | ord (o : OrdSym) (s t : Term κ)
  | rel (P : ν) (ts : List (Term κ))

/-- The formulas of the two-variable fragment with counting quantifiers. -/
inductive Formula (ν κ : Type)
  | verum
  | atom (a : Atom ν κ)
  | neg (φ : Formula ν κ)
  | and (φ ψ : Formula ν κ)
  | or (φ ψ : Formula ν κ)
  | ex (v : Var) (φ : Formula ν κ)
  | all (v : Var) (φ : Formula ν κ)
  | exGe (n : ℕ) (v : Var) (φ : Formula ν κ)

variable {ν κ : Type}

/-- The variable `x` as a term. -/
def Term.x : Term κ := .var .x

/-- The variable `y` as a term. -/
def Term.y : Term κ := .var .y

namespace Formula

/-- `s = t`. -/
def eq (s t : Term κ) : Formula ν κ := .atom (.eq s t)

/-- The atoms that occur in a formula. -/
def atoms : Formula ν κ → Set (Atom ν κ)
  | .verum => ∅
  | .atom a => {a}
  | .neg φ => φ.atoms
  | .and φ ψ => φ.atoms ∪ ψ.atoms
  | .or φ ψ => φ.atoms ∪ ψ.atoms
  | .ex _ φ => φ.atoms
  | .all _ φ => φ.atoms
  | .exGe _ _ φ => φ.atoms

/-- A formula without quantifiers. -/
def QuantifierFree : Formula ν κ → Prop
  | .verum => True
  | .atom _ => True
  | .neg φ => φ.QuantifierFree
  | .and φ ψ => φ.QuantifierFree ∧ ψ.QuantifierFree
  | .or φ ψ => φ.QuantifierFree ∧ ψ.QuantifierFree
  | .ex _ _ => False
  | .all _ _ => False
  | .exGe _ _ _ => False

end Formula

end Lax238815.Syntax
end

-- Lax238815.Semantics
section
namespace Lax238815.Semantics

open Lax238815.Syntax

/-- A structure with domain `A`, over predicate names `ν` and constant symbols
`κ`. A predicate name applied to `n` terms is read at arity `n`, so `rel P`
takes the list of its arguments. -/
structure Struct (ν κ A : Type) where
  /-- The interpretation of the predicate names, at every arity. -/
  rel : ν → List A → Prop
  /-- The interpretation of the constant symbols. -/
  const : κ → A
  /-- The interpretation of the distinguished symbols `⪯ᵢ` and `Sᵢ`. -/
  ord : OrdSym → A → A → Prop

variable {ν κ A : Type}

namespace Struct

/-- The value of a term under an assignment. -/
def val (𝔄 : Struct ν κ A) (g : Var → A) : Term κ → A
  | .var v => g v
  | .const c => 𝔄.const c

/-- The truth of an atom under an assignment. -/
def HoldsAtom (𝔄 : Struct ν κ A) (g : Var → A) : Atom ν κ → Prop
  | .eq s t => 𝔄.val g s = 𝔄.val g t
  | .ord o s t => 𝔄.ord o (𝔄.val g s) (𝔄.val g t)
  | .rel P ts => 𝔄.rel P (ts.map (𝔄.val g))

/-- The satisfaction relation: `𝔄.Sat g φ` says that `φ` holds in `𝔄` under
the assignment `g`. -/
def Sat (𝔄 : Struct ν κ A) : (Var → A) → Formula ν κ → Prop
  | _, .verum => True
  | g, .atom a => 𝔄.HoldsAtom g a
  | g, .neg φ => ¬ 𝔄.Sat g φ
  | g, .and φ ψ => 𝔄.Sat g φ ∧ 𝔄.Sat g ψ
  | g, .or φ ψ => 𝔄.Sat g φ ∨ 𝔄.Sat g ψ
  | g, .ex v φ => ∃ a, 𝔄.Sat (Function.update g v a) φ
  | g, .all v φ => ∀ a, 𝔄.Sat (Function.update g v a) φ
  | g, .exGe n v φ =>
      ∃ s : Finset A, s.card = n ∧ ∀ a ∈ s, 𝔄.Sat (Function.update g v a) φ

/-- `𝔄 ⊨ φ`: the formula holds under every assignment. -/
def Models (𝔄 : Struct ν κ A) (φ : Formula ν κ) : Prop := ∀ g : Var → A, 𝔄.Sat g φ

end Struct

end Lax238815.Semantics
end

-- Lax238815.OrderedStructures
section
namespace Lax238815.OrderedStructures
end Lax238815.OrderedStructures
end

-- Lax238815.FaithfulSteps
section
namespace Lax238815.FaithfulSteps
end Lax238815.FaithfulSteps
end

-- Lax238815.QuantifierElimination
section
namespace Lax238815.QuantifierElimination

open Lax238815.Syntax Lax238815.Semantics Lax238815.OrderedStructures

open Lax238815.FaithfulSteps

variable {ν κ : Type}

/-- The variable other than `v`. -/
def other : Var → Var
  | .x => .y
  | .y => .x

end Lax238815.QuantifierElimination
end

-- Lax238815.ScottNormalForm
section
namespace Lax238815.ScottNormalForm
end Lax238815.ScottNormalForm
end

-- Lax238815.Regrouping
section
namespace Lax238815.Regrouping

open Lax238815.Syntax Lax238815.Semantics Lax238815.OrderedStructures

open Lax238815.ScottNormalForm Lax238815.FaithfulSteps Lax238815.QuantifierElimination

variable {ν κ μ : Type}

/-- A term with the two variables swapped. -/
def swapTerm : Term κ → Term κ
  | .var v => .var (other v)
  | .const c => .const c

/-- An atom with the two variables swapped. -/
def swapAtom : Atom μ κ → Atom μ κ
  | .eq s t => .eq (swapTerm s) (swapTerm t)
  | .ord o s t => .ord o (swapTerm s) (swapTerm t)
  | .rel P ts => .rel P (ts.map swapTerm)

/-- A formula with the two variables swapped. -/
def swap : Formula μ κ → Formula μ κ
  | .verum => .verum
  | .atom a => .atom (swapAtom a)
  | .neg φ => .neg (swap φ)
  | .and φ ψ => .and (swap φ) (swap ψ)
  | .or φ ψ => .or (swap φ) (swap ψ)
  | .ex v φ => .ex (other v) (swap φ)
  | .all v φ => .all (other v) (swap φ)
  | .exGe n v φ => .exGe n (other v) (swap φ)

/-- A term with `y` replaced by `x`. -/
def diagTerm : Term κ → Term κ
  | .var _ => .var .x
  | .const c => .const c

/-- An atom with `y` replaced by `x`. -/
def diagAtom : Atom μ κ → Atom μ κ
  | .eq s t => .eq (diagTerm s) (diagTerm t)
  | .ord o s t => .ord o (diagTerm s) (diagTerm t)
  | .rel P ts => .rel P (ts.map diagTerm)

/-- `η(x, x)`: a quantifier-free formula `η` with `y` replaced by `x`. A
quantified subformula is left as it is. -/
def diag : Formula μ κ → Formula μ κ
  | .verum => .verum
  | .atom a => .atom (diagAtom a)
  | .neg φ => .neg (diag φ)
  | .and φ ψ => .and (diag φ) (diag ψ)
  | .or φ ψ => .or (diag φ) (diag ψ)
  | .ex v φ => .ex v φ
  | .all v φ => .all v φ
  | .exGe n v φ => .exGe n v φ

/-- `χᵢ := ηᵢ(x, x) ∨ ηᵢ(x, y)`. -/
def distinct (η : Formula μ κ) : Formula μ κ := .or (diag η) η

/-- Over domains with at least two elements, `∀x∃y η` is equivalent to
`∀x∃y (x ≠ y ∧ (η(x, x) ∨ η(x, y)))`, for a quantifier-free `η`. -/
axiom two_elements {A : Type} [Finite A] (h2 : 2 ≤ Nat.card A) (𝔄 : Struct μ κ A)
    (η : Formula μ κ) (hη : η.QuantifierFree) :
    𝔄.Models (.all .x (.ex .y η)) ↔
      𝔄.Models (.all .x (.ex .y (.and (.neg (Formula.eq Term.x Term.y)) (distinct η))))

end Lax238815.Regrouping
end
