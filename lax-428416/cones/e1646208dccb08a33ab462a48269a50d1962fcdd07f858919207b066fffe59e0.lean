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

/-- A row specifies the coordinates required to vanish on one subspace. -/
def coordinateUnion {ι E : Type*} [Zero E] (rows : Finset (Finset ι)) : Set (ι → E) :=
  {x | ∃ row ∈ rows, ∀ i ∈ row, x i = 0}

end Lax428416.ModificationDescent
end
