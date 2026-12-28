-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Group.Fin.Basic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card
import Mathlib.Data.ZMod.Basic
import Mathlib.InformationTheory.Hamming
import Mathlib.Logic.Equiv.Fin.Basic

-- Lax956329.EqualityTests
section
namespace Lax956329.EqualityTests

variable {V C : Type} [Fintype V] [DecidableEq C] {d : ℕ}

def boundary [DecidableEq V] (move : Fin d → Equiv.Perm V) (S : Finset V) : ℕ :=
  ∑ i, (S.filter fun x => move i x ∉ S).card

end Lax956329.EqualityTests
end

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime
end Lax434930.PolynomialTime
end

-- Lax956329.Instances
section
namespace Lax956329.Instances
end Lax956329.Instances
end

-- Lax956329.Hierarchy
section
namespace Lax956329.Hierarchy

open Instances Lax434930.PolynomialTime

abbrev Owner (m : ℕ) := Fin m × Fin m

abbrev Port := Fin 20

variable {b : ℕ}

end Lax956329.Hierarchy
end

-- Lax956329.UniversalTester
section
namespace Lax956329.UniversalTester

abbrev Bit := ZMod 2

abbrev Rel (a : ℕ) := Fin a → Fin a → Bool

inductive Site (I V : Type)
  | left : I → Site I V
  | right : I → Site I V
  | relation : I → Site I V
  | aux : V → Site I V

structure Gadget (a : ℕ) where
  Index : Type
  Private : Type
  Coin : Type
  indices : Fintype Index
  privateIndices : Fintype Private
  coins : Fintype Coin
  positive : Nonempty Coin
  query : Coin → Fin 22 → Site Index Private
  verdict : Coin → (Fin 22 → Bit) → Bool
  code : Fin a → Index → Bit
  decode : (Index → Bit) → Fin a
  relation : Rel a → Index → Bit

attribute [instance] Gadget.indices Gadget.privateIndices Gadget.coins Gadget.positive

end Lax956329.UniversalTester
end

-- Lax956329.Amplification
section
namespace Lax956329.Amplification
end Lax956329.Amplification
end

-- Lax956329.OccurrenceLayout
section
namespace Lax956329.OccurrenceLayout
end Lax956329.OccurrenceLayout
end

-- Lax956329.TestComposition
section
namespace Lax956329.TestComposition

open Hierarchy OccurrenceLayout

structure Network where
  Var : Type
  Edge : Type
  vars : Fintype Var
  edges : Fintype Edge
  positive : Nonempty Edge
  var : Edge → Bool → Var
  route : Edge → Bool → List Port

attribute [instance] Network.vars Network.edges Network.positive

end Lax956329.TestComposition
end

-- Lax956329.OccurrenceReduction
section
namespace Lax956329.OccurrenceReduction

open Hierarchy Amplification EqualityTests TestComposition

abbrev Moves := (n : ℕ) → Fin 4 → Equiv.Perm (Owner n)

def Expands (M : Moves) (B : ℕ) : Prop := ∀ n (V : Finset (Owner n)), 2*V.card ≤ n*n →
    V.card ≤ B*boundary (M n) V

end Lax956329.OccurrenceReduction
end
