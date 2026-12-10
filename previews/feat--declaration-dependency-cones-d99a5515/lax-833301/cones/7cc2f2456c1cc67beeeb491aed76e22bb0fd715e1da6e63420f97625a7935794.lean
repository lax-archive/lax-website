-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Maps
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
namespace Lax833301.Schedules.Template.Good
end Lax833301.Schedules.Template.Good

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

noncomputable def Template.frontier (T : Template) (time : T.Event → ℕ) (z : ℕ) : ℕ := by
  classical
  exact (Finset.univ.filter (fun u => time u ≤ z ∧
    ∃ v, z < time v ∧ v ≠ Sum.inl T.collector ∧ T.arc u v)).card

end Lax833301.Schedules
end

-- Lax833301.Expansion
section
namespace Lax833301.Expansion

open Schedules

def Event (T : Template) : ℕ → Type
  | 0 => Bool
  | d+1 => T.Fixed ⊕ (T.Probe × Event T d)

def Interval (T : Template) : ℕ → Type
  | 0 => Unit
  | d+1 => T.Blocker ⊕ (T.Probe × Interval T d)

def Coord : ℕ → Type
  | 0 => Unit
  | d+1 => Kind × Coord d

def terminal (T : Template) : (d : ℕ) → Bool → Event T d
  | 0, endPoint => endPoint
  | _+1, endPoint => Sum.inl (if endPoint then T.exit else T.entry)

def endpoint (T : Template) : (d : ℕ) → Interval T d → Bool → Event T d
  | 0, _, e => e
  | _+1, .inl i, e => Sum.inl (if e then T.closing i else T.opening i)
  | d+1, .inr (p,i), e => Sum.inr (p, endpoint T d i e)

def uses (T : Template) : (d : ℕ) → Interval T d → Coord d → Prop
  | 0, _, _ => True
  | _+1, .inl i, (r,_) => T.color i = r
  | d+1, .inr (p,i), (r,q) => T.test p = r ∧ uses T d i q

def port (T : Template) (d : ℕ) (e : T.Event) (last : Bool) : Event T (d+1) :=
  match e with
  | .inl v => Sum.inl v
  | .inr p => Sum.inr (p, terminal T d last)

def arc (T : Template) : (d : ℕ) → Event T d → Event T d → Prop
  | 0, a, b => a = false ∧ b = true
  | d+1, a, b =>
    (∃ u v, T.arc u v ∧ a = port T d u true ∧ b = port T d v false) ∨
    ∃ p x y, arc T d x y ∧ a = Sum.inr (p,x) ∧ b = Sum.inr (p,y)

abbrev Clock (T : Template) (d : ℕ) := Event T d → ℕ

def child {T : Template} {d : ℕ} (f : Clock T (d+1)) (p : T.Probe) : Clock T d :=
  fun x => f (Sum.inr (p,x))

/-- Respect the local arcs and keep every copy between its entry and exit. -/
def Legal (T : Template) : (d : ℕ) → Clock T d → Prop
  | 0, f => f false < f true
  | d+1, f =>
    (∀ p, Legal T d (child f p)) ∧
    (∀ u v, T.arc u v → f (port T d u true) < f (port T d v false)) ∧
    ∀ x, f (terminal T (d+1) false) ≤ f x ∧ f x ≤ f (terminal T (d+1) true)

noncomputable def load (T : Template) : (d : ℕ) → Clock T d → ℕ → Coord d → ℕ
  | 0, f, z, _ => if f false ≤ z ∧ z < f true then 1 else 0
  | d+1, f, z, (r,q) =>
    T.count (fun v => f (Sum.inl v)) z (fun i => T.color i = r) +
    ∑ p : T.Probe, if T.test p = r then load T d (child f p) z q else 0

end Lax833301.Expansion
end

-- Lax833301.Realization
section
namespace Lax833301.Realization

open Schedules Expansion

abbrev Bits (t : ℕ) := Fin t → Bool

abbrev Group (t : ℕ) := Fin t × Fin t

abbrev Node (T : Template) (d : ℕ) := Event T d ⊕ Interval T d

abbrev Vertex (T : Template) (d t : ℕ) :=
  (Node T d × Fin t × Bits t) ⊕ (Coord d × Fin t) ⊕ (Interval T d × Group t × Bits t)

def nodeArc {T : Template} {d : ℕ} : Node T d → Node T d → Prop
  | .inl u, .inl v => arc T d u v
  | .inl u, .inr i => u = endpoint T d i true
  | _, _ => False

def code {t : ℕ} (k : Group t) (j : Fin t) : Bool :=
  (k.1.val * t + k.2.val + 1).testBit j.val

def edge {T : Template} {d t : ℕ} : Vertex T d t → Vertex T d t → Prop
  | .inl (u,j,_), .inl (v,_,x) => nodeArc u v ∧ x j = true
  | .inr (.inr (i,k,_)), .inl (.inl v,_,y) => v = endpoint T d i false ∧ y k.1 = true
  | .inr (.inr (i,k,_)), .inl (.inr i',j,_) => i = i' ∧ code k j = true
  | .inr (.inr (i,_,x)), .inr (.inl (q,j)) => uses T d i q ∧ x j = true
  | _, _ => False

def graph (T : Template) (d t : ℕ) : SimpleGraph (Vertex T d t) :=
  SimpleGraph.fromRel edge

end Lax833301.Realization
end

-- Lax183560.PathDecomposition
section
namespace Lax183560.PathDecomposition

/-- A path decomposition indexed by a finite linear order. -/
structure PathDecomposition {V : Type} (G : SimpleGraph V) where
  length : ℕ
  bag : Fin length → Finset V
  vertex_mem_bag : ∀ v : V, ∃ i, v ∈ bag i
  edge_mem_bag : ∀ ⦃u v : V⦄, G.Adj u v →
    ∃ i, u ∈ bag i ∧ v ∈ bag i
  bag_indices_interval : ∀ v : V, ∀ i j l : Fin length,
    (i ≤ j ∧ j ≤ l ∧ v ∈ bag i ∧ v ∈ bag l) → v ∈ bag j

end Lax183560.PathDecomposition
end

-- Lax228581.TwinWidth
section
namespace Lax228581.TwinWidth

/-- Two vertex sets are homogeneous in `G`: either every pair of vertices
across them is adjacent, or none is. -/
def Homogeneous {V : Type} (G : SimpleGraph V) (A B : Finset V) : Prop :=
  (∀ a ∈ A, ∀ b ∈ B, G.Adj a b) ∨ (∀ a ∈ A, ∀ b ∈ B, ¬ G.Adj a b)

/-- The red degree of a part `A` in a family of parts `P`: the number of
other parts of `P` that are not homogeneous with `A`. -/
noncomputable def redDegree {V : Type} (G : SimpleGraph V)
    (P : Finset (Finset V)) (A : Finset V) : ℕ :=
  {B | B ∈ P ∧ B ≠ A ∧ ¬ Homogeneous G A B}.ncard

/-- The partition of a finite vertex type into singletons. -/
def singletonPartition (V : Type) [Fintype V] [DecidableEq V] :
    Finset (Finset V) :=
  Finset.univ.image fun v : V => ({v} : Finset V)

/-- A partition sequence of `G` in which every part has red degree at most
`d`: starting from the singleton partition, each step merges two parts into
one, until a single part remains. -/
structure PartitionSequence {V : Type} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) (d : ℕ) where
  /-- The number of merge steps. -/
  stepCount : ℕ
  /-- The partition after each number of merge steps. -/
  partition : ℕ → Finset (Finset V)
  /-- The sequence starts at the singleton partition. -/
  starts : partition 0 = singletonPartition V
  /-- The sequence ends with a single part. -/
  ends : (partition stepCount).card ≤ 1
  /-- Each step merges two distinct parts into one and keeps all other
  parts. -/
  step_merges :
    ∀ i, i < stepCount → ∃ A ∈ partition i, ∃ B ∈ partition i, A ≠ B ∧
      partition (i + 1) = insert (A ∪ B) (((partition i).erase A).erase B)
  /-- Every part of every partition in the sequence has red degree at most
  `d`. -/
  redDegree_le :
    ∀ i, i ≤ stepCount → ∀ ⦃A⦄, A ∈ partition i →
      redDegree G (partition i) A ≤ d

/-- `G` has a partition sequence in which every part has red degree at most
`d`. -/
def HasTwinWidthAtMost {V : Type} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) (d : ℕ) : Prop :=
  Nonempty (PartitionSequence G d)

/-- The twin-width of a finite simple graph: the least `d` such that the
graph has a partition sequence in which every part has red degree at most
`d`. -/
noncomputable def twinWidth {V : Type} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) : ℕ :=
  sInf {d | HasTwinWidthAtMost G d}

end Lax228581.TwinWidth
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
namespace Lax833301.Instances

open Lax183560.PathDecomposition Lax228581.TwinWidth Lax434930.PolynomialTime

open Lax434930.NondeterministicPolynomialTime

structure Input where
  n : ℕ
  graph : SimpleGraph (Fin n)
  path : PathDecomposition graph

end Lax833301.Instances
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

-- Lax833301.GraphOutput
section
namespace Lax833301.GraphOutput

open Schedules ThreePartition Tracks Instances Lax434930.PolynomialTime

def Represents (I : Instance) (d t : ℕ) (J : Input) : Prop :=
  Nonempty (J.graph ≃g Realization.graph (template I) d t)

end Lax833301.GraphOutput
end

-- Lax833301.SerialOrder
section
namespace Lax833301.SerialOrder

open Schedules Expansion

def radix (T : Template) (time : T.Event → ℕ) := 2 + ∑ e, time e

def length (T : Template) (time : T.Event → ℕ) (d : ℕ) := (radix T time)^(d+1)

def run (T : Template) (time : T.Event → ℕ) : (d : ℕ) → ℕ → Clock T d
  | 0, a => fun (e : Bool) => if e then a+1 else a
  | d+1, a => Sum.elim (fun v => a + time (.inl v) * length T time d)
      (fun (p,v) => run T time d (a + time (.inr p) * length T time d) v)

noncomputable def total (T : Template) : (d : ℕ) → Clock T d → ℕ → ℕ
  | 0, f, z => if f false ≤ z ∧ z < f true then 1 else 0
  | d+1, f, z => T.count (fun v => f (.inl v)) z (fun _ => True) +
      ∑ p : T.Probe, total T d (child f p) z

end Lax833301.SerialOrder
end

-- Lax833301.ContractionBounds
section
namespace Lax833301.ContractionBounds

open Schedules Expansion Tracks ThreePartition Instances GraphOutput Lax228581.TwinWidth

axiom contract (d B : ℕ) (hd : 0 < d) : ∃ A : ℕ,
  ∀ (I : Instance) (time : (template I).Event → ℕ),
  Function.Injective time → (template I).Respects time →
  (∀ z, (template I).frontier time z ≤ B) →
  let order := SerialOrder.run (template I) time d 0
  Legal (template I) d order → (∀ z q, load (template I) d order z q ≤ 11) →
  (∀ z, SerialOrder.total (template I) d order z ≤ 11*d+1) →
  ∀ (t : ℕ) (J : Input), 0 < t → t^2 < 2^t → Represents I d t J →
    twinWidth J.graph ≤ 11*t^2 + A*t

end Lax833301.ContractionBounds
end
