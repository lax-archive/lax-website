-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Nat.Log
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card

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

end Lax833301.Schedules
end

-- Lax833301.Expansion
section
namespace Lax833301.Expansion.Legal
end Lax833301.Expansion.Legal

namespace Lax833301.Expansion.load
end Lax833301.Expansion.load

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

noncomputable instance eventFinite (T : Template) (d : ℕ) : Fintype (Event T d) := by
  induction d with
  | zero => exact inferInstanceAs (Fintype Bool)
  | succ d ih => exact inferInstanceAs (Fintype (T.Fixed ⊕ (T.Probe × Event T d)))

noncomputable instance intervalFinite (T : Template) (d : ℕ) : Fintype (Interval T d) := by
  induction d with
  | zero => exact inferInstanceAs (Fintype Unit)
  | succ d ih => exact inferInstanceAs (Fintype (T.Blocker ⊕ (T.Probe × Interval T d)))

instance coordFinite (d : ℕ) : Fintype (Coord d) := by
  induction d with
  | zero => exact inferInstanceAs (Fintype Unit)
  | succ d ih => exact inferInstanceAs (Fintype (Kind × Coord d))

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

-- Lax833301.PathBags
section
namespace Lax833301.PathBags

open Schedules Expansion Realization Lax183560.PathDecomposition

def skeleton (T : Template) (d : ℕ) := SimpleGraph.fromRel fun u v =>
  arc T d u v ∨ ∃ i, u = endpoint T d i false ∧ v = endpoint T d i true

def near {T : Template} {d : ℕ} (S : Finset (Event T d)) (i : Interval T d) : Prop :=
  endpoint T d i false ∈ S ∨ endpoint T d i true ∈ S

def occurs {T : Template} {d t : ℕ} (S : Finset (Event T d)) : Vertex T d t → Prop
  | .inl (.inl v,_,_) => v ∈ S
  | .inl (.inr i,_,_) => near S i
  | .inr (.inl _) => True
  | .inr (.inr (i,_,_)) => near S i

noncomputable def bag {T : Template} {d t : ℕ} (S : Finset (Event T d)) :
    Finset (Vertex T d t) := by classical exact Finset.univ.filter (occurs S)

end Lax833301.PathBags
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
namespace Lax434930.PolynomialTime

/-- A finite binary string. -/
abbrev Word := List Bool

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

namespace Lax429075.Encoding

open CNF Lax434930.PolynomialTime

def encodeNat (n : ℕ) : Word := List.replicate n true ++ [false]

end Lax429075.Encoding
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
namespace Lax833301.Instances.Input
end Lax833301.Instances.Input

namespace Lax833301.Instances

open Lax183560.PathDecomposition Lax228581.TwinWidth Lax434930.PolynomialTime

open Lax434930.NondeterministicPolynomialTime

abbrev Poly (f : Word → Word) := Nonempty (Turing.TM2ComputableInPolyTime id id f)

noncomputable def encode {n : ℕ} (G : SimpleGraph (Fin n)) (m : ℕ)
    (bags : Fin m → Finset (Fin n)) : Word := by
  classical
  exact Lax429075.Encoding.encodeNat n ++
    (List.ofFn fun i => List.ofFn fun j => decide (G.Adj i j)).flatten ++
    Lax429075.Encoding.encodeNat m ++
    (List.ofFn fun i => List.ofFn fun v : Fin n => decide (v ∈ bags i)).flatten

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

def Instance.bits (I : Instance) : Word :=
  encodeNat I.m ++ encodeNat I.b ++ (List.ofFn (fun i => encodeNat (I.size i))).flatten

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

-- Lax833301.SkeletonOutput
section
namespace Lax833301.SkeletonOutput

open Schedules Expansion Realization ThreePartition Tracks Instances PathBags

open Lax183560.PathDecomposition Lax434930.PolynomialTime

noncomputable def preimageBag {V : Type} {n : ℕ} (e : Fin n ≃ V) (S : Finset V) : Finset (Fin n) := by
  classical exact Finset.univ.filter (fun v => e v ∈ S)

axiom encode_graph (d t : ℕ) (hd : 0 < d) (ht : 0 < t) :
  ∃ h : ℕ, ∃ F : Word → Word, Poly F ∧ ∀ I : Instance,
    ∃ D : PathDecomposition (skeleton (template I) d), (∀ j, (D.bag j).card ≤ h) ∧
    ∃ n : ℕ, ∃ e : Fin n ≃ Vertex (template I) d t,
      F I.bits = encode ((graph (template I) d t).comap e) D.length
        (fun j => preimageBag e (bag (D.bag j)))

end Lax833301.SkeletonOutput
end
