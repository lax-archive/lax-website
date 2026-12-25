-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Card
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Set.Card
import Mathlib.Data.Set.Lattice
import Mathlib.Logic.Function.Basic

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

-- Lax238815.ArityReduction
section
namespace Lax238815.ArityReduction

open Lax238815.Syntax Lax238815.Semantics Lax238815.OrderedStructures

variable {ν κ : Type}

/-- A substitution applied to a term: constants are left alone. -/
def substTerm (ρ : Var → Term κ) : Term κ → Term κ
  | .var v => ρ v
  | .const c => .const c

/-- A substitution applied to an atom. -/
def substAtom (ρ : Var → Term κ) : Atom ν κ → Atom ν κ
  | .eq s t => .eq (substTerm ρ s) (substTerm ρ t)
  | .ord o s t => .ord o (substTerm ρ s) (substTerm ρ t)
  | .rel R ts => .rel R (ts.map (substTerm ρ))

end Lax238815.ArityReduction
end
