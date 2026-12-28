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

end Lax238815.QuantifierElimination
end
