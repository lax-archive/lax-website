-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib

-- Lax678434.AncientDnaNetworks
section
namespace Lax678434.AncientDnaNetworks

open Finset

/-- The equicorrelation (compound-symmetry) matrix: 1 on the diagonal, `ρ` off it. -/
def equicorr (p : ℕ) (ρ : ℝ) : Fin p → Fin p → ℝ := fun i j => if i = j then 1 else ρ

end Lax678434.AncientDnaNetworks
end
