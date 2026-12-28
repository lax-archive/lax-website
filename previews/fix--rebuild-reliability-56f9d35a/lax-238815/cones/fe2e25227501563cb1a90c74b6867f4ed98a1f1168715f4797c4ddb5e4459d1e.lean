-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Data.List.Basic
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Log
import Mathlib.Data.Set.Card
import Mathlib.Data.Set.Lattice
import Mathlib.Logic.Function.Basic

-- Lax238815.BoundedTiling
section
namespace Lax238815.BoundedTiling

/-- A tiling system over the colours `C`: its horizontal constraints `H` and
its vertical constraints `V`. -/
structure TilingSystem (C : Type) where
  /-- `H c d`: the colour `d` may stand immediately to the right of `c`. -/
  H : C → C → Prop
  /-- `V c d`: the colour `d` may stand immediately above `c`. -/
  V : C → C → Prop

variable {C : Type}

/-- `t` is a `T`-tiling of the square grid of side `m`: horizontally and
vertically adjacent cells of the grid respect the constraints of `T`. -/
def TilingSystem.Tiles (T : TilingSystem C) (m : ℕ) (t : ℕ → ℕ → C) : Prop :=
  (∀ i j, i + 1 < m → j < m → T.H (t i j) (t (i + 1) j)) ∧
    ∀ i j, i < m → j + 1 < m → T.V (t i j) (t i (j + 1))

/-- The word `c` is the initial condition of length `|c|` of `t`: the bottom
row of `t` starts with `c`. -/
def Initial (t : ℕ → ℕ → C) (c : List C) : Prop :=
  ∀ (i : ℕ) (h : i < c.length), t i 0 = c[i]

/-- The bounded tiling problem `BTP⟨C, H, V, f⟩`: the yes-instances are the
words `c` of length less than `f(|c|)` that are the initial condition of a
`T`-tiling of the square grid of side `f(|c|)`. -/
def BTP (T : TilingSystem C) (f : ℕ → ℕ) : Set (List C) :=
  {c | c.length < f c.length ∧
    ∃ t : ℕ → ℕ → C, T.Tiles (f c.length) t ∧ Initial t c}

end Lax238815.BoundedTiling
end

-- Lax238815.Syntax
section
namespace Lax238815.Syntax
end Lax238815.Syntax
end

-- Lax238815.OrderedStructures
section
namespace Lax238815.OrderedStructures
end Lax238815.OrderedStructures
end

-- Lax238815.Invariance
section
namespace Lax238815.Invariance
end Lax238815.Invariance
end

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime

/-- A finite binary string. -/
abbrev Word := List Bool

/-- A language of finite binary strings. -/
abbrev Language := Set Word

end Lax434930.PolynomialTime
end

-- Lax238815.SentenceCodes
section
namespace Lax238815.SentenceCodes
end Lax238815.SentenceCodes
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

end Lax434930.SpaceMachines
end

-- Lax434930.SpaceBounds
section
namespace Lax434930.SpaceBounds
end Lax434930.SpaceBounds
end

-- Lax238815.DecisionProblems
section
namespace Lax238815.DecisionProblems

open Lax434930.PolynomialTime Lax434930.SpaceMachines Lax434930.SpaceBounds

open Lax238815.Syntax Lax238815.OrderedStructures Lax238815.Invariance

open Lax238815.SentenceCodes

/-- The languages decided by a nondeterministic machine all of whose
computation branches on inputs of length `n` have at most `t n` steps. -/
def NTIME (t : ℕ → ℕ) : Set Language :=
  {A | ∃ M : Machine, M.Decides A ∧
    ∀ (w : Word) (n : ℕ) (c : M.Config), M.Run w n c → n ≤ t w.length}

/-- `NExpTime`: nondeterministic time `2^p(n)` for a polynomial `p`. -/
def NEXPTIME : Set Language :=
  {A | ∃ p : Polynomial ℕ, A ∈ NTIME fun n => 2 ^ p.eval n}

end Lax238815.DecisionProblems
end

-- Lax434930.Certificates
section
namespace Lax434930.Certificates
end Lax434930.Certificates
end

-- Lax238815.PolynomialTime
section
namespace Lax238815.PolynomialTime

open Lax434930.PolynomialTime Lax434930.Certificates

/-- The function `f` from words to words is computable in polynomial time. -/
def PolyTime {Γ Δ : Type} (f : List Γ → List Δ) : Prop :=
  Nonempty (Turing.TM2ComputableInPolyTime id id f)

/-- `A` reduces to `B` in polynomial time. -/
def Reduces {Γ Δ : Type} (A : Set (List Γ)) (B : Set (List Δ)) : Prop :=
  ∃ f : List Γ → List Δ, PolyTime f ∧ ∀ w, w ∈ A ↔ f w ∈ B

end Lax238815.PolynomialTime
end

-- Lax238815.TimeToTiling
section
namespace Lax238815.TimeToTiling

open Lax434930.PolynomialTime

open Lax238815.BoundedTiling Lax238815.DecisionProblems Lax238815.PolynomialTime

/-- Every language in `NExpTime` reduces in polynomial time to a bounded
tiling problem with grids of side `2^q(n)`, where `q(n) ≥ n`. -/
axiom time_to_tiling (A : Language) (hA : A ∈ NEXPTIME) :
    ∃ (k : ℕ) (T : TilingSystem (Fin k)) (q : Polynomial ℕ),
      (∀ n, n ≤ q.eval n) ∧ Reduces A (BTP T fun n => 2 ^ q.eval n)

end Lax238815.TimeToTiling
end
