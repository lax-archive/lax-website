-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.RingTheory.Ideal.Colon
import Mathlib.RingTheory.Ideal.Operations

-- Lax435692.IdealChain
section
namespace Lax435692.IdealChain

variable {R : Type*} [CommRing R]

def StableFrom (I : ℕ → Ideal R) (k : ℕ) : Prop :=
  ∀ j, k ≤ j → I j = I k

def LengthLE (I : ℕ → Ideal R) (b : ℕ) : Prop :=
  ∃ k, k + 1 ≤ b ∧ StableFrom I k

end Lax435692.IdealChain
end
