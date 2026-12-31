-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.List.Basic
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card
import Mathlib.Logic.Equiv.Fin.Basic

-- Lax633021.PowerSize
section
namespace Lax633021.PowerSize

axiom bound (a η A : ℝ) (ha : 0 < a) (ha' : a ≤ 1) (hη : 0 < η)
    (hA : 1 ≤ A) (d C D : ℕ) :
    ∃ c : ℝ, 0 < c ∧ ∀ (s q t r : ℕ),
      (q : ℝ) ≤ A * (s + 1 : ℝ) ^ (1 + min (η/2) 1) → t ≤ d * q →
      r = ⌈(t : ℝ) ^ a⌉₊ →
      let n := (3 * q + 2 * r * t) ^ (C * r)
      (((s + 2 + n) ^ D : ℕ) : ℝ) ≤ (2 : ℝ) ^ (c * (s + 1 : ℝ) ^ (a + η))

end Lax633021.PowerSize
end
