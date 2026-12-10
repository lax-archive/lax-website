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

def System.satisfied (S : System b) : Prop :=
  ∃ σ : Owner S.m → Label, ∀ i x, S.accept i x (σ x) (σ (S.move i x)) = true

def System.failed (S : System b) (σ : Owner S.m → Label) : ℕ :=
  ∑ i : Port, (Finset.univ.filter fun x => S.accept i x (σ x) (σ (S.move i x)) = false).card

end Lax956329.Hierarchy
end

-- Lax956329.QueryCircuit
section
namespace Lax956329.QueryCircuit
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

open Hierarchy Amplification Instances Lax434930.PolynomialTime

/-- A modular shear with a constant translation in the first coordinate. -/
def shear (m : ℕ) [NeZero m] (k c : ℕ) : Equiv.Perm (Owner m) where
  toFun z := (z.1+Fin.ofNat m (k*z.2.val+c),z.2)
  invFun z := (z.1-Fin.ofNat m (k*z.2.val+c),z.2)
  left_inv z := Prod.ext (add_sub_cancel_right ..) rfl
  right_inv z := Prod.ext (sub_add_cancel ..) rfl

def vertical (m : ℕ) [NeZero m] (k c : ℕ) : Equiv.Perm (Owner m) :=
  ((Equiv.prodComm _ _).trans (shear m k c)).trans (Equiv.prodComm _ _)

def forward (i : Fin 10) : Port := finSumFinEquiv (Sum.inl i : Fin 10 ⊕ Fin 10)

def backward (i : Fin 10) : Port := finSumFinEquiv (Sum.inr i : Fin 10 ⊕ Fin 10)

def Affine {b : ℕ} (S : System b) : Prop :=
  letI : NeZero S.m := ⟨S.positive.ne'⟩
  (∀ i, S.reverse (forward i) = backward i) ∧
  S.move (forward 2) = shear S.m 2 0 ∧ S.move (forward 3) = shear S.m 2 1 ∧
  S.move (forward 4) = vertical S.m 2 0 ∧ S.move (forward 5) = vertical S.m 2 1 ∧
  S.move (forward 9) = Equiv.refl _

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

end Lax956329.TestComposition
end

-- Lax956329.OccurrenceReduction
section
namespace Lax956329.OccurrenceReduction

open Hierarchy Amplification EqualityTests TestComposition

abbrev Moves := (n : ℕ) → Fin 4 → Equiv.Perm (Owner n)

def Expands (M : Moves) (B : ℕ) : Prop := ∀ n (V : Finset (Owner n)), 2*V.card ≤ n*n →
    V.card ≤ B*boundary (M n) V

axiom reduce (N : Network) (M : Moves) (B : ℕ) (h : Expands M B) :
    ∃ s : ℕ, 0 < s ∧ s*s ≤ 32*Fintype.card N.Edge ∧
    ∀ {b : ℕ} (S : System b), s*s ≤ b →
      ∀ p : N.Edge → Owner S.m → Label → Label → Bool,
      ∃ T : System b, OneRound.Affine T ∧ T.m = s*S.m ∧ T.radices=s::S.radices ∧
        ((∃ τ, ∀ e x, p e x (N.read S τ e false x) (N.read S τ e true x) = true) → T.satisfied) ∧
        ∀ σ, ∃ τ, N.failed S p τ ≤ (1+2*B)*T.failed σ

end Lax956329.OccurrenceReduction
end
