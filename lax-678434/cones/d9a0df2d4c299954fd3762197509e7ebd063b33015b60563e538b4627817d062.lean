-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib

-- Lax678434.AncientDnaNetworks
section
namespace Lax678434.AncientDnaNetworks

open Finset

/-- The Mantel–Haenszel pooled risk difference over the strata `s`, with weights `w`. -/
noncomputable def mhDiff {ι : Type*} (s : Finset ι) (w pA pB : ι → ℝ) : ℝ :=
  (∑ i ∈ s, w i * (pA i - pB i)) / (∑ i ∈ s, w i)

end Lax678434.AncientDnaNetworks
end
