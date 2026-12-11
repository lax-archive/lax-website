-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.VertexCover
import Mathlib.Data.Finset.BooleanAlgebra

-- Lax906450.Deficiency
section
namespace Lax906450.Deficiency

variable {V : Type*} [Fintype V] [DecidableEq V]

def Admissible (G : SimpleGraph V) (A B : Finset V) : Prop :=
  ∀ u ∈ A, ∀ v, G.Adj u v → v ∈ B

end Lax906450.Deficiency
end
