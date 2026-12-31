-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Data.Nat.Lattice

-- Lax228581.Treewidth
section
namespace Lax228581.Treewidth
end Lax228581.Treewidth
end

-- Lax633021.WidthCheck
section
namespace Lax633021.WidthCheck

open Lax228581.Treewidth

variable {V : Type}

def Fits (G : SimpleGraph V) (r : ℕ) (P : Set (V × V)) :=
  (∀ v, {u | (v,u) ∈ P}.ncard ≤ r) ∧
  (∀ x y, G.Adj x y → (x,y) ∈ P ∨ (y,x) ∈ P) ∧
  (∀ x y z, (x,y) ∈ P → (x,z) ∈ P → y ≠ z → (y,z) ∈ P ∨ (z,y) ∈ P) ∧
  ∀ S : Set V, S.Nonempty → ∃ v ∈ S, ∀ x ∈ S, (x,v) ∉ P

end Lax633021.WidthCheck
end
