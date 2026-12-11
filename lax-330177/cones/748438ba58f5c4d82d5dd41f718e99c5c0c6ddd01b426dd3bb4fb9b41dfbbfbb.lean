-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib

-- Lax330177.Representations
section
namespace Lax330177.Representations

noncomputable section

attribute [local instance] Classical.propDecidable

/-- A finite temporal graph with exactly `n` vertices. -/
structure Graph (n : ℕ) where
  lifetime : ℕ
  edge : Fin lifetime → Fin n → Fin n → Prop
  loopless : ∀ t u, ¬ edge t u u

/-- Explicit footprint and finite labels, with no unused footprint edges. -/
structure LabeledGraph (n : ℕ) where
  lifetime : ℕ
  footprint : Fin n → Fin n → Prop
  labels : Fin n → Fin n → Finset (Fin lifetime)
  supported : ∀ u v, footprint u v ↔ (labels u v).Nonempty
  loopless : ∀ u, ¬ footprint u u

def LabeledGraph.toSnapshots {n : ℕ} (G : LabeledGraph n) : Graph n where
  lifetime := G.lifetime
  edge t u v := t ∈ G.labels u v
  loopless := by
    intro t u h
    exact G.loopless u ((G.supported u u).mpr ⟨t, h⟩)

end

end Lax330177.Representations
end
