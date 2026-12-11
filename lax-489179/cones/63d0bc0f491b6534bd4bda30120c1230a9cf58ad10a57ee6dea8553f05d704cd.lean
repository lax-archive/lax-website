-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Int.Basic
import Mathlib.Data.List.Basic
import Mathlib.Data.List.FinRange
import Mathlib.Data.Nat.Log
import Mathlib.SetTheory.Cardinal.Finite

-- Lax489179.IntegerEncoding
section
namespace Lax489179.IntegerEncoding

def encodeInt : ℤ → ℕ
  | .ofNat n => 2 * n
  | .negSucc n => 2 * n + 1

def encodeOption : Option ℤ → ℕ
  | none => 0
  | some z => encodeInt z + 1

end Lax489179.IntegerEncoding
end

-- Lax489179.WeightedAPSP
section
namespace Lax489179.WeightedAPSP

def encodeMatrix (n : ℕ) (matrix : Fin n → Fin n → Option ℤ) : List ℕ :=
  (List.finRange n).flatMap fun i =>
    (List.finRange n).map fun j => IntegerEncoding.encodeOption (matrix i j)

end Lax489179.WeightedAPSP
end

-- Lax489179.DistanceProperties
section
namespace Lax489179.DistanceProperties

open WeightedAPSP

axiom matrix_length (n : ℕ) (matrix : Fin n → Fin n → Option ℤ) :
    (encodeMatrix n matrix).length = n * n

end Lax489179.DistanceProperties
end
