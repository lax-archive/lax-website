-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Nat.Log
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card

-- Lax833301.Schedules
section
namespace Lax833301.Schedules

abbrev Kind := Fin 7

structure Template where
  Fixed : Type
  Probe : Type
  Blocker : Type
  [fixedFinite : Fintype Fixed]
  [probeFinite : Fintype Probe]
  [blockerFinite : Fintype Blocker]
  entry : Fixed
  exit : Fixed
  collector : Fixed
  opening : Blocker → Fixed
  closing : Blocker → Fixed
  color : Blocker → Kind
  test : Probe → Kind
  arc : Fixed ⊕ Probe → Fixed ⊕ Probe → Prop

attribute [instance] Template.fixedFinite Template.probeFinite Template.blockerFinite

abbrev Template.Event (T : Template) := T.Fixed ⊕ T.Probe

def Template.Respects (T : Template) (time : T.Event → ℕ) : Prop :=
  ∀ u v, T.arc u v → time u < time v

def Template.Active (T : Template) (f : T.Fixed → ℕ) (i : T.Blocker) (z : ℕ) : Prop :=
  f (T.opening i) ≤ z ∧ z < f (T.closing i)

noncomputable def Template.count (T : Template) (f : T.Fixed → ℕ) (z : ℕ)
    (keep : T.Blocker → Prop) : ℕ := by
  classical
  exact (Finset.univ.filter (fun i => T.Active f i z ∧ keep i)).card

def Template.Succeeds (T : Template) (time : T.Event → ℕ) : Prop :=
  ∀ p i, T.color i = T.test p → ¬ T.Active (time ∘ Sum.inl) i (time (.inr p))

noncomputable def Template.frontier (T : Template) (time : T.Event → ℕ) (z : ℕ) : ℕ := by
  classical
  exact (Finset.univ.filter (fun u => time u ≤ z ∧
    ∃ v, z < time v ∧ v ≠ Sum.inl T.collector ∧ T.arc u v)).card

structure Template.Good (T : Template) (B : ℕ) (time : T.Event → ℕ) : Prop where
  respects : T.Respects time
  injective : Function.Injective time
  spanned : ∀ e, time (.inl T.entry) ≤ time e ∧ time e ≤ time (.inl T.exit)
  succeeds : T.Succeeds time
  load : ∀ z, T.count (time ∘ Sum.inl) z (fun _ => True) ≤ 11
  boundary : ∀ z, T.frontier time z ≤ B

end Lax833301.Schedules
end

-- Lax183560.PathDecomposition
section
namespace Lax183560
end Lax183560

namespace Lax183560.PathDecomposition
end Lax183560.PathDecomposition

namespace Lax183560.PathDecomposition.PathDecomposition
end Lax183560.PathDecomposition.PathDecomposition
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

-- Lax434930.NondeterministicPolynomialTime
section
namespace Lax434930.NondeterministicPolynomialTime
end Lax434930.NondeterministicPolynomialTime
end

-- Lax833301.Instances
section
namespace Lax833301
end Lax833301

namespace Lax833301.Instances
end Lax833301.Instances

namespace Lax833301.Instances.Input
end Lax833301.Instances.Input
end

-- Lax833301.ThreePartition
section
namespace Lax833301.ThreePartition

open Lax434930.PolynomialTime Lax434930.NondeterministicPolynomialTime

open Lax429075.Encoding Instances

structure Instance where
  m : ℕ
  b : ℕ
  nonempty : 0 < m
  size : Fin (3*m) → ℕ
  small : ∀ i, 2 * size i < b
  large : ∀ i, b < 4 * size i
  total : ∑ i, size i = m * b

def Instance.Positive (I : Instance) : Prop :=
  ∃ bin : Fin (3*I.m) → Fin I.m, ∀ j,
    (Finset.univ.filter fun i => bin i = j).card = 3 ∧
    (∑ i ∈ Finset.univ.filter (fun i => bin i = j), I.size i) = I.b

end Lax833301.ThreePartition
end

-- Lax833301.Tracks
section
namespace Lax833301.Tracks

open Schedules ThreePartition

abbrev items (I : Instance) := 3*I.m

def nameLength (I : Instance) := Nat.clog 2 (items I)

abbrev stages (I : Instance) := items I * nameLength I

abbrev slots (I : Instance) := 2*I.m*I.b

abbrev Blocker (I : Instance) := Fin (items I) ⊕ (Fin (stages I + 1) × Fin 4) ⊕ Fin (slots I)

abbrev Fixed (I : Instance) := Fin 4 ⊕ (Fin (stages I) × Bool) ⊕ (Blocker I × Bool)

abbrev Probe (I : Instance) := Fin (items I + 1) ⊕ (Fin (items I) × Fin (nameLength I)) ⊕
  (Σ i : Fin (items I), Fin (2*I.size i))

/-- Natural-number labels used to specify consecutive pairs on the tracks. -/
inductive Label where
  | entry | exit | gate | collector
  | stage (u : ℕ) (endOfStage : Bool)
  | item (i : ℕ) (close : Bool)
  | name (u r : ℕ) (close : Bool)
  | slot (v : ℕ) (close : Bool)
  | boundary (j : ℕ)
  | bit (i u : ℕ)
  | letter (i v : ℕ)
  deriving DecidableEq

def endpoint {I : Instance} (b : Blocker I) (close : Bool) : Label :=
  match b with
  | .inl i => .item i close
  | .inr (.inl (u,r)) => .name u r close
  | .inr (.inr v) => .slot v close

def fixedLabel {I : Instance} : Fixed I → Label
  | .inl j => match j.val with
    | 0 => .entry | 1 => .exit | 2 => .gate | _ => .collector
  | .inr (.inl (u,e)) => .stage u e
  | .inr (.inr (b,c)) => endpoint b c

def probeLabel {I : Instance} : Probe I → Label
  | .inl j => .boundary j
  | .inr (.inl (i,u)) => .bit i u
  | .inr (.inr ⟨i,v⟩) => .letter i v

def nameKind (r : Fin 4) : Kind := ⟨3+r.val, by omega⟩

def color {I : Instance} : Blocker I → Kind
  | .inl _ => 2
  | .inr (.inl (_,r)) => nameKind r
  | .inr (.inr v) => if v.val % 2 = 0 then 1 else 0

def test {I : Instance} : Probe I → Kind
  | .inl _ => 2
  | .inr (.inl (i,u)) =>
    let bit := (i.val.testBit u.val).toNat
    nameKind ⟨2*((u.val+1)%2)+bit, by cases h : i.val.testBit u.val <;> simp [bit,h] <;> omega⟩
  | .inr (.inr ⟨_,v⟩) => if v.val % 2 = 0 then 0 else 1

def itemSize (I : Instance) (i : ℕ) : ℕ :=
  if h : i < items I then I.size ⟨i,h⟩ else 0

/-- The first size blocker of the next bin opens before the common boundary;
the last size blocker of the preceding bin closes after it. -/
def binBoundary (I : Instance) (j k : ℕ) : Prop :=
  0 < j ∧ j < items I ∧ j % 3 = 0 ∧ k = 2*(j/3)*I.b

def crossed (I : Instance) (u r : ℕ) : ℕ :=
  if r/2 = (u % nameLength I + 1) % 2 then r ^^^ 1 else r

/-- Consecutive track events and the additional precedence arcs, tested on
labels of actual events. Indices in labels start at zero. -/
def precedes (I : Instance) : Label → Label → Prop
  | .entry, .slot v false => v = 0
  | .entry, .name u _ false => u = 0
  | .gate, .item _ false => True
  | .item _ true, .collector => True
  | .collector, .boundary j => j = items I
  | .boundary j, .gate => j = 0
  | .item i false, .item k true => i = k
  | .item i false, .bit k u => i = k ∧ u = 0
  | .bit i u, .bit k v => i = k ∧ v = u+1
  | .bit i u, .letter k v => i = k ∧ u+1 = nameLength I ∧ v = 0
  | .letter i v, .letter k w => i = k ∧ w = v+1
  | .letter i v, .item k true => i = k ∧ v+1 = 2*itemSize I i
  | .name u _ false, .boundary j => u = 0 ∧ j = 0
  | .boundary j, .name u _ true => j = items I ∧ u = stages I
  | .name u _ true, .exit => u = stages I
  | .name u r false, .name v s true =>
    (u = v ∧ r = s) ∨ (u = v+1 ∧ s = crossed I v r)
  | .stage u false, .name v _ c => v = if c then u else u+1
  | .name v _ c, .stage u true => v = if c then u else u+1
  | .stage u true, .stage v false => v = u+1 ∧ v % nameLength I ≠ 0
  | .boundary j, .stage u false => u = j * nameLength I
  | .stage u true, .boundary j => u+1 = j * nameLength I
  | .slot v false, .boundary j => (v = 0 ∧ j = 0) ∨ binBoundary I j v
  | .boundary j, .slot v true =>
    (j = items I ∧ v+1 = slots I) ∨ binBoundary I j (v+1)
  | .slot v true, .exit => v+1 = slots I
  | .slot v false, .slot w false => v = 0 ∧ w = 1
  | .slot v false, .slot w true => v = w ∨ v = w+1
  | .slot v true, .slot w false => w = v+2
  | .slot v true, .slot w true => w = v+1 ∧ w+1 = slots I
  | _, _ => False

noncomputable def template (I : Instance) : Template where
  Fixed := Fixed I
  Probe := Probe I
  Blocker := Blocker I
  entry := .inl 0
  exit := .inl 1
  collector := .inl 3
  opening b := .inr (.inr (b,false))
  closing b := .inr (.inr (b,true))
  color := color
  test := test
  arc u v := precedes I (Sum.elim fixedLabel probeLabel u) (Sum.elim fixedLabel probeLabel v)

end Lax833301.Tracks
end

-- Lax833301.BaseSchedule
section
namespace Lax833301.BaseSchedule

open ThreePartition Schedules Tracks

axiom pack : ∃ B : ℕ, ∀ I : Instance, I.Positive →
  ∃ time, (template I).Good B time

end Lax833301.BaseSchedule
end
