-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.RingTheory.Ideal.Colon
import Mathlib.RingTheory.Ideal.Operations

-- Lax435692.IdealChain
section
namespace Lax435692.IdealChain

variable {R : Type*} [CommRing R]

abbrev ratio (I : ℕ → Ideal R) (k : ℕ) : Ideal R :=
  (I k).colon (I (k + 1) : Set R)

def IsConvex (I : ℕ → Ideal R) : Prop :=
  Monotone I ∧ Monotone (ratio I)

end Lax435692.IdealChain
end
