-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Lean.Elab.Tactic.Omega
import Mathlib.Algebra.BigOperators.Field
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Field.ZMod
import Mathlib.Algebra.Module.Projective
import Mathlib.Algebra.Module.ZMod
import Mathlib.Analysis.Calculus.Deriv.Slope
import Mathlib.Analysis.Convex.Function
import Mathlib.Analysis.Convex.StdSimplex
import Mathlib.Analysis.SpecialFunctions.Pow.NNReal
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Analysis.SpecificLimits.Normed
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Finset.Union
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.List.Basic
import Mathlib.Data.Matrix.Block
import Mathlib.Data.Matrix.ColumnRowPartitioned
import Mathlib.Data.Matrix.Mul
import Mathlib.Data.Nat.Choose.Bounds
import Mathlib.Data.Real.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.InformationTheory.KullbackLeibler.KLFun
import Mathlib.LinearAlgebra.Basis.VectorSpace
import Mathlib.LinearAlgebra.BilinearForm.Basic
import Mathlib.LinearAlgebra.BilinearForm.Orthogonal
import Mathlib.LinearAlgebra.BilinearForm.Properties
import Mathlib.LinearAlgebra.BilinearMap
import Mathlib.LinearAlgebra.Dimension.Constructions
import Mathlib.LinearAlgebra.Dimension.Finite
import Mathlib.LinearAlgebra.Dimension.Free
import Mathlib.LinearAlgebra.Dimension.LinearMap
import Mathlib.LinearAlgebra.Dual.Lemmas
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.LinearAlgebra.Finsupp.LSum
import Mathlib.LinearAlgebra.Isomorphisms
import Mathlib.LinearAlgebra.LinearIndependent.Defs
import Mathlib.LinearAlgebra.Matrix.Bilinear
import Mathlib.LinearAlgebra.Matrix.BilinearForm
import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.LinearAlgebra.Matrix.ToLin
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.LinearAlgebra.Pi
import Mathlib.LinearAlgebra.Projection
import Mathlib.LinearAlgebra.Quotient.Basic
import Mathlib.Logic.Equiv.Prod
import Mathlib.Logic.Equiv.Set
import Mathlib.Logic.Relation
import Mathlib.Probability.Distributions.Uniform
import Mathlib.Probability.ProbabilityMassFunction.Constructions
import Mathlib.Tactic
import Mathlib.Tactic.DeriveFintype
import Mathlib.Topology.Instances.Real.Lemmas

-- Lax342547.ContainerAsymptotics
section
namespace Lax342547.ContainerAsymptotics

open Filter Asymptotics

def exponentBudget (A g N : ℕ) : ℕ := (2*A*N^2+1)*(4000*g*N*2^(100*g*N)+2)

end Lax342547.ContainerAsymptotics
end

-- Lax342547.RetainedImages
section
namespace Lax342547.RetainedImages
end Lax342547.RetainedImages
end

-- Lax342547.CellAveraging
section
namespace Lax342547.CellAveraging
end Lax342547.CellAveraging
end

-- Lax342547.RelativeEntropy
section
namespace Lax342547.RelativeEntropy
end Lax342547.RelativeEntropy
end

-- Lax342547.UnitLaws
section
namespace Lax342547.UnitLaws
end Lax342547.UnitLaws
end

-- Lax342547.ContainerLaws
section
namespace Lax342547.ContainerLaws
end Lax342547.ContainerLaws
end

-- Lax342547.FiniteSampling
section
namespace Lax342547.FiniteSampling
end Lax342547.FiniteSampling
end

-- Lax342547.GoodSamples
section
namespace Lax342547.GoodSamples
end Lax342547.GoodSamples
end

-- Lax342547.ConnectedMatching
section
namespace Lax342547.ConnectedMatching
end Lax342547.ConnectedMatching
end

-- Lax342547.SampledGraph
section
namespace Lax342547.SampledGraph
end Lax342547.SampledGraph
end

-- Lax342547.MatchingSamples
section
namespace Lax342547.MatchingSamples
end Lax342547.MatchingSamples
end

-- Lax342547.RawToGraph
section
namespace Lax342547.RawToGraph

open Lax342547.RelativeEntropy Lax342547.UnitLaws Lax342547.ContainerLaws

open Lax342547.RetainedImages Lax342547.CellAveraging Lax342547.FiniteSampling

open Lax342547.GoodSamples Lax342547.MatchingSamples Lax342547.SampledGraph Lax342547.ConnectedMatching

noncomputable def exceptionBudget (m k : ℕ) (M κ : ℝ) : ℝ :=
  (m.choose k : ℝ)*(1/M)^k+(m : ℝ)^(2*k)*(1/κ)^k

end Lax342547.RawToGraph
end

-- Lax342547.FingerprintScales
section
namespace Lax342547.FingerprintScales

open Lax342547.RawToGraph

open Filter

def sampleSize (g N : ℕ) : ℕ := 2^(1000*g*N)

def fingerprintLength (g N : ℕ) : ℕ := 4000*g*N*2^(100*g*N)+2

end Lax342547.FingerprintScales
end

-- Lax342547.ProbabilityScales
section
namespace Lax342547.ProbabilityScales

open Lax342547.RawToGraph Lax342547.FingerprintScales Lax342547.ContainerAsymptotics

open Filter

axiom paper_failure_exponential_budget (v A g N : ℕ) (hg : 0 < g) (hN : 0 < N)
    (hv : v ≤ 2^(A*N^2)) (he : 2*exponentBudget A g N+4 ≤ sampleSize g N) :
    (((v^2+1)^fingerprintLength g N : ℕ) : ℝ)*
      exceptionBudget (sampleSize g N) ((sampleSize g N+199)/200) ((2 : ℝ)^1000) ((2 : ℝ)^(4000*g*N)) ≤
        1/(2 : ℝ)^(sampleSize g N/2)

end Lax342547.ProbabilityScales
end
