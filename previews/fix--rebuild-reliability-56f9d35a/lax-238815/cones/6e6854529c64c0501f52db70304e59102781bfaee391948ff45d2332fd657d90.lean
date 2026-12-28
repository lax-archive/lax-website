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

-- Lax238815.EqualConstants
section
namespace Lax238815.EqualConstants

open Lax238815.Syntax Lax238815.Semantics Lax238815.OrderedStructures

open Lax238815.FaithfulSteps

variable {ν κ : Type}

/-- A term with every constant `c` replaced by `r c`. -/
def renTerm (r : κ → κ) : Term κ → Term κ
  | .var v => .var v
  | .const c => .const (r c)

/-- An atom with every constant `c` replaced by `r c`. -/
def renAtom (r : κ → κ) : Atom ν κ → Atom ν κ
  | .eq s t => .eq (renTerm r s) (renTerm r t)
  | .ord o s t => .ord o (renTerm r s) (renTerm r t)
  | .rel P ts => .rel P (ts.map (renTerm r))

/-- The output of Step 1 for the guess `r`: the formula with every constant
`c` replaced by its representative `r c`. -/
def ren (r : κ → κ) : Formula ν κ → Formula ν κ
  | .verum => .verum
  | .atom a => .atom (renAtom r a)
  | .neg φ => .neg (ren r φ)
  | .and φ ψ => .and (ren r φ) (ren r ψ)
  | .or φ ψ => .or (ren r φ) (ren r ψ)
  | .ex v φ => .ex v (ren r φ)
  | .all v φ => .all v (ren r φ)
  | .exGe n v φ => .exGe n v (ren r φ)

end Lax238815.EqualConstants
end
