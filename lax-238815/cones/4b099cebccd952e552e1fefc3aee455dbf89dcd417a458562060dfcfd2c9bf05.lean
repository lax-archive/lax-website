-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Card
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Set.Card
import Mathlib.Data.Set.Lattice
import Mathlib.Logic.Function.Basic

-- Lax238815.Syntax
section
namespace Lax238815.Syntax
end Lax238815.Syntax
end

-- Lax238815.Semantics
section
namespace Lax238815.Semantics
end Lax238815.Semantics
end

-- Lax238815.ConfigurationTree
section
namespace Lax238815.ConfigurationTree

open Lax238815.Syntax Lax238815.Semantics

/-- A cell `w·w'` of the `N`-configuration tree: `|w| < 2^N` and `|w'| = N`. -/
structure Cell (N : ℕ) where
  /-- The word `w`: the configuration of the cell. -/
  w : List Bool
  /-- The word `w'`: the position of the cell, in binary. -/
  w' : List Bool
  /-- `|w| < 2^N`. -/
  hw : w.length < 2 ^ N
  /-- `|w'| = N`. -/
  hw' : w'.length = N

/-- The number written by a word in binary, most significant bit first. -/
def binValue (l : List Bool) : ℕ := l.foldl (fun n b => 2 * n + b.toNat) 0

namespace Cell

variable {N : ℕ}

/-- The position of the cell `w·w'`: the number written `w'` in binary. -/
def position (c : Cell N) : ℕ := binValue c.w'

end Cell

end Lax238815.ConfigurationTree
end
