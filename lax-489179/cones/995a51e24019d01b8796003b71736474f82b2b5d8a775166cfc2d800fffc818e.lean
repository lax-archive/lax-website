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

end Lax489179.IntegerEncoding
end

-- Lax489179.WordTime
section
namespace Lax489179.WordTime

structure Problem where
  Input : Type
  size : Input → ℕ
  encode : Input → List ℕ
  valid : Input → Prop
  correct : Input → List ℕ → Prop

end Lax489179.WordTime
end

-- Lax489179.ThreeSUM
section
namespace Lax489179.ThreeSUM

def HasZeroSum (input : List ℤ) : Prop :=
  ∃ i j k : Fin input.length,
    i < j ∧ j < k ∧ input[i] + input[j] + input[k] = 0

def Valid (input : List ℤ) : Prop :=
  input.Nodup ∧ ∀ z ∈ input, z.natAbs ≤ input.length ^ 3

def Correct (input : List ℤ) (output : List ℕ) : Prop :=
  (output = [1] ∧ HasZeroSum input) ∨ (output = [0] ∧ ¬ HasZeroSum input)

def problem : WordTime.Problem where
  Input := List ℤ
  size := List.length
  encode := List.map IntegerEncoding.encodeInt
  valid := Valid
  correct := Correct

end Lax489179.ThreeSUM
end
