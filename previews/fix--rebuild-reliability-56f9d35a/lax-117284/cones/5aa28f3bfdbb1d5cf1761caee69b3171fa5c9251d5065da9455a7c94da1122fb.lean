-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Fintype.Card
import Mathlib.Data.List.FinRange
import Mathlib.Data.Nat.Bits
import Mathlib.Order.Interval.Set.Basic

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime
end Lax434930.PolynomialTime
end

-- Lax117284.JustInTime
section
namespace Lax117284.JustInTime

open Lax434930.PolynomialTime

/-- An instance of `R || ∑_j Z_j`: `jobs` jobs and `machines` unrelated machines, where job
`j` has due date `d j` and processing time `p i j` on machine `i`. -/
structure Instance where
  /-- The number `n` of jobs. -/
  jobs : ℕ
  /-- The number `m` of machines. -/
  machines : ℕ
  /-- The processing time `p i j` of job `j` on machine `i`. -/
  p : Fin machines → Fin jobs → ℕ
  /-- The due date `d j` of job `j`, the same on every machine. -/
  d : Fin jobs → ℕ
  /-- Every job takes some time. -/
  p_pos : ∀ i j, 0 < p i j
  /-- No job starts before time `0`. -/
  p_le_d : ∀ i j, p i j ≤ d j

namespace Instance

variable (R : Instance)

/-- The interval `(d j - p i j, d j]` occupied by job `j` when it is executed just in time
on machine `i`. -/
def job (i : Fin R.machines) (j : Fin R.jobs) : Set ℕ :=
  Set.Ioc (R.d j - R.p i j) (R.d j)

/-- Jobs `j` and `j'` **overlap on machine `i`**: executing both just in time on that
machine would have them share a time point. -/
def Overlap (i : Fin R.machines) (j j' : Fin R.jobs) : Prop :=
  (R.job i j ∩ R.job i j').Nonempty

/-- **The question of `R || ∑_j Z_j` at its maximum value**: can every job be executed just
in time, that is, is there an assignment of the jobs to machines under which no two jobs of
a machine overlap? -/
def AllJustInTime : Prop :=
  ∃ f : Fin R.jobs → Fin R.machines,
    ∀ j j', j ≠ j' → f j = f j' → ¬ R.Overlap (f j) j j'

end Instance

end Lax117284.JustInTime
end
