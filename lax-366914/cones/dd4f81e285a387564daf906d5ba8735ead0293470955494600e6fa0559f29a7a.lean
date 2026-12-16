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

/-- A language of finite binary strings. -/
abbrev Language := Set Word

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
end Lax366914.Geography
end

-- Lax366914.Construction
section
namespace Lax366914.Construction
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

/-- A winning strategy for the next player under the ordinary deletion rule. -/
def Winning (G : SimpleGraph V) (S : Finset V) : Prop :=
  WinningAfter G S.card S

end Lax366914.NodeKayles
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

-- Lax366914.Target
section
namespace Lax366914.Target

open scoped Classical

open Lax783278.Encoding Lax434930.PolynomialTime

variable {V : Type} [Fintype V]

def DegreeAtMost (G : SimpleGraph V) (k : ℕ) : Prop :=
  ∀ v : V, (Finset.univ.filter (fun u => G.Adj v u)).card ≤ k

/-- Increasing ranks give the order of deletion. -/
def ThreeDegenerate (G : SimpleGraph V) : Prop :=
  ∃ rank : V → ℕ, Function.Injective rank ∧
    ∀ v : V, (Finset.univ.filter (fun u => G.Adj v u ∧ rank v < rank u)).card ≤ 3

def Eligible (G : SimpleGraph V) : Prop :=
  G.Connected ∧ Lax68.Planar.IsPlanar G ∧ DegreeAtMost G 311 ∧ ThreeDegenerate G

def language : Language :=
  {w | ∃ H : Graph, graphWord H = w ∧ Eligible H.graph ∧
    NodeKayles.Winning H.graph Finset.univ}

end Lax366914.Target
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

/-- Move a head on a semi-infinite tape, keeping it at zero on a leftward exit. -/
def Move.apply : Move → ℕ → ℕ
  | .left, i => i - 1
  | .stay, i => i
  | .right, i => i + 1

/-- Read the immutable input at a head position, including its endmarkers. -/
def readInput (w : Word) : ℕ → InputSymbol
  | 0 => .leftEnd
  | i + 1 => match w[i]? with
    | some b => .bit b
    | none => .rightEnd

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

/-- The two head positions, control state, and work-tape contents. -/
structure Configuration (Γ Q : Type) where
  state : Q
  inputHead : ℕ
  workHead : ℕ
  tape : ℕ → Γ

/-- Configurations for a fixed machine. Only reachable configurations are used. -/
abbrev Machine.Config (M : Machine) := Configuration M.Γ M.Q

/-- The work tape is blank; the input is supplied separately to the step relation. -/
def Machine.initial (M : Machine) : M.Config :=
  ⟨M.start, 0, 0, fun _ => M.blank⟩

/-- Execute one action. The input head is clipped to the two endmarkers. -/
def Machine.execute (M : Machine) (w : Word) (c : M.Config)
    (a : Action M.Γ M.Q) : M.Config :=
  ⟨a.state, min (a.inputMove.apply c.inputHead) (w.length + 1),
    a.workMove.apply c.workHead, Function.update c.tape c.workHead a.write⟩

/-- One legal transition consults only the state and the two scanned symbols. -/
def Machine.Step (M : Machine) (w : Word) (c d : M.Config) : Prop :=
  ∃ a ∈ M.transition c.state (readInput w c.inputHead) (c.tape c.workHead),
    d = M.execute w c a

/-- A computation prefix consisting of exactly the indicated number of transitions. -/
inductive Machine.Run (M : Machine) (w : Word) : ℕ → M.Config → Prop
  | zero : M.Run w 0 M.initial
  | succ {n : ℕ} {c d : M.Config} :
      M.Run w n c → M.Step w c d → M.Run w (n + 1) d

/-- No choice of action is available at a terminal configuration. -/
def Machine.Terminal (M : Machine) (w : Word) (c : M.Config) : Prop :=
  ∀ d : M.Config, ¬ M.Step w c d

/-- All computation branches on this input have bounded finite length. -/
def Machine.HaltsOn (M : Machine) (w : Word) : Prop :=
  ∃ t : ℕ, ∀ (n : ℕ) (c : M.Config), M.Run w n c → n ≤ t

/-- Existential acceptance at a terminal configuration. -/
def Machine.Accepts (M : Machine) (w : Word) : Prop :=
  ∃ (n : ℕ) (c : M.Config), M.Run w n c ∧ M.Terminal w c ∧ M.accept c.state = true

/-- A decider halts on every branch and accepts exactly its language. -/
def Machine.Decides (M : Machine) (A : Language) : Prop :=
  ∀ w : Word, M.HaltsOn w ∧ (M.Accepts w ↔ w ∈ A)

/-- The transition table has at most one action for each local observation. -/
def Machine.Deterministic (M : Machine) : Prop :=
  ∀ (q : M.Q) (i : InputSymbol) (b : M.Γ),
    ∀ a ∈ M.transition q i b, ∀ a' ∈ M.transition q i b, a = a'

/-- Every branch stays within the first `s` work cells, whether blank or nonblank. -/
def Machine.UsesSpace (M : Machine) (w : Word) (s : ℕ) : Prop :=
  ∀ (n : ℕ) (c : M.Config), M.Run w n c → c.workHead < s

end Lax434930.SpaceMachines
end

-- Lax434930.SpaceBounds
section
namespace Lax434930.SpaceBounds

open PolynomialTime SpaceMachines

/-- Deterministic deciders using at most `s n` work cells on inputs of length `n`. -/
def DSPACE (s : ℕ → ℕ) : Set Language :=
  {A | ∃ M : Machine, M.Deterministic ∧ M.Decides A ∧
    ∀ w : Word, M.UsesSpace w (s w.length)}

end Lax434930.SpaceBounds
end

-- Lax434930.PolynomialSpace
section
namespace Lax434930.PolynomialSpace

open PolynomialTime SpaceBounds

/-- Deterministic polynomial work space. -/
def PSPACE : Set Language :=
  {A | ∃ p : Polynomial ℕ, A ∈ DSPACE p.eval}

end Lax434930.PolynomialSpace
end

-- Lax366914.Reduction
section
namespace Lax366914.Reduction

open Lax434930.PolynomialTime Lax783278.Encoding

open Geography Construction

def Output (w : Word) : Prop :=
  ∃ H : Graph, graphWord H = w ∧ Target.Eligible H.graph

def Reduces (A : Language) (f : Word → Word) : Prop :=
  Nonempty (Turing.TM2ComputableInPolyTime id id f) ∧
    ∀ w, Output (f w) ∧ (w ∈ A ↔ f w ∈ Target.language)

end Lax366914.Reduction
end

-- Lax366914.Completeness
section
namespace Lax366914.Completeness

open Lax434930.PolynomialTime Lax783278.Encoding

def allWins : Language :=
  {w | ∃ H : Graph, graphWord H = w ∧ NodeKayles.Winning H.graph Finset.univ}

axiom theorem1 :
    (allWins ∈ Lax434930.PolynomialSpace.PSPACE) ∧
    (∀ A : Language, A ∈ Lax434930.PolynomialSpace.PSPACE →
      ∃ f, Reduction.Reduces A f)

end Lax366914.Completeness
end
