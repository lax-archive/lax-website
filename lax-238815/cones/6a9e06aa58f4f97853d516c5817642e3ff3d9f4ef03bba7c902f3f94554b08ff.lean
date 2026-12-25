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
end Lax238815.Syntax
end

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime

/-- A finite binary string. -/
abbrev Word := List Bool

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

/-- The number of a token. -/
def Token.index : Token → ℕ
  | .verum => 0
  | .neg => 1
  | .and => 2
  | .or => 3
  | .ex => 4
  | .all => 5
  | .exGe => 6
  | .x => 7
  | .y => 8
  | .const => 9
  | .eq => 10
  | .le => 11
  | .succ => 12
  | .rel => 13
  | .zero => 14
  | .one => 15
  | .stop => 16

/-- A token as five bits: its number in binary, most significant bit first. -/
def Token.bits (t : Token) : Word := [4, 3, 2, 1, 0].map fun i => t.index.testBit i

variable {ν κ : Type}

end Lax238815.SentenceCodes
end
