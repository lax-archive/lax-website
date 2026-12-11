-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib

-- Lax330177.Representations
section
namespace Lax330177.Representations

noncomputable section

attribute [local instance] Classical.propDecidable

inductive TraversalMode where
  | strict | nonstrict
  deriving DecidableEq

def TimeLE (mode : TraversalMode) (a b : ℕ) : Prop :=
  match mode with
  | .strict => a < b
  | .nonstrict => a ≤ b

end

end Lax330177.Representations
end
