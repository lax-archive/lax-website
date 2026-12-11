-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.List.Basic
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Data.Set.Card

-- Lax808846.Ram
section
namespace Lax808846.Ram
end Lax808846.Ram
end

-- Lax195003.WordRamRandomness
section
namespace Lax195003.WordRamRandomness

open Lax808846.Ram

/-- A bit tape as a word list, in index order, with `false` encoded by zero
and `true` by one. -/
def bitTape {r : ℕ} (ρ : Fin r → Bool) : List ℕ :=
  List.ofFn (fun i : Fin r => if ρ i then 1 else 0)

end Lax195003.WordRamRandomness
end
