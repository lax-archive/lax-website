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

def Footprint {n : ℕ} (G : Graph n) (u v : Fin n) : Prop := ∃ t, G.edge t u v

/-- Explicit footprint and finite labels, with no unused footprint edges. -/
structure LabeledGraph (n : ℕ) where
  lifetime : ℕ
  footprint : Fin n → Fin n → Prop
  labels : Fin n → Fin n → Finset (Fin lifetime)
  supported : ∀ u v, footprint u v ↔ (labels u v).Nonempty
  loopless : ∀ u, ¬ footprint u u

def toLabels {n : ℕ} (G : Graph n) : LabeledGraph n where
  lifetime := G.lifetime
  footprint := Footprint G
  labels u v := Finset.univ.filter (fun t => G.edge t u v)
  supported := by intro u v; simp [Footprint, Finset.Nonempty]
  loopless := by intro u ⟨t, h⟩; exact G.loopless t u h

end

end Lax330177.Representations
end

-- Lax330177.Settings
section
namespace Lax330177.Settings

open Lax330177.Representations

noncomputable section

attribute [local instance] Classical.propDecidable

def LabelMultiplicityBound {n : ℕ} (G : Graph n) (b : ℕ) : Prop :=
  ∀ u v, ((toLabels G).labels u v).card ≤ b

end

end Lax330177.Settings
end
