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

/-- `FO²[O]`: the sentences of `C²[O]` without counting quantifiers. -/
def FO2 (O : Set OrdSym) : Set (Formula ν κ) := {φ | φ ∈ C2 O ∧ φ.CountingFree}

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

-- Lax238815.QuantifierElimination
section
namespace Lax238815.QuantifierElimination

open Lax238815.Syntax Lax238815.Semantics Lax238815.OrderedStructures

open Lax238815.FaithfulSteps

/-- The names of the predicates of Step 4: the old names, and the name of the
fresh predicate `P_θ` for a formula `θ` over these names. -/
inductive Name (ν κ : Type)
  | old (P : ν)
  | sub (θ : Formula (Name ν κ) κ)

variable {ν κ : Type}

/-- The variable other than `v`. -/
def other : Var → Var
  | .x => .y
  | .y => .x

/-- An atom of the input over the names of Step 4: the old names are kept. -/
def oldAtom : Atom ν κ → Atom (Name ν κ) κ
  | .eq s t => .eq s t
  | .ord o s t => .ord o s t
  | .rel P ts => .rel (.old P) ts

/-- The input over the names of Step 4, with `∀` read as `¬∃¬`. -/
def start : Formula ν κ → Formula (Name ν κ) κ
  | .verum => .verum
  | .atom a => .atom (oldAtom a)
  | .neg φ => .neg (start φ)
  | .and φ ψ => .and (start φ) (start ψ)
  | .or φ ψ => .or (start φ) (start ψ)
  | .ex v φ => .ex v (start φ)
  | .all v φ => .neg (.ex v (.neg (start φ)))
  | .exGe n v φ => .exGe n v (start φ)

/-- The atom `P_θ(u)` for `θ = ∃v η`, where `u` is the variable other than
`v`. -/
def fresh (v : Var) (η : Formula (Name ν κ) κ) : Formula (Name ν κ) κ :=
  Formula.rel (Name.sub (.ex v η)) [Term.var (other v)]

/-- `Replace θ π ψ ψ'`: the formula `ψ'` is `ψ` with one occurrence of the
subformula `θ` replaced by `π`. Occurrences below `∀` and `∃^{≥ n}` are left out:
the formulas obtained from an `FO²`-sentence have no such quantifiers. -/
inductive Replace (θ π : Formula (Name ν κ) κ) :
    Formula (Name ν κ) κ → Formula (Name ν κ) κ → Prop
  | here : Replace θ π θ π
  | neg (ψ ψ' : Formula (Name ν κ) κ) (h : Replace θ π ψ ψ') :
      Replace θ π (.neg ψ) (.neg ψ')
  | andLeft (ψ ψ' ξ : Formula (Name ν κ) κ) (h : Replace θ π ψ ψ') :
      Replace θ π (.and ψ ξ) (.and ψ' ξ)
  | andRight (ψ ψ' ξ : Formula (Name ν κ) κ) (h : Replace θ π ψ ψ') :
      Replace θ π (.and ξ ψ) (.and ξ ψ')
  | orLeft (ψ ψ' ξ : Formula (Name ν κ) κ) (h : Replace θ π ψ ψ') :
      Replace θ π (.or ψ ξ) (.or ψ' ξ)
  | orRight (ψ ψ' ξ : Formula (Name ν κ) κ) (h : Replace θ π ψ ψ') :
      Replace θ π (.or ξ ψ) (.or ξ ψ')
  | ex (w : Var) (ψ ψ' : Formula (Name ν κ) κ) (h : Replace θ π ψ ψ') :
      Replace θ π (.ex w ψ) (.ex w ψ')

/-- `Run ψ φ₀ l`: starting from `ψ`, the replacements of subformulas
`θ = ∃v η` with `η` quantifier-free by `P_θ(u)` end in the quantifier-free
formula `φ₀`, and `l` lists the pairs `v, η` in the order of the
replacements. -/
inductive Run : Formula (Name ν κ) κ → Formula (Name ν κ) κ →
    List (Var × Formula (Name ν κ) κ) → Prop
  | done (ψ : Formula (Name ν κ) κ) (h : ψ.QuantifierFree) : Run ψ ψ []
  | step (ψ ψ' φ₀ : Formula (Name ν κ) κ) (v : Var) (η : Formula (Name ν κ) κ)
      (l : List (Var × Formula (Name ν κ) κ)) (hη : η.QuantifierFree)
      (hrep : Replace (.ex v η) (fresh v η) ψ ψ') (hrun : Run ψ' φ₀ l) :
      Run ψ φ₀ ((v, η) :: l)

/-- This turns `φ` into a quantifier-free formula `φ₀`: the replacements can
be carried out until no quantifier is left. -/
axiom turns_into_quantifier_free (O : Set OrdSym) (φ : Formula ν κ)
    (hφ : φ ∈ (FO2 O : Set (Formula ν κ))) (hub : φ.UnaryBinary) :
    ∃ (φ₀ : Formula (Name ν κ) κ) (l : List (Var × Formula (Name ν κ) κ)),
      Run (start φ) φ₀ l

end Lax238815.QuantifierElimination
end
