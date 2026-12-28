-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Normed.Module.Basic
import Mathlib.Topology.Homotopy.Equiv
import Mathlib.Topology.Maps.Proper.Basic
import Mathlib.Topology.Piecewise

-- Lax428416.ModificationDescent
section
namespace Lax428416.ModificationDescent

open Set ContinuousMap

open scoped unitInterval

def InclusionEquivalence {X : Type*} [TopologicalSpace X] (S : Set X) : Prop :=
  ∃ e : HomotopyEquiv S X, ∀ x : S, e x = x.val

end Lax428416.ModificationDescent
end
