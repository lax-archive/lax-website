-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib

-- Lax793645.Holes
section
namespace Lax793645.Holes

/-- The six-term cancellation uses only these evaluations. -/
def relation {I X V : Type*} (U : I → X → V) (u : I → V → ZMod 2)
    (role : X → ZMod 2) (T : X → X → ZMod 2) (i j : I) : Prop :=
  ∃ x y : X, U i x = U j y ∧
    (∀ z, u j (U i z) = role z + T x z) ∧
    (∀ z, u i (U j z) = role z + T y z) ∧
    role x + role y = 1

end Lax793645.Holes
end
