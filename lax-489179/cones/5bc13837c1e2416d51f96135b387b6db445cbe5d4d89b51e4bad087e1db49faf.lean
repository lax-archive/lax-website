-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Int.Basic
import Mathlib.Data.List.Basic
import Mathlib.Data.Nat.Log
import Mathlib.SetTheory.Cardinal.Finite

-- Lax489179.ThreeSUM
section
namespace Lax489179.ThreeSUM

def HasZeroSum (input : List ℤ) : Prop :=
  ∃ i j k : Fin input.length,
    i < j ∧ j < k ∧ input[i] + input[j] + input[k] = 0

def Correct (input : List ℤ) (output : List ℕ) : Prop :=
  (output = [1] ∧ HasZeroSum input) ∨ (output = [0] ∧ ¬ HasZeroSum input)

end Lax489179.ThreeSUM
end
