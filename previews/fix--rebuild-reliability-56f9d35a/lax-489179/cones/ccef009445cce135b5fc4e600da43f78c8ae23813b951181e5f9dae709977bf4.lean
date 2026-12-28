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
end Lax489179.IntegerEncoding
end

-- Lax489179.ThreeSUM
section
namespace Lax489179.ThreeSUM

def HasZeroSum (input : List ℤ) : Prop :=
  ∃ i j k : Fin input.length,
    i < j ∧ j < k ∧ input[i] + input[j] + input[k] = 0

end Lax489179.ThreeSUM
end

-- Lax489179.EncodingProperties
section
namespace Lax489179.EncodingProperties

open IntegerEncoding

axiom three_entries (input : List ℤ) (h : ThreeSUM.HasZeroSum input) : 3 ≤ input.length

end Lax489179.EncodingProperties
end
