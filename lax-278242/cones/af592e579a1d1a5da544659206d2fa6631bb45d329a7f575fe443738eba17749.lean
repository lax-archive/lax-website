-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Nat.Log
import Mathlib.Data.Set.Card

-- Lax278242.Graphs
section
namespace Lax278242.Graphs
end Lax278242.Graphs
end

-- Lax278242.Lower
section
namespace Lax278242.Lower

open Lax278242.Graphs

def Child (i j : ℕ) := j = 2*i+1 ∨ j = 2*i+2

def binary (n : ℕ) : SimpleGraph (Fin n) where
  Adj x y := Child x.val y.val ∨ Child y.val x.val
  symm := ⟨fun _ _ h => h.symm⟩
  loopless := ⟨fun i h => by unfold Child at h; omega⟩

end Lax278242.Lower
end
