-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.List.Basic
import Mathlib.Data.Nat.Log
import Mathlib.SetTheory.Cardinal.Finite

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
