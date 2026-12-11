-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Expect
import Mathlib.Algebra.Ring.Parity
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Fintype.Option
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.List.FinRange
import Mathlib.Data.Real.Basic

-- Lax253009.LongCode
section
namespace Lax253009.LongCode

abbrev Word (w : ℕ) := Fin w → Bool

abbrev Coordinate (w : ℕ) := Word w → Bool

abbrev Table (w : ℕ) := Coordinate w → Bool

end Lax253009.LongCode
end

-- Lax253009.LongCodePatterns
section
namespace Lax253009.LongCodePatterns
end Lax253009.LongCodePatterns
end

-- Lax253009.LocalTests
section
namespace Lax253009.LocalTests

abbrev Oracle (m : ℕ) := Fin m → Bool

end Lax253009.LocalTests
end

-- Lax253009.TestSampling
section
namespace Lax253009.TestSampling
end Lax253009.TestSampling
end

-- Lax253009.TestRepetition
section
namespace Lax253009.TestRepetition
end Lax253009.TestRepetition
end

-- Lax253009.FAFLocalTests
section
namespace Lax253009.FAFLocalTests

open LongCode LocalTests LongCodePatterns TestRepetition TestSampling

abbrev Index (U W : Type) (u w : ℕ) := (U × Coordinate u) ⊕ (W × Coordinate w)

noncomputable def indexEquiv (U W : Type) [Fintype U] [Fintype W] (u w : ℕ) :
    Index U W u w ≃ Fin (Fintype.card (Index U W u w)) := Fintype.equivFin _

noncomputable def reference {U W : Type} [Fintype U] [Fintype W] {u w : ℕ}
    (π : Oracle (Fintype.card (Index U W u w))) (v : U) : Table u :=
  fun g ↦ π (indexEquiv U W u w (Sum.inl (v, g)))

end Lax253009.FAFLocalTests
end
