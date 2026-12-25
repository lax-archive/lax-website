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

end Lax238815.SentenceCodes
end
