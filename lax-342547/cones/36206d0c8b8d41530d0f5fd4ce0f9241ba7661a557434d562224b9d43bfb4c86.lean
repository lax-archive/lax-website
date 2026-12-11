-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Lean.Elab.Tactic.Omega
import Mathlib.Algebra.Field.ZMod
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.Matrix.ColumnRowPartitioned
import Mathlib.Data.ZMod.Basic
import Mathlib.LinearAlgebra.BilinearForm.Basic
import Mathlib.LinearAlgebra.BilinearForm.Properties
import Mathlib.LinearAlgebra.Dimension.Constructions
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.LinearAlgebra.Matrix.BilinearForm
import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.LinearAlgebra.Matrix.ToLin
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.LinearAlgebra.Pi
import Mathlib.LinearAlgebra.QuadraticForm.Prod
import Mathlib.LinearAlgebra.Quotient.Basic
import Mathlib.Probability.Distributions.Uniform
import Mathlib.Probability.ProbabilityMassFunction.Constructions
import Mathlib.Tactic.DeriveFintype

-- Lax342547.MomentSpace
section
namespace Lax342547.MomentSpace

abbrev Binary := ZMod 2

variable {Label Coord Base : Type}

end Lax342547.MomentSpace
end

-- Lax342547.FiniteLinearLaw
section
namespace Lax342547.FiniteLinearLaw

def familyMap {K T : Type} [Field K] {V W : T → Type}
    [∀ i, AddCommGroup (V i)] [∀ i, Module K (V i)]
    [∀ i, AddCommGroup (W i)] [∀ i, Module K (W i)]
    (f : ∀ i, V i →ₗ[K] W i) : (∀ i, V i) →ₗ[K] (∀ i, W i) :=
  LinearMap.pi (fun i => (f i).comp (LinearMap.proj i))

open Lax342547.MomentSpace

open scoped ENNReal

end Lax342547.FiniteLinearLaw
end

-- Lax342547.MixerCompatibility
section
namespace Lax342547.MixerCompatibility

variable {K I E F : Type} [Field K] [Fintype I] [Fintype E] [Fintype F]

def restrictions (Z : Matrix I E K) (W : Matrix I F K) :
    Matrix I I K →ₗ[K] Matrix E I K × Matrix I F K where
  toFun L := (Z.transpose * L, L * W)
  map_add' L M := by simp [Matrix.mul_add, Matrix.add_mul]
  map_smul' c L := by simp [Matrix.mul_smul, Matrix.smul_mul]

end Lax342547.MixerCompatibility
end

-- Lax342547.MixerRowLaw
section
namespace Lax342547.MixerRowLaw

variable {K I E F N : Type} [Field K] [Fintype I]

def directions (D : Matrix I N K) :
    (Matrix E I K × Matrix I F K) →ₗ[K] (Matrix E N K × Matrix N F K) where
  toFun p := (p.1 * D, D.transpose * p.2)
  map_add' x y := by simp [Matrix.add_mul, Matrix.mul_add]
  map_smul' c x := by simp [Matrix.smul_mul, Matrix.mul_smul]

def observations (Z : Matrix I E K) (W : Matrix I F K) (D : Matrix I N K) :
    Matrix I I K →ₗ[K] (Matrix E N K × Matrix N F K) :=
  (directions D).comp (MixerCompatibility.restrictions Z W)

open Lax342547.MomentSpace

open scoped ENNReal

end Lax342547.MixerRowLaw
end

-- Lax342547.CutProfiles
section
namespace Lax342547.CutProfiles
end Lax342547.CutProfiles
end

-- Lax342547.TagGeometry
section
namespace Lax342547.TagGeometry
end Lax342547.TagGeometry
end

-- Lax342547.ConcreteGeometry
section
namespace Lax342547.ConcreteGeometry
end Lax342547.ConcreteGeometry
end

-- Lax342547.ConcreteCut
section
namespace Lax342547.ConcreteCut
end Lax342547.ConcreteCut
end

-- Lax342547.UnaryMixer
section
namespace Lax342547.UnaryMixer
end Lax342547.UnaryMixer
end

-- Lax342547.UnaryRowLaw
section
namespace Lax342547.UnaryRowLaw

open Lax342547.MomentSpace Lax342547.UnaryMixer

variable {E I N : Type} [Fintype E] [Fintype I] [Fintype N]

abbrev Index (E : Type) (J : ℕ) := Bool × Fin J × E × E

abbrev FullList (r : E → ℕ) (J : ℕ) (N : Type) :=
  ∀ p : Index E J, Matrix (Fin (r p.2.2.1)) N Binary × Matrix N (Fin (r p.2.2.2)) Binary

def fullObservations {r : E → ℕ} {J : ℕ}
    (Z : ∀ e, Matrix I (Fin (r e)) Binary) (D : Matrix I N Binary) :
    (Index E J → Matrix I I Binary) →ₗ[Binary] FullList r J N :=
  FiniteLinearLaw.familyMap (fun p => MixerRowLaw.observations (Z p.2.2.1) (Z p.2.2.2) D)

open scoped ENNReal

open Lax342547.TagGeometry Lax342547.ConcreteGeometry Lax342547.ConcreteCut Lax342547.CutProfiles

end Lax342547.UnaryRowLaw
end
