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

end Lax238815.ConstantElimination
end
