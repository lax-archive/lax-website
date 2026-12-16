-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Category.ModuleCat.Abelian
import Mathlib.Algebra.Category.ModuleCat.Colimits
import Mathlib.Algebra.Homology.EulerCharacteristic
import Mathlib.AlgebraicTopology.SingularHomology.Basic
import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Topology.CWComplex.Classical.Basic
import Mathlib.Topology.Homotopy.Equiv

-- Lax428416.MilnorFiber
section
namespace Lax428416.MilnorFiber
end Lax428416.MilnorFiber
end

-- Lax428416.CellEuler
section
namespace Lax428416.CellEuler

open MilnorFiber

def HasCells (X A : Type) [TopologicalSpace X] (dimension : A → ℕ) : Prop :=
  ∃ (T : TopCat.{0}) (_ : T2Space T) (C : Topology.CWComplex (Set.univ : Set T)),
    Nonempty (ContinuousMap.HomotopyEquiv X T) ∧
    ∀ j, Nonempty (C.cell j ≃ {a : A // dimension a = j})

end Lax428416.CellEuler
end

-- Lax428416.CellularHomology
section
namespace Lax428416.CellularHomology

open CategoryTheory CellEuler

noncomputable abbrev singularChains (X : Type) [TopologicalSpace X] : ChainComplex (ModuleCat.{0} ℚ) ℕ :=
  ((AlgebraicTopology.singularChainComplexFunctor (ModuleCat.{0} ℚ)).obj
    (ModuleCat.of ℚ ℚ)).obj (TopCat.of X)

axiom computes (X A : Type) [TopologicalSpace X] [Fintype A] (dimension : A → ℕ)
    (h : HasCells X A dimension) :
    ∃ C : ChainComplex (ModuleCat.{0} ℚ) ℕ,
      (∀ j, Nonempty (C.X j ≅ ModuleCat.of ℚ ({a : A // dimension a = j} → ℚ))) ∧
      ∀ j, Nonempty (C.homology j ≅ (singularChains X).homology j)

end Lax428416.CellularHomology
end
