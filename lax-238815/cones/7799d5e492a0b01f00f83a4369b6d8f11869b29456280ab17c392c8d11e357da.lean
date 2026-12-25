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

namespace Formula

/-- `φ → ψ`. -/
def imp (φ ψ : Formula ν κ) : Formula ν κ := .or (.neg φ) ψ

/-- `P(t₁, …, tₙ)`. -/
def rel (P : ν) (ts : List (Term κ)) : Formula ν κ := .atom (.rel P ts)

end Formula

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

/-- The atom `P_θ(u)` for `θ = ∃v η`, where `u` is the variable other than
`v`. -/
def fresh (v : Var) (η : Formula (Name ν κ) κ) : Formula (Name ν κ) κ :=
  Formula.rel (Name.sub (.ex v η)) [Term.var (other v)]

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

/-- Renaming the variables `u, v` into `x, y`, where `u` is the variable other
than `v`. -/
def rename (v : Var) (ξ : Formula μ κ) : Formula μ κ :=
  match v with
  | .x => swap ξ
  | .y => ξ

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

/-- `ηᵢ`: the existential half `P_θ(u) → η` of a sentence set aside,
renamed. -/
def exHalf (p : Var × Formula (Name ν κ) κ) : Formula (Name ν κ) κ :=
  rename p.1 (Formula.imp (fresh p.1 p.2) p.2)

/-- The existential conjuncts of the result: `χᵢ` for every `ηᵢ`, and then
`⊤`. -/
def chis (l : List (Var × Formula (Name ν κ) κ)) : Fin (l.length + 1) → Formula (Name ν κ) κ :=
  fun i => if h : i.val < l.length then distinct (exHalf (l[i.val]'h)) else .verum

end Lax238815.Regrouping
end
