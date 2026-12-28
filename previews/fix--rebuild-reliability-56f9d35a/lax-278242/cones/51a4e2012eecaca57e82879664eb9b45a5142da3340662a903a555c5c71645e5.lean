-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Nat.Log
import Mathlib.Data.Set.Card

-- Lax278242.Graphs
section
namespace Lax278242.Graphs
end Lax278242.Graphs
end

-- Lax278242.Sphere
section
namespace Lax278242.Sphere

open Lax278242.Graphs

variable {W E F : Type}

/-- Adjacency from the permitted indices in a family of unordered edges. -/
def graph (edge : E → Set W) (allowed : Set E) : SimpleGraph W where
  Adj x y := x ≠ y ∧ ∃ e ∈ allowed, x ∈ edge e ∧ y ∈ edge e
  symm := ⟨by
    rintro x y ⟨n,e,a,b,c⟩
    exact ⟨Ne.symm n,e,a,c,b⟩⟩
  loopless := ⟨fun _ h => h.1 rfl⟩

end Lax278242.Sphere
end
