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

end Lax238815.QuantifierElimination
end
