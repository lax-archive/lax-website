-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.MeasureTheory.Function.Floor
import Mathlib.MeasureTheory.Integral.Bochner.SumMeasure
import Mathlib.Tactic

-- Lax641446.ScoreKeys
section
namespace Lax641446.ScoreKeys
end Lax641446.ScoreKeys
end

-- Lax641446.KeyEnumeration
section
namespace Lax641446.KeyEnumeration

open Lax641446.ScoreKeys

/-- All fixed-length tuples over a supplied finite list. -/
def vectors {A : Type} (alphabet : List A) : (n : ℕ) → List (Fin n → A)
  | 0 => [Fin.elim0]
  | n+1 => alphabet.flatMap (fun a => (vectors alphabet n).map (Fin.cons a))

def rows (k : ℕ) := vectors [false,true] k

end Lax641446.KeyEnumeration
end
