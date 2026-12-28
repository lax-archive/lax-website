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
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Fintype.Option
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.List.FinRange
import Mathlib.Data.Real.Basic

-- Lax323828.LongCode
section
namespace Lax323828.LongCode

abbrev Word (w : ℕ) := Fin w → Bool

abbrev Coordinate (w : ℕ) := Word w → Bool

abbrev Table (w : ℕ) := Coordinate w → Bool

end Lax323828.LongCode
end

-- Lax323828.LongCodePatterns
section
namespace Lax323828.LongCodePatterns
end Lax323828.LongCodePatterns
end

-- Lax323828.LocalTests
section
namespace Lax323828.LocalTests

open scoped Classical

/-- A complete Boolean proof with `m` positions. -/
abbrev Oracle (m : ℕ) := Fin m → Bool

end Lax323828.LocalTests
end

-- Lax323828.TestSampling
section
namespace Lax323828.TestSampling
end Lax323828.TestSampling
end

-- Lax323828.TestRepetition
section
namespace Lax323828.TestRepetition
end Lax323828.TestRepetition
end

-- Lax323828.FAFLocalTests
section
namespace Lax323828.FAFLocalTests

open scoped Classical

open LongCode LocalTests LongCodePatterns TestRepetition TestSampling

/-- All coordinates of the reference tables and the larger tables, kept as two separate families. -/
abbrev Index (U W : Type) (u w : ℕ) := (U × Coordinate u) ⊕ (W × Coordinate w)

/-- Number the proof coordinates consecutively. -/
noncomputable def indexEquiv (U W : Type) [Fintype U] [Fintype W] (u w : ℕ) :
    Index U W u w ≃ Fin (Fintype.card (Index U W u w)) := Fintype.equivFin _

/-- Read one reference table from the global Boolean proof. -/
noncomputable def reference {U W : Type} [Fintype U] [Fintype W] {u w : ℕ}
    (π : Oracle (Fintype.card (Index U W u w))) (v : U) : Table u :=
  fun g ↦ π (indexEquiv U W u w (Sum.inl (v, g)))

end Lax323828.FAFLocalTests
end
