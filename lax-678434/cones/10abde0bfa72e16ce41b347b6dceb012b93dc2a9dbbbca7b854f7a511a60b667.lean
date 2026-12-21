-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib

-- Lax678434.AncientDnaNetworks
section
namespace Lax678434.AncientDnaNetworks

open Finset

/-- The Spearman–Brown prophecy for a test of doubled length. -/
noncomputable def spearmanBrown (r : ℝ) : ℝ := 2 * r / (1 + r)

end Lax678434.AncientDnaNetworks
end
