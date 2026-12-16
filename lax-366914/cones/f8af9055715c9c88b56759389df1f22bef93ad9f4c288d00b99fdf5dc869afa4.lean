-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Convex.Segment
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Connectivity.Connected
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Image
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Fintype.Fin
import Mathlib.Data.Fintype.Option
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Real.Basic
import Mathlib.Order.ConditionallyCompleteLattice.Basic
import Mathlib.Order.Lattice.Nat

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime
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

-- Lax783278.ArcKayles
section
namespace Lax783278.ArcKayles
end Lax783278.ArcKayles
end

-- Lax783278.Grundy
section
namespace Lax783278.Grundy

open ArcKayles

/-- The least natural number not in the finite set `S`. -/
noncomputable def mex (S : Finset ℕ) : ℕ := sInf {n : ℕ | n ∉ S}

end Lax783278.Grundy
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

abbrev Edge (n : ℕ) := Fin n × Fin n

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

/-- Every outgoing branch carries its chosen arc. The children are indexed
by legal moves, so no arbitrary ordering of siblings enters tree equality. -/
inductive Tree (n : ℕ) where
  | leaf
  | node (moves : Finset (Edge n)) (child : (e : Edge n) → e ∈ moves → Tree n)

/-- A terminal node is always a leaf, regardless of unused rounds. -/
def Tree.branch {n : ℕ} (moves : Finset (Edge n)) (child : Edge n → Tree n) : Tree n :=
  if moves = ∅ then .leaf else .node moves (fun e _ => child e)

/-- At each branching node take the mex of all child values. -/
noncomputable def Tree.value {n : ℕ} : Tree n → ℕ :=
  Tree.rec (motive := fun _ => ℕ) 0 (fun labels _ childValues =>
    Lax783278.Grundy.mex (labels.attach.image fun e => childValues e.val e.property))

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

end Lax366914.Construction
end

-- Lax366914.NodeKayles
section
namespace Lax366914.NodeKayles

open scoped Classical

variable {V : Type}

/-- The surviving vertices after choosing a legal vertex v. -/
noncomputable def move (G : SimpleGraph V) (S : Finset V) (v : V) : Finset V :=
  S.filter fun w => w ≠ v ∧ ¬ G.Adj v w

/-- Normal play with at most the indicated number of moves remaining. -/
def WinningAfter (G : SimpleGraph V) : ℕ → Finset V → Prop
  | 0, _ => False
  | rounds + 1, S => ∃ v ∈ S, ¬ WinningAfter G rounds (move G S v)

/-- The value after the specified number of rounds of backward induction. -/
noncomputable def valueAfter (G : SimpleGraph V) : ℕ → Finset V → ℕ
  | 0, _ => 0
  | rounds + 1, S =>
      Lax783278.Grundy.mex (S.image fun v => valueAfter G rounds (move G S v))

/-- The Sprague–Grundy value of the position. -/
noncomputable def value (G : SimpleGraph V) (S : Finset V) : ℕ :=
  valueAfter G S.card S

end Lax366914.NodeKayles
end

-- Lax366914.History
section
namespace Lax366914.History

open Geography Construction

open scoped Classical

variable (G : Input) (c : Fin G.n → Bool) (a : Arc G)

/-- Legality is checked before each ordinary deletion. -/
def LegalFrom : Finset (Vertex G) → List (Vertex G) → Prop
  | _, [] => True
  | S, v :: rest =>
      v ∈ S ∧ LegalFrom (NodeKayles.move (network G c a) S v) rest

def Legal (H : List (Vertex G)) : Prop :=
  LegalFrom G c a (live G c) H

/-- The full position, with any surviving path fragments still present. -/
noncomputable def remaining (H : List (Vertex G)) : Finset (Vertex G) :=
  H.foldl (NodeKayles.move (network G c a)) (live G c)

noncomputable def record (H : List (Vertex G)) : Finset (Arc G) :=
  Finset.univ.filter fun e => Sum.inl (some e) ∈ H

def Entered (R : Finset (Arc G)) (u : Fin G.n) : Prop :=
  u = G.start ∨ ∃ e ∈ R, e.2 = u

noncomputable def intact (S : Finset (Vertex G)) : Finset (Path G) :=
  Finset.univ.filter fun i =>
    present G c i ∧
    ∀ k : Fin 68, k.val < lengthOf (weight G c i) → Sum.inr (i, k) ∈ S

noncomputable def core (S : Finset (Vertex G)) : Finset (Vertex G) :=
  S.filter fun v =>
    match v with
    | .inl _ => True
    | .inr (i, _) => i ∈ intact G c S

noncomputable def K (H : List (Vertex G)) : Finset (Vertex G) :=
  core G c (remaining G c a H)

noncomputable def B (S : Finset (Vertex G)) : ℕ :=
  total G c (intact G c S)

noncomputable def charge (S : Finset (Vertex G)) (e : Arc G) : ℕ :=
  total G c ((intact G c S).filter fun i => attached G i (some e))

def Supported (S : Finset (Vertex G)) (R : Finset (Arc G)) (e : Arc G) : Prop :=
  Sum.inl (some e) ∈ S ∧ Entered G R e.1

def Admissible (H : List (Vertex G)) : Prop :=
  ∀ e f, Supported G (K G c a H) (record G H) e →
    Supported G (K G c a H) (record G H) f → e.1 = f.1

end Lax366914.History
end

-- Lax366914.Restricted
section
namespace Lax366914.Restricted

open Geography Construction History

open scoped Classical

variable (G : Input) (c : Fin G.n → Bool) (a : Arc G)

noncomputable def choices (S : Finset (Vertex G)) : Finset (Arc G) :=
  Finset.univ.filter fun e => Sum.inl (some e) ∈ S ∧ charge G c S e = 0

noncomputable def branches : ℕ → Finset (Vertex G) → Tree G.n
  | 0, _ => .leaf
  | rounds + 1, S =>
      Tree.branch (choices G c S) fun e =>
        branches rounds (NodeKayles.move (network G c a) S (Sum.inl (some e)))

noncomputable def game (S : Finset (Vertex G)) : Tree G.n :=
  branches G c a S.card S

noncomputable def g (S : Finset (Vertex G)) : ℕ :=
  Tree.value (game G c a S)

end Lax366914.Restricted
end

-- Lax366914.Identity
section
namespace Lax366914.Identity

open Geography Construction History Restricted

variable (G : Input) (c : Fin G.n → Bool) (a : Arc G)

axiom core_value : Valid G → Bipartition G c → StartArc G a →
    ∀ H : List (Vertex G), Legal G c a H → Admissible G c a H →
      NodeKayles.value (network G c a) (K G c a H) =
        B G c (K G c a H) ^^^ g G c a (K G c a H)

end Lax366914.Identity
end
