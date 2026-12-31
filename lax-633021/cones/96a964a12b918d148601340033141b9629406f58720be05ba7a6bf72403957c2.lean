-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Data.Finset.Sigma
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Rat.Floor

-- Lax633021.IndependentBlowUp
section
namespace Lax633021.IndependentBlowUp

/-- The vertices of an independent blow-up, including possibly empty fibres. -/
abbrev Vertex {n : ℕ} (copies : Fin n → ℕ) := (v : Fin n) × Fin (copies v)

/-- All copies of a given original vertex set. -/
def lift {n : ℕ} (copies : Fin n → ℕ) (I : Finset (Fin n)) : Finset (Vertex copies) :=
  I.sigma fun _ => Finset.univ

end Lax633021.IndependentBlowUp
end

-- Lax633021.BlowUpIndependentSets
section
namespace Lax633021.BlowUpIndependentSets

open IndependentBlowUp

/-- The lift contains exactly the sum of the selected vertices' multiplicities. -/
axiom lift_cardinality {n : ℕ} (copies : Fin n → ℕ) (I : Finset (Fin n)) :
    (lift copies I).card = ∑ v ∈ I, copies v

end Lax633021.BlowUpIndependentSets
end
