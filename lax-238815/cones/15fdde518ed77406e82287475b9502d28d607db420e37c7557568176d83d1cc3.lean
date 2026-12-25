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

/-- The variables of a term. -/
def Term.vars : Term κ → Set Var
  | .var v => {v}
  | .const _ => ∅

/-- The constants of a term. -/
def Term.consts : Term κ → Set κ
  | .var _ => ∅
  | .const c => {c}

/-- The terms of an atom, in order. -/
def Atom.terms : Atom ν κ → List (Term κ)
  | .eq s t => [s, t]
  | .ord _ s t => [s, t]
  | .rel _ ts => ts

/-- The variables that occur in an atom. -/
def Atom.vars (a : Atom ν κ) : Set Var := {v | ∃ t ∈ a.terms, v ∈ t.vars}

/-- The constants that occur in an atom. -/
def Atom.consts (a : Atom ν κ) : Set κ := {c | ∃ t ∈ a.terms, c ∈ t.consts}

namespace Formula

/-- `φ → ψ`. -/
def imp (φ ψ : Formula ν κ) : Formula ν κ := .or (.neg φ) ψ

/-- `s = t`. -/
def eq (s t : Term κ) : Formula ν κ := .atom (.eq s t)

/-- `P(t₁, …, tₙ)`. -/
def rel (P : ν) (ts : List (Term κ)) : Formula ν κ := .atom (.rel P ts)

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

/-- The free variables of a formula. -/
def freeVars : Formula ν κ → Set Var
  | .verum => ∅
  | .atom a => a.vars
  | .neg φ => φ.freeVars
  | .and φ ψ => φ.freeVars ∪ ψ.freeVars
  | .or φ ψ => φ.freeVars ∪ ψ.freeVars
  | .ex v φ => φ.freeVars \ {v}
  | .all v φ => φ.freeVars \ {v}
  | .exGe _ v φ => φ.freeVars \ {v}

/-- A sentence is a formula without free variables. -/
def IsSentence (φ : Formula ν κ) : Prop := φ.freeVars = ∅

/-- A formula without counting quantifiers: a formula of `FO²`. -/
def CountingFree : Formula ν κ → Prop
  | .verum => True
  | .atom _ => True
  | .neg φ => φ.CountingFree
  | .and φ ψ => φ.CountingFree ∧ ψ.CountingFree
  | .or φ ψ => φ.CountingFree ∧ ψ.CountingFree
  | .ex _ φ => φ.CountingFree
  | .all _ φ => φ.CountingFree
  | .exGe _ _ _ => False

/-- The predicate symbols of a formula: the names that occur in it, each with
the arity it is used with. -/
def preds (φ : Formula ν κ) : Set (ν × ℕ) := {p | ∃ ts, Atom.rel p.1 ts ∈ φ.atoms ∧ ts.length = p.2}

/-- The constant symbols of a formula. -/
def consts (φ : Formula ν κ) : Set κ := {c | ∃ a ∈ φ.atoms, c ∈ a.consts}

/-- The distinguished symbols of a formula. -/
def ordSyms (φ : Formula ν κ) : Set OrdSym := {o | ∃ s t, Atom.ord o s t ∈ φ.atoms}

/-- The formula has no constants, and its predicates have arity `1` or `2`. -/
def UnaryBinary (φ : Formula ν κ) : Prop :=
  φ.consts = ∅ ∧ ∀ p ∈ φ.preds, p.2 = 1 ∨ p.2 = 2

end Formula

/-- `C²[O]`: the sentences of the two-variable fragment with counting
quantifiers whose distinguished symbols are in `O`. -/
def C2 (O : Set OrdSym) : Set (Formula ν κ) := {φ | φ.IsSentence ∧ φ.ordSyms ⊆ O}

end Lax238815.Syntax
end

-- Lax238815.Semantics
section
namespace Lax238815.Semantics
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

-- Lax238815.EqualConstants
section
namespace Lax238815.EqualConstants
end Lax238815.EqualConstants
end

-- Lax238815.ConstantElimination
section
namespace Lax238815.ConstantElimination

open Lax238815.Syntax Lax238815.Semantics Lax238815.OrderedStructures

open Lax238815.FaithfulSteps Lax238815.EqualConstants

variable {ν κ : Type}

/-- A term with the constant `c` replaced by the variable `u`. -/
def replTerm [DecidableEq κ] (c : κ) (u : Var) : Term κ → Term κ
  | .var v => .var v
  | .const d => if d = c then .var u else .const d

/-- `γ'`: the atom `γ` with the constant `c` replaced by the variable `u`. -/
def replAtom [DecidableEq κ] (c : κ) (u : Var) : Atom ν κ → Atom ν κ
  | .eq s t => .eq (replTerm c u s) (replTerm c u t)
  | .ord o s t => .ord o (replTerm c u s) (replTerm c u t)
  | .rel P ts => .rel P (ts.map (replTerm c u))

/-- An atom of the input in the output: the old names are kept. -/
def oldAtom : Atom ν κ → Atom (ν ⊕ κ) κ
  | .eq s t => .eq s t
  | .ord o s t => .ord o s t
  | .rel P ts => .rel (Sum.inl P) ts

/-- The atom `P_c(u)` of the fresh unary predicate `P_c`. -/
def mark (c : κ) (u : Var) : Formula (ν ⊕ κ) κ :=
  Formula.rel (Sum.inr c) [Term.var u]

/-- `ElimAtom γ ψ`: the formula `ψ` is obtained from the atom `γ` by
replacing, as long as the atom at hand contains a constant `c`, this atom by
`∃u (P_c(u) ∧ γ')`, where `u` does not occur in it. -/
inductive ElimAtom [DecidableEq κ] : Atom ν κ → Formula (ν ⊕ κ) κ → Prop
  | done (γ : Atom ν κ) (h : γ.consts = ∅) : ElimAtom γ (.atom (oldAtom γ))
  | step (γ : Atom ν κ) (c : κ) (u : Var) (ψ : Formula (ν ⊕ κ) κ)
      (hc : c ∈ γ.consts) (hu : u ∉ γ.vars) (h : ElimAtom (replAtom c u γ) ψ) :
      ElimAtom γ (.ex u (.and (mark c u) ψ))

/-- `Elim φ φ'`: the formula `φ'` is obtained from `φ` by eliminating the
constants from every atom. -/
inductive Elim [DecidableEq κ] : Formula ν κ → Formula (ν ⊕ κ) κ → Prop
  | verum : Elim .verum .verum
  | atom (γ : Atom ν κ) (ψ : Formula (ν ⊕ κ) κ) (h : ElimAtom γ ψ) : Elim (.atom γ) ψ
  | neg (φ : Formula ν κ) (φ' : Formula (ν ⊕ κ) κ) (h : Elim φ φ') : Elim (.neg φ) (.neg φ')
  | and (φ ψ : Formula ν κ) (φ' ψ' : Formula (ν ⊕ κ) κ) (h₁ : Elim φ φ') (h₂ : Elim ψ ψ') :
      Elim (.and φ ψ) (.and φ' ψ')
  | or (φ ψ : Formula ν κ) (φ' ψ' : Formula (ν ⊕ κ) κ) (h₁ : Elim φ φ') (h₂ : Elim ψ ψ') :
      Elim (.or φ ψ) (.or φ' ψ')
  | ex (v : Var) (φ : Formula ν κ) (φ' : Formula (ν ⊕ κ) κ) (h : Elim φ φ') :
      Elim (.ex v φ) (.ex v φ')
  | all (v : Var) (φ : Formula ν κ) (φ' : Formula (ν ⊕ κ) κ) (h : Elim φ φ') :
      Elim (.all v φ) (.all v φ')
  | exGe (n : ℕ) (v : Var) (φ : Formula ν κ) (φ' : Formula (ν ⊕ κ) κ) (h : Elim φ φ') :
      Elim (.exGe n v φ) (.exGe n v φ')

/-- The conjunct `∃x P_c(x)`. -/
def someMark (c : κ) : Formula (ν ⊕ κ) κ := .ex .x (mark c .x)

/-- The conjunct `∀x∀y (P_c(x) ∧ P_c(y) → x = y)`. -/
def oneMark (c : κ) : Formula (ν ⊕ κ) κ :=
  .all .x (.all .y (Formula.imp (.and (mark c .x) (mark c .y)) (Formula.eq Term.x Term.y)))

/-- The conjunct `∀x ¬(P_c(x) ∧ P_d(x))`. -/
def apartMarks (c d : κ) : Formula (ν ⊕ κ) κ :=
  .all .x (.neg (.and (mark c .x) (mark d .x)))

/-- The conjuncts added at the end of Step 3 for the constants of `φ`. -/
def Added (φ : Formula ν κ) : Set (Formula (ν ⊕ κ) κ) :=
  {σ | (∃ c ∈ φ.consts, σ = someMark c ∨ σ = oneMark c) ∨
    ∃ c ∈ φ.consts, ∃ d ∈ φ.consts, c ≠ d ∧ σ = apartMarks c d}

end Lax238815.ConstantElimination
end

-- Lax238815.QuantifierElimination
section
namespace Lax238815.QuantifierElimination

open Lax238815.Syntax Lax238815.Semantics Lax238815.OrderedStructures

open Lax238815.FaithfulSteps

/-- We are left with sentences without constants whose predicates have arity
`1` or `2`: this holds for every conjunct of the output of Step 3, which is
also free of counting quantifiers if the input is. -/
axiom left_with {ν κ : Type} [DecidableEq κ] (O : Set OrdSym) (φ : Formula ν κ)
    (hφ : φ ∈ (C2 O : Set (Formula ν κ))) (har : ∀ p ∈ φ.preds, p.2 = 1 ∨ p.2 = 2)
    (φ' : Formula (ν ⊕ κ) κ) (helim : ConstantElimination.Elim φ φ')
    (σ : Formula (ν ⊕ κ) κ) (hσ : σ = φ' ∨ σ ∈ ConstantElimination.Added φ) :
    σ ∈ (C2 O : Set (Formula (ν ⊕ κ) κ)) ∧ σ.UnaryBinary ∧
      (φ.CountingFree → σ.CountingFree)

variable {ν κ : Type}

end Lax238815.QuantifierElimination
end
