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

/-- The tokens of which the code of a formula consists. -/
inductive Token
  | verum
  | neg
  | and
  | or
  | ex
  | all
  | exGe
  | x
  | y
  | const
  | eq
  | le
  | succ
  | rel
  | zero
  | one
  | stop

/-- A number: its binary digits, the least significant one first, and the stop
token. -/
def numTokens (n : ℕ) : List Token :=
  (Nat.bits n).map (fun b => if b then Token.one else Token.zero) ++ [Token.stop]

/-- The token of a variable. -/
def varToken : Var → Token
  | .x => .x
  | .y => .y

/-- The tokens of a term. -/
def termTokens : Term ℕ → List Token
  | .var v => [varToken v]
  | .const c => Token.const :: numTokens c

/-- The tokens of a distinguished symbol. -/
def ordTokens : OrdSym → List Token
  | .le i => Token.le :: numTokens i
  | .succ i => Token.succ :: numTokens i

/-- The tokens of an atom. -/
def atomTokens : Atom ℕ ℕ → List Token
  | .eq s t => Token.eq :: (termTokens s ++ termTokens t)
  | .ord o s t => ordTokens o ++ (termTokens s ++ termTokens t)
  | .rel P ts => Token.rel :: (numTokens P ++ (ts.flatMap termTokens ++ [Token.stop]))

variable {ν κ : Type}

end Lax238815.SentenceCodes
end
