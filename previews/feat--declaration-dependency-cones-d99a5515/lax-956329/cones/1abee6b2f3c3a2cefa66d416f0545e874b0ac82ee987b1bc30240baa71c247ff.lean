-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Group.Fin.Basic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card
import Mathlib.Data.ZMod.Basic
import Mathlib.InformationTheory.Hamming
import Mathlib.Logic.Equiv.Fin.Basic

-- Lax434930.PolynomialTime
section
namespace Lax434930
end Lax434930

namespace Lax434930.PolynomialTime
end Lax434930.PolynomialTime
end

-- Lax429075.CNF
section
namespace Lax429075
end Lax429075

namespace Lax429075.CNF
end Lax429075.CNF

namespace Lax429075.CNF.Literal
end Lax429075.CNF.Literal
end

-- Lax429075.Encoding
section
namespace Lax429075.Encoding
end Lax429075.Encoding

namespace Lax429075.Encoding.decodeCNF
end Lax429075.Encoding.decodeCNF

namespace Lax429075.Encoding.encodeList
end Lax429075.Encoding.encodeList

namespace Lax429075.Encoding.parseList
end Lax429075.Encoding.parseList

namespace Lax429075.Encoding.parseLiteral
end Lax429075.Encoding.parseLiteral

namespace Lax429075.Encoding.parseNat
end Lax429075.Encoding.parseNat
end

-- Lax434930.Certificates
section
namespace Lax434930.Certificates
end Lax434930.Certificates

namespace Lax434930.Certificates.pair
end Lax434930.Certificates.pair

namespace Lax434930.Certificates.unpair
end Lax434930.Certificates.unpair
end

-- Lax429075.Satisfiability
section
namespace Lax429075.Satisfiability
end Lax429075.Satisfiability
end

-- Lax228581.TwinWidth
section
namespace Lax228581
end Lax228581

namespace Lax228581.TwinWidth
end Lax228581.TwinWidth

namespace Lax228581.TwinWidth.PartitionSequence
end Lax228581.TwinWidth.PartitionSequence
end

-- Lax434930.NondeterministicPolynomialTime
section
namespace Lax434930.NondeterministicPolynomialTime
end Lax434930.NondeterministicPolynomialTime
end

-- Lax956329.Instances
section
namespace Lax956329
end Lax956329

namespace Lax956329.Instances
end Lax956329.Instances

namespace Lax956329.Instances.Graph
end Lax956329.Instances.Graph

namespace Lax956329.Instances.Instance
end Lax956329.Instances.Instance
end

-- Lax956329.Hierarchy
section
namespace Lax956329.Hierarchy

open Instances Lax434930.PolynomialTime

abbrev Owner (m : ℕ) := Fin m × Fin m

abbrev Label := Fin 8

abbrev Port := Fin 20

def Congruent {m : ℕ} (d : ℕ) (x y : Owner m) : Prop :=
  x.1.val % d = y.1.val % d ∧ x.2.val % d = y.2.val % d

structure System (b : ℕ) where
  m : ℕ
  positive : 0 < m
  radices : List ℕ
  product_eq : radices.prod = m
  branching : ∀ r ∈ radices, 1 ≤ r ∧ r * r ≤ b
  move : Port → Equiv.Perm (Owner m)
  preserves : ∀ i j x y, Congruent (radices.take j).prod (move i x) (move i y) ↔
    Congruent (radices.take j).prod x y
  accept : Port → Owner m → Label → Label → Bool
  reverse : Equiv.Perm Port
  involution : ∀ i, reverse (reverse i) = i
  inverse_move : ∀ i, move (reverse i) = (move i).symm
  reverse_test : ∀ i x c d, accept (reverse i) (move i x) d c = accept i x c d

variable {b : ℕ}

end Lax956329.Hierarchy
end

-- Lax956329.QueryCircuit
section
namespace Lax956329.QueryCircuit

open Hierarchy

abbrev Pos := Fin 22

abbrev Vector := Pos → Bool

abbrev Gate := Vector × Pos

end Lax956329.QueryCircuit
end

-- Lax956329.TesterDistance
section
namespace Lax956329
end Lax956329

namespace Lax956329.TesterDistance
end Lax956329.TesterDistance
end

-- Lax956329.UniversalTester
section
namespace Lax956329.UniversalTester.Site.read
end Lax956329.UniversalTester.Site.read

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

namespace Lax956329.Amplification.Schedule
end Lax956329.Amplification.Schedule
end

-- Lax956329.OneRound
section
namespace Lax956329.OneRound
end Lax956329.OneRound
end

-- Lax956329.OccurrenceLayout
section
namespace Lax956329.OccurrenceLayout.Pattern
end Lax956329.OccurrenceLayout.Pattern

namespace Lax956329.OccurrenceLayout.number
end Lax956329.OccurrenceLayout.number

namespace Lax956329.OccurrenceLayout

open Hierarchy OneRound

def walk {b : ℕ} (S : System b) : List Port → Equiv.Perm (Owner S.m)
  | [] => Equiv.refl _
  | i :: is => (S.move i).trans (walk S is)

end Lax956329.OccurrenceLayout
end

-- Lax956329.WalkPower
section
namespace Lax956329.WalkPower

open Hierarchy Amplification OccurrenceLayout

def bad {b a d : ℕ} (S : System b) (word : Fin d → List Port)
    (test : Fin d → Owner S.m → Fin a → Fin a → Bool) (σ : Owner S.m → Fin a) : ℕ :=
  (Finset.univ.filter (fun z : Owner S.m × Fin d =>
    test z.2 z.1 (σ z.1) (σ (walk S (word z.2) z.1)) = false)).card

end Lax956329.WalkPower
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

def Network.read {b : ℕ} (N : Network) (S : System b) (τ : N.Var → Owner S.m → Label)
    (e : N.Edge) (k : Bool) (x : Owner S.m) := τ (N.var e k) (walk S (N.route e k) x)

def Network.failed {b : ℕ} (N : Network) (S : System b) (test : N.Edge → Owner S.m → Label → Label → Bool)
    (τ : N.Var → Owner S.m → Label) := ∑ x : Owner S.m, ∑ e : N.Edge,
      if test e x (N.read S τ e false x) (N.read S τ e true x) = false then 1 else 0

/-- There are two checks for every pair of a 22-bit pattern and a read position. -/
abbrev CheckIndex := QueryCircuit.Gate × Bool

noncomputable def cost := Fintype.card CheckIndex

axiom reduction {a d : ℕ} (ha : 0<a) (hd : 0<d) (word : Fin d → List Port) :
    ∃ N : Network, ∃ coins : ℕ, 0 < coins ∧ Fintype.card N.Edge = d*coins*cost ∧
    ∀ {b : ℕ} (S : System b) (p : Fin d → Owner S.m → Fin a → Fin a → Bool),
      ∃ test : N.Edge → Owner S.m → Label → Label → Bool,
        ((∃ σ : Owner S.m → Fin a, ∀ i x, p i x (σ x) (σ (walk S (word i) x))=true) →
          ∃ τ, ∀ e x, test e x (N.read S τ e false x) (N.read S τ e true x)=true) ∧
        ∀ τ, ∃ σ, coins*WalkPower.bad S word p σ ≤ 32*N.failed S test τ

end Lax956329.TestComposition
end
