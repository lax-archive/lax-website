-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Expect
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.Ring.Parity
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Fintype.Option
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.List.FinRange
import Mathlib.Data.Nat.Log
import Mathlib.Data.Real.Basic

-- Lax323828.SamplingParameters
section
namespace Lax323828.SamplingParameters

axiom choose_multiplier (ε : ℝ) (f t : ℕ)
    (hmargin : 0 < (t : ℝ) * ε - (f : ℝ) * (1 - ε)) :
  ∃ c : ℕ, 0 < c ∧ 1 ≤ (c : ℝ) * ((t : ℝ) * ε - (f : ℝ) * (1 - ε))

end Lax323828.SamplingParameters
end
