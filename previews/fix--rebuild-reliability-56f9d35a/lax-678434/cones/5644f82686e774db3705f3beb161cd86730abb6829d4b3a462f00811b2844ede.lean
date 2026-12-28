-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib

-- Lax678434.AncientDnaNetworks
section
namespace Lax678434.AncientDnaNetworks

open Finset

/-- The Benjamini–Hochberg value of the smallest p-value among `n` tests. -/
def bhMin (p : ℝ) (n : ℕ) : ℝ := p * n

end Lax678434.AncientDnaNetworks
end
