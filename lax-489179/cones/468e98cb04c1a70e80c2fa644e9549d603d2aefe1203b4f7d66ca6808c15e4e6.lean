-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Int.Basic
import Mathlib.Data.List.Basic
import Mathlib.Data.Nat.Log
import Mathlib.SetTheory.Cardinal.Finite

-- Lax489179.IntegerEncoding
section
namespace Lax489179.IntegerEncoding

def encodeInt : ℤ → ℕ
  | .ofNat n => 2 * n
  | .negSucc n => 2 * n + 1

def decodeInt (n : ℕ) : ℤ :=
  if n % 2 = 0 then .ofNat (n / 2) else .negSucc (n / 2)

def encodeOption : Option ℤ → ℕ
  | none => 0
  | some z => encodeInt z + 1

def decodeOption : ℕ → Option ℤ
  | 0 => none
  | n + 1 => some (decodeInt n)

end Lax489179.IntegerEncoding
end

-- Lax489179.EncodingProperties
section
namespace Lax489179.EncodingProperties

open IntegerEncoding

axiom decode_encode_option (z : Option ℤ) : decodeOption (encodeOption z) = z

end Lax489179.EncodingProperties
end
