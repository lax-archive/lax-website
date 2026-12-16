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
import Mathlib.Analysis.InnerProductSpace.Projection.FiniteDimensional
import Mathlib.Analysis.Normed.Module.Normalize
import Mathlib.Topology.FiberBundle.IsHomeomorphicTrivialBundle
import Mathlib.Topology.Homotopy.Equiv
import Mathlib.Topology.Maps.Proper.Basic
import Mathlib.Topology.MetricSpace.HausdorffDistance

-- Lax428416.CoordinateBlowup
section
namespace Lax428416.CoordinateBlowup

open Set Metric Filter

open scoped ComplexConjugate BigOperators

abbrev Normal (d : ℕ) := Fin (d+1) → ℂ

def outer {d : ℕ} (v : Normal d) (j k : Fin (d+1)) : ℂ := v j * conj (v k)

abbrev Line (d : ℕ) := ↥(outer '' sphere (0 : Normal d) 1)

def incidence {Z : Type*} (d : ℕ) : Set ((Z × Normal d) × Line d) :=
  {p | ∀ j k l, p.1.2 j * p.2.val k l = p.1.2 k * p.2.val j l}

abbrev Blowup (Z : Type*) (d : ℕ) := ↥(incidence (Z := Z) d)

def projection {Z : Type*} {d : ℕ} (p : Blowup Z d) : Z × Normal d := p.val.1

axiom away_from_center {Z : Type*} [TopologicalSpace Z] (d : ℕ) :
    ∃ h : {p : Blowup Z d // (projection p).2 ≠ 0} ≃ₜ {a : Z × Normal d // a.2 ≠ 0},
      ∀ p, (h p).val = projection p.val

end Lax428416.CoordinateBlowup
end
