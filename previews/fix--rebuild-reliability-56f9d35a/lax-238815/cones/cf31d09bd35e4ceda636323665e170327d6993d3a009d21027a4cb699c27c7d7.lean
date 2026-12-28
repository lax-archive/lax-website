-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Set.Card
import Mathlib.Data.Set.Lattice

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

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime
end Lax434930.PolynomialTime
end

-- Lax238815.SentenceCodes
section
namespace Lax238815.SentenceCodes

open Lax434930.PolynomialTime Lax238815.Syntax

variable {ν κ : Type}

/-- A term with its constants numbered by `g`. -/
def numberTerm (g : κ → ℕ) : Term κ → Term ℕ
  | .var v => .var v
  | .const c => .const (g c)

/-- An atom with its predicate names numbered by `f` and its constants by
`g`. -/
def numberAtom (f : ν → ℕ) (g : κ → ℕ) : Atom ν κ → Atom ℕ ℕ
  | .eq s t => .eq (numberTerm g s) (numberTerm g t)
  | .ord o s t => .ord o (numberTerm g s) (numberTerm g t)
  | .rel P ts => .rel (f P) (ts.map (numberTerm g))

end Lax238815.SentenceCodes
end
