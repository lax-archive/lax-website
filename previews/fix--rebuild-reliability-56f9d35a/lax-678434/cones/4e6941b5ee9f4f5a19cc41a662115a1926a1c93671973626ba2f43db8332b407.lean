-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib

-- Lax678434.AncientDnaNetworks
section
namespace Lax678434.AncientDnaNetworks

open Finset

/-- Whether an archaic genome carries the derived allele; `g` counts reference copies. -/
def carry (g : ℕ) (derivedIsAlt : Bool) : Prop :=
  if derivedIsAlt then g ≤ 1 else 1 ≤ g

end Lax678434.AncientDnaNetworks
end
