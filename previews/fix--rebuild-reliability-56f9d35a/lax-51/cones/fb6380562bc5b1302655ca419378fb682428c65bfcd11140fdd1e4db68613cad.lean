-- Lax dependency cone
-- Lean: v4.30.0
-- Mathlib: c5ea00351c28e24afc9f0f84379aa41082b1188f

import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.List.Basic
import Mathlib.Data.Nat.Bits
import Mathlib.Tactic.DeriveFintype

-- Lax13.Ram
section
namespace Lax13.Ram
end Lax13.Ram
end

-- Lax51.BinaryWordEncoding
section
namespace Lax51.BinaryWordEncoding
end Lax51.BinaryWordEncoding
end

-- Lax51.RamPolytime
section
namespace Lax51.RamPolytime

open Lax13.Ram

open Lax51.BinaryWordEncoding

/-- Every entry of `x` is representable by a word of `w` bits. -/
def FitsInWords (w : ℕ) (x : List ℕ) : Prop :=
  ∀ a ∈ x, a < 2 ^ w

end Lax51.RamPolytime
end
