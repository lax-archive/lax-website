-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Convex.Segment
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Connectivity.Connected
import Mathlib.Combinatorics.SimpleGraph.Finite
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Image
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.Fin
import Mathlib.Data.Fintype.Option
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Nat.Log
import Mathlib.Data.Real.Basic
import Mathlib.Order.ConditionallyCompleteLattice.Basic
import Mathlib.Order.Lattice.Nat

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime

/-- A finite binary string. -/
abbrev Word := List Bool

end Lax434930.PolynomialTime
end

-- Lax68.StraightLineDrawings
section
set_option autoImplicit false

namespace Lax68.StraightLineDrawings

abbrev Point := ℝ × ℝ

structure StraightLineDrawing {V : Type*} (G : SimpleGraph V) where
  point : V → Point
  injective : Function.Injective point
  noVertexOnEdge :
    ∀ {a b c : V},
      G.Adj a b →
      c ≠ a →
      c ≠ b →
      point c ∉ segment ℝ (point a) (point b)
  disjointEdges :
    ∀ {a b c d : V},
      G.Adj a b →
      G.Adj c d →
      Disjoint ({a, b} : Set V) ({c, d} : Set V) →
      Disjoint
        (segment ℝ (point a) (point b))
        (segment ℝ (point c) (point d))

def HasStraightLineDrawing {V : Type*} (G : SimpleGraph V) : Prop :=
  Nonempty (StraightLineDrawing G)

end Lax68.StraightLineDrawings
end

-- Lax68.Planar
section
set_option autoImplicit false

namespace Lax68.Planar

/-- Existence of a crossing-free straight-line drawing in the real plane. -/
def IsPlanar {V : Type*} (G : SimpleGraph V) : Prop :=
  StraightLineDrawings.HasStraightLineDrawing G

end Lax68.Planar
end

-- Lax366914.Geography
section
namespace Lax366914.Geography

open scoped Classical

open Lax434930.PolynomialTime

structure Input where
  n : ℕ
  arc : Fin n → Fin n → Prop
  start : Fin n

def underlying (G : Input) : SimpleGraph (Fin G.n) :=
  SimpleGraph.fromRel G.arc

def Bipartition (G : Input) (c : Fin G.n → Bool) : Prop :=
  ∀ u v, G.arc u v → c u ≠ c v

noncomputable def indegree (G : Input) (v : Fin G.n) : ℕ :=
  (Finset.univ.filter fun u => G.arc u v).card

noncomputable def outdegree (G : Input) (v : Fin G.n) : ℕ :=
  (Finset.univ.filter fun u => G.arc v u).card

def OriginalClass (G : Input) : Prop :=
  Lax68.Planar.IsPlanar (underlying G) ∧
  (∃ c, Bipartition G c) ∧
  ∀ v, indegree G v + outdegree G v ≤ 3

def Valid (G : Input) : Prop :=
  OriginalClass G ∧
  (underlying G).Connected ∧
  (∀ v, indegree G v ≤ 2 ∧ outdegree G v ≤ 2) ∧
  indegree G G.start = 0 ∧ 1 ≤ outdegree G G.start

noncomputable def word (G : Input) : Word :=
  List.replicate G.n true ++ [false] ++
    ((List.finRange G.n).map fun v => decide (v = G.start)) ++
    ((List.finRange G.n).flatMap fun u =>
      (List.finRange G.n).map fun v => decide (G.arc u v))

end Lax366914.Geography
end

-- Lax366914.Construction
section
namespace Lax366914.Construction

open Geography

open scoped Classical

/-- An ordered pair is an action precisely when it is an arc of the input. -/
abbrev Arc (G : Input) := Fin G.n × Fin G.n

def StartArc (G : Input) (a : Arc G) : Prop :=
  G.arc a.1 a.2 ∧ a.1 = G.start

/-- Tags in order are transition, reply, private and balancing. The two
Booleans in the last two alternatives select the weight, false for 4
and true for 8. A pair of opposite arcs gives two transition tags. -/
abbrev Path (G : Input) :=
  (Arc G × Arc G) ⊕ Fin G.n ⊕ (Arc G × Bool) ⊕ Bool

/-- On the left, `some e` is an action and `none` is the extra vertex.
On the right, a path tag and a zero-based position name a path vertex. -/
abbrev Vertex (G : Input) := Option (Arc G) ⊕ (Path G × Fin 68)

def label (color : Bool) : ℕ := if color then 8 else 4

def weight (G : Input) (c : Fin G.n → Bool) : Path G → ℕ
  | .inl (e, _) => label (c e.2)
  | .inr (.inl v) => label (!(c v))
  | .inr (.inr (.inl (_, b))) => label b
  | .inr (.inr (.inr b)) => label b

def lengthOf (w : ℕ) : ℕ := if w = 4 then 13 else 68

def attached (G : Input) : Path G → Option (Arc G) → Prop
  | .inl (e, f), some x => x = e ∨ x = f
  | .inr (.inl v), some x => x.1 = v
  | .inr (.inr (.inl (e, _))), some x => x = e
  | .inr (.inr (.inr _)), none => True
  | _, _ => False

/-- The path set before the private corrections. -/
def basic (G : Input) : Path G → Prop
  | .inl (e, f) => G.arc e.1 e.2 ∧ G.arc f.1 f.2 ∧ e.2 = f.1
  | .inr (.inl v) => (∃ u, G.arc u v) ∧ ∃ w, G.arc v w
  | _ => False

/-- XOR is parity in each of the two weight classes. Each path is
counted once, regardless of the number of attachments. -/
noncomputable def total (G : Input) (c : Fin G.n → Bool) (S : Finset (Path G)) : ℕ :=
  4 * ((S.filter (fun i => weight G c i = 4)).card % 2) +
  8 * ((S.filter (fun i => weight G c i = 8)).card % 2)

def desired (G : Input) (c : Fin G.n → Bool) (e : Arc G) : ℕ :=
  if e.1 = G.start then 0 else label (c e.1)

noncomputable def correction (G : Input) (c : Fin G.n → Bool) (e : Arc G) : ℕ :=
  total G c (Finset.univ.filter (fun i => basic G i ∧ attached G i (some e))) ^^^
    desired G c e

def hasBit (w : ℕ) (b : Bool) : Prop :=
  w.testBit (if b then 3 else 2) = true

noncomputable def beforeBalance (G : Input) (c : Fin G.n → Bool) : Path G → Prop
  | .inr (.inr (.inl (e, b))) => G.arc e.1 e.2 ∧ hasBit (correction G c e) b
  | i => basic G i

noncomputable def imbalance (G : Input) (c : Fin G.n → Bool) : ℕ :=
  total G c (Finset.univ.filter (beforeBalance G c))

noncomputable def present (G : Input) (c : Fin G.n → Bool) : Path G → Prop
  | .inr (.inr (.inr b)) => hasBit (imbalance G c) b
  | i => beforeBalance G c i

noncomputable def inUse (G : Input) (c : Fin G.n → Bool) : Vertex G → Prop
  | .inl (some e) => G.arc e.1 e.2
  | .inl none => imbalance G c ≠ 0
  | .inr (i, k) => present G c i ∧ k.val < lengthOf (weight G c i)

noncomputable def live (G : Input) (c : Fin G.n → Bool) : Finset (Vertex G) :=
  Finset.univ.filter (inUse G c)

/-- One orientation suffices for each edge. The graph constructor takes
the symmetric closure and excludes self-loops. -/
def link (G : Input) (a : Arc G) : Vertex G → Vertex G → Prop
  | .inl (some e), .inl (some f) => e.1 = f.1 ∨ e.2 = f.2
  | .inl none, .inl (some e) => e = a
  | .inr (i, _), .inl t => attached G i t
  | .inr (i, k), .inr (j, l) => i = j ∧ k.val + 1 = l.val
  | _, _ => False

noncomputable def network (G : Input) (c : Fin G.n → Bool) (a : Arc G) :
    SimpleGraph (Vertex G) :=
  SimpleGraph.fromRel (fun x y => inUse G c x ∧ inUse G c y ∧ link G a x y)

noncomputable def inducedNetwork (G : Input) (c : Fin G.n → Bool) (a : Arc G) :
    SimpleGraph {x : Vertex G // x ∈ live G c} :=
  (network G c a).induce (↑(live G c) : Set (Vertex G))

end Lax366914.Construction
end

-- Lax783278.Encoding
section
namespace Lax783278.Encoding

open scoped Classical

open Lax434930.PolynomialTime

structure Graph where
  vertices : ℕ
  graph : SimpleGraph (Fin vertices)

noncomputable def graphWord (G : Graph) : Word :=
  List.replicate G.vertices true ++ [false] ++
    (List.finRange G.vertices).flatMap fun u =>
      (List.finRange G.vertices).map fun v => decide (G.graph.Adj u v)

end Lax783278.Encoding
end

-- Lax434930.SpaceMachines
section
set_option backward.isDefEq.respectTransparency false

namespace Lax434930.SpaceMachines

open PolynomialTime

/-- The input alphabet, with two distinct endmarkers. -/
inductive InputSymbol
  | leftEnd
  | bit (value : Bool)
  | rightEnd
  deriving DecidableEq, Fintype

/-- An elementary head movement, including staying in place. -/
inductive Move
  | left
  | stay
  | right
  deriving DecidableEq, Fintype

/-- One local transition: change state, write a work symbol, and move the heads. -/
structure Action (Γ Q : Type) where
  state : Q
  write : Γ
  inputMove : Move
  workMove : Move

/-- The complete finite description of a possibly nondeterministic machine. -/
structure Machine where
  Γ : Type
  Q : Type
  [alphabet : Fintype Γ]
  [control : Fintype Q]
  blank : Γ
  start : Q
  transition : Q → InputSymbol → Γ → Finset (Action Γ Q)
  accept : Q → Bool

attribute [instance] Machine.alphabet Machine.control

end Lax434930.SpaceMachines
end

-- Lax366914.Reduction
section
namespace Lax366914.Reduction

open Lax434930.PolynomialTime Lax783278.Encoding

open Geography Construction

def Implements (f : Word → Word) : Prop :=
  ∀ I : Input, Valid I →
    ∃ (b : Fin I.n → Bool) (e : Arc I) (H : Graph),
      Bipartition I b ∧ StartArc I e ∧ graphWord H = f (word I) ∧
        Nonempty ((inducedNetwork I b e).Iso H.graph)

axiom polynomialReduction : ∃ f : Word → Word,
    Nonempty (Turing.TM2ComputableInPolyTime id id f) ∧ Implements f

end Lax366914.Reduction
end
