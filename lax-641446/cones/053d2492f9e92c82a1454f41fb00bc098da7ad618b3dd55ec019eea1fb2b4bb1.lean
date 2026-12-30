-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Data.Real.Basic
import Mathlib.FieldTheory.Finite.Basic

-- Lax641446.LineSupport
section
namespace Lax641446.LineSupport

variable {K V : Type} [Field K] [Fintype K] [AddCommGroup V] [Fintype V] [Module K V]

noncomputable section

open scoped Classical

def density (s : Finset V) : ℝ := s.card / (Fintype.card V : ℝ)

def stepMass (w : V → ℝ) (s : Finset V) (x : V) : ℝ := ∑ h, if x+h ∈ s then w h else 0

/-- The internal-edge estimate multiplied by the size of the starting set. -/
def InternalEdgeBound (w : V → ℝ) (ε : ℝ) : Prop := ∀ s : Finset V, s.Nonempty →
  ∑ x ∈ s, stepMass w s x ≤ s.card * (density s + ε)

end

end Lax641446.LineSupport
end
