-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Real.Basic
import Mathlib.LinearAlgebra.BilinearForm.Properties
import Mathlib.LinearAlgebra.Dual.Lemmas
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.LinearAlgebra.Pi

-- Lax342547.SpanDeficits
section
namespace Lax342547.SpanDeficits
end Lax342547.SpanDeficits
end

-- Lax342547.SumEnvelope
section
namespace Lax342547.SumEnvelope

open Lax342547.SpanDeficits

open scoped BigOperators

noncomputable def dimensionDeficit {K V ι : Type} [Field K] [Fintype ι]
    [AddCommGroup V] [Module K V] [FiniteDimensional K V]
    (S : ι → Submodule K V) : ℝ :=
    (∑ i, (Module.finrank K (S i) : ℝ))-Module.finrank K (⨆ i, S i : Submodule K V)

axiom natural_deficit_cast {K V ι : Type} [Field K] [Fintype ι]
    [AddCommGroup V] [Module K V] [FiniteDimensional K V] (S : ι → Submodule K V) :
    (((∑ i, Module.finrank K (S i))-Module.finrank K (⨆ i, S i : Submodule K V) : ℕ) : ℝ) =
      dimensionDeficit S

end Lax342547.SumEnvelope
end
