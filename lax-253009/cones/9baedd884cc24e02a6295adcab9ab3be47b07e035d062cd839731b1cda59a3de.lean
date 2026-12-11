-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Expect
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Ring.Parity
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.Nat.Choose.Sum
import Mathlib.Data.Real.Basic

-- Lax253009.BooleanFourier
section
namespace Lax253009.BooleanFourier
end Lax253009.BooleanFourier
end

-- Lax253009.FiniteProbability
section
namespace Lax253009.FiniteProbability
end Lax253009.FiniteProbability
end

-- Lax253009.BalancedPredicates
section
namespace Lax253009.BalancedPredicates
end Lax253009.BalancedPredicates
end

-- Lax253009.CNAPointSoundness
section
namespace Lax253009.CNAPointSoundness

open BooleanFourier BalancedPredicates FiniteProbability

def Avoids {ι κ : Type} (D : Finset ι) (f : ι → κ) (y : ι) : Prop :=
  ∀ x ∈ D, f x ≠ f y

end Lax253009.CNAPointSoundness
end
