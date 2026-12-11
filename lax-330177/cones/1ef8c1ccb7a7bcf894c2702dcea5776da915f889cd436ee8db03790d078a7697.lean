-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib

-- Lax330177.Representations
section
namespace Lax330177.Representations

noncomputable section

attribute [local instance] Classical.propDecidable

inductive Direction where
  | directed | undirected
  deriving DecidableEq

end

end Lax330177.Representations
end

-- Lax330177.Settings
section
namespace Lax330177.Settings

open Lax330177.Representations

noncomputable section

attribute [local instance] Classical.propDecidable

/-- Identity of the static edge, respecting the selected direction convention. -/
def SameStaticEdge (d : Direction) {n : ℕ} (u v x y : Fin n) : Prop :=
  match d with
  | .directed => u = x ∧ v = y
  | .undirected => (u = x ∧ v = y) ∨ (u = y ∧ v = x)

end

end Lax330177.Settings
end
