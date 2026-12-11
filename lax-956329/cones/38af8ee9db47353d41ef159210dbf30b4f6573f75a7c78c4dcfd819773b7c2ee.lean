-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finite.Prod
import Mathlib.Data.Finite.Sum
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card
import Mathlib.SetTheory.Cardinal.Finite

-- Lax956329.PermutationCovers
section
namespace Lax956329.PermutationCovers

/-- The usual local criterion for a uniform finite graph cover. -/
structure IsCover {V W : Type} (G : SimpleGraph V) (H : SimpleGraph W)
    (f : V → W) (r : ℕ) : Prop where
  fiber : ∀ y, Nat.card {x // f x = y} = r
  maps_edges : ∀ {x y}, G.Adj x y → H.Adj (f x) (f y)
  lift_unique : ∀ x y, H.Adj (f x) y → ∃! z, G.Adj x z ∧ f z = y

end Lax956329.PermutationCovers
end

-- Lax228581.TwinWidth
section
namespace Lax228581.TwinWidth
end Lax228581.TwinWidth
end

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime
end Lax434930.PolynomialTime
end

-- Lax434930.NondeterministicPolynomialTime
section
namespace Lax434930.NondeterministicPolynomialTime
end Lax434930.NondeterministicPolynomialTime
end

-- Lax956329.Instances
section
namespace Lax956329.Instances

open Lax228581.TwinWidth Lax434930.PolynomialTime Lax434930.NondeterministicPolynomialTime

structure Graph where
  n : ℕ
  graph : SimpleGraph (Fin n)

def DegreeLE {V : Type} (G : SimpleGraph V) (d : ℕ) : Prop :=
  ∀ v, (G.neighborSet v).ncard ≤ d

end Lax956329.Instances
end

-- Lax956329.CoverTowers
section
namespace Lax956329.CoverTowers

open Instances Lax434930.PolynomialTime

/-- A uniform finite cover, expressed by the neighbor bijection at every vertex. -/
structure Cover (b : ℕ) (upper lower : Graph) where
  sheets : ℕ
  positive : 0 < sheets
  bounded : sheets ≤ b
  proj : Fin upper.n → Fin lower.n
  covering : PermutationCovers.IsCover upper.graph lower.graph proj sheets

inductive Tower (b : ℕ) (base : Graph) : Graph → Type
  | root : Tower b base base
  | step {upper lower : Graph} : Tower b base lower → Cover b upper lower → Tower b base upper

structure Piece (b : ℕ) (base : Graph) where
  top : Graph
  tower : Tower b base top
  K : Graph
  inclusion : K.graph →g top.graph
  injective : Function.Injective inclusion

/-- A subgraph of the top inherits every degree bound of the base. -/
axiom degree {base : Graph} {b d : ℕ} (h : DegreeLE base.graph d) (Q : Piece b base) :
    DegreeLE Q.K.graph d

end Lax956329.CoverTowers
end
