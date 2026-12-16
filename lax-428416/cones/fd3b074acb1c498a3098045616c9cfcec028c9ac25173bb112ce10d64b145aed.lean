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

axiom proper_pushout {T Y X B : Type*} [TopologicalSpace T] [TopologicalSpace Y]
    [TopologicalSpace X] [TopologicalSpace B] (p : Y → X) (proper : IsProperMap p)
    (surj : Function.Surjective p) (Z : Set X)
    (outside : ∀ y y', p y ∉ Z → p y = p y' → y = y')
    (F : C(T × Y, B)) (G : C(T × Z, B))
    (agree : ∀ t y (hy : p y ∈ Z), F (t,y) = G (t,⟨p y,hy⟩)) :
    ∃! H : C(T × X, B), (∀ t y, H (t,p y) = F (t,y)) ∧ ∀ (t : T) (z : Z), H (t,z.val) = G (t,z)

end Lax428416.ModificationDescent
end
