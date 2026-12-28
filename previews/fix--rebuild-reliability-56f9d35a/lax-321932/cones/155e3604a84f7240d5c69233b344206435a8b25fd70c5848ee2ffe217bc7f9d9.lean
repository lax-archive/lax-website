-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fin.VecNotation
import Mathlib.Logic.Function.Basic

-- Lax321932.WordRAM
section
namespace Lax321932.WordRAM

/-- A natural number fits a `w`-bit word if it is below `2 ^ w`. -/
def Fits (w v : ℕ) : Prop := v < 2 ^ w

variable {r : ℕ}

/-- An input fits word width `w` if its length and all its entries do. -/
def InputFits (w : ℕ) (input : List ℕ) : Prop :=
  Fits w input.length ∧ ∀ v ∈ input, Fits w v

end Lax321932.WordRAM
end
