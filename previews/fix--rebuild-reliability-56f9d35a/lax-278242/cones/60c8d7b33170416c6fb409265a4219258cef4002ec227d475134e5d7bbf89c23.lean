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

-- Lax278242.Separators
section
namespace Lax278242.Separators

open Lax278242.Graphs

variable {V : Type} (G : SimpleGraph V)

def Sides (A L R : Set V) : Prop :=
  L ∪ R = A ∧ ∀ x ∈ A, ∀ y ∈ A, G.Adj x y →
    (x ∈ L ∧ y ∈ L) ∨ (x ∈ R ∧ y ∈ R)

end Lax278242.Separators
end
