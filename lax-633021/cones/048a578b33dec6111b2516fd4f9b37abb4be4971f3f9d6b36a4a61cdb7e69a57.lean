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

/-- Vertices represented by at least one selected copy. -/
def project {n : ℕ} {copies : Fin n → ℕ} (K : Finset (Vertex copies)) : Finset (Fin n) :=
  K.image fun v => v.1

end Lax633021.IndependentBlowUp
end

-- Lax633021.BlowUpIndependentSets
section
namespace Lax633021.BlowUpIndependentSets

open IndependentBlowUp

/-- A set of copies is contained in the complete lift of its projection. -/
axiom projection_capacity {n : ℕ} (copies : Fin n → ℕ) (K : Finset (Vertex copies)) :
    K.card ≤ ∑ v ∈ project K, copies v

end Lax633021.BlowUpIndependentSets
end
