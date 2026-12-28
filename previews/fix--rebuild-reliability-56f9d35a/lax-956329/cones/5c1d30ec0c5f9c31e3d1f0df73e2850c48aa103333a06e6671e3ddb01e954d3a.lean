-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finite.Prod
import Mathlib.Data.Finite.Sum
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Image
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card
import Mathlib.Logic.Equiv.Basic
import Mathlib.SetTheory.Cardinal.Finite

-- Lax956329.PermutationCovers
section
namespace Lax956329.PermutationCovers

structure Matchings {D : Type} (B : SimpleGraph D) (O : Type) where
  move : D → D → Equiv.Perm O
  reverse : ∀ {a b}, B.Adj a b → move b a = (move a b).symm

end Lax956329.PermutationCovers
end

-- Lax956329.SheetPrefixes
section
namespace Lax956329.SheetPrefixes
end Lax956329.SheetPrefixes
end

-- Lax956329.Instances
section
namespace Lax956329.Instances
end Lax956329.Instances
end

-- Lax956329.CoverPass
section
namespace Lax956329.CoverPass

open PermutationCovers SheetPrefixes Instances

/-- The three possible neighborhoods along the subdivided base. The order is used
only on identity edges whose far prefix must be updated before the near one. -/
def Ordered {V : Type} {G : SimpleGraph V} {r : ℕ} (M : Matchings G (Fin r)) (phase : V → ℕ) : Prop :=
  ∀ a, ((G.neighborSet a).ncard ≤ 4 ∧ ∀ b, G.Adj a b → M.move a b = Equiv.refl _ ∧ phase b < phase a) ∨
    ((G.neighborSet a).ncard ≤ 2 ∧ ∀ b, G.Adj a b → M.move a b = Equiv.refl _) ∨
    (∃ c d, (∀ b, G.Adj a b → b = c ∨ b = d) ∧ phase c < phase a ∧ M.move a c = Equiv.refl _ ∧
      (M.move a d = Equiv.refl _ ∨ ∃ i j, M.move a d = Equiv.swap i j))

end Lax956329.CoverPass
end
