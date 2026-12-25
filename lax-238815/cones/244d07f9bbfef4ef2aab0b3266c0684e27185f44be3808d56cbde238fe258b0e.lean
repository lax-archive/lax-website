-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Log
import Mathlib.Data.Set.Card
import Mathlib.Data.Set.Insert
import Mathlib.Data.Set.Lattice
import Mathlib.Logic.Function.Basic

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

-- Lax238815.DecisionProblems
section
namespace Lax238815.DecisionProblems

open Lax434930.PolynomialTime Lax434930.SpaceMachines Lax434930.SpaceBounds

open Lax238815.Syntax Lax238815.OrderedStructures Lax238815.Invariance

open Lax238815.SentenceCodes

/-- `ExpSpace`: deterministic space `2^p(n)` for a polynomial `p`. -/
def EXPSPACE : Set Language :=
  {A | ∃ p : Polynomial ℕ, A ∈ DSPACE fun n => 2 ^ p.eval n}

end Lax238815.DecisionProblems
end

-- Lax238815.Machines
section
namespace Lax238815.Machines

/-- The four kinds of states. -/
inductive StateKind
  | existential
  | universal
  | accepting
  | rejecting

/-- The two directions in which the head moves: by `-1` and by `+1`. -/
inductive Dir
  | left
  | right

/-- An alternating Turing machine with a single tape. -/
structure ATM where
  /-- The number of states. -/
  numStates : ℕ
  /-- The number of tape letters. -/
  numLetters : ℕ
  /-- The kind of every state. -/
  kind : Fin numStates → StateKind
  /-- The initial state `q₀`. -/
  init : Fin numStates
  /-- The blank letter. -/
  blank : Fin numLetters
  /-- The transitions `(q', a', d)` applicable in a state reading a letter. -/
  δ : Fin numStates → Fin numLetters → Set (Fin numStates × Fin numLetters × Dir)

namespace ATM

variable (M : ATM)

/-- The states of the machine. -/
abbrev State : Type := Fin M.numStates

/-- The tape letters of the machine. -/
abbrev Letter : Type := Fin M.numLetters

/-- A transition `(q', a', d)`: write `a'`, enter `q'`, move the head by
`d`. -/
abbrev Transition : Type := M.State × M.Letter × Dir

/-- A state is halting if it is accepting or rejecting. -/
def Halting (q : M.State) : Prop :=
  M.kind q = .accepting ∨ M.kind q = .rejecting

/-- A configuration: the state, the position of the head, and the content of
the tape. -/
structure Config where
  /-- The state. -/
  state : M.State
  /-- The cell under the head. -/
  head : ℤ
  /-- The letter in every cell. -/
  tape : ℤ → M.Letter

variable {M}

/-- The letter under the head. -/
def Config.scanned (c : M.Config) : M.Letter := c.tape c.head

/-- `t(c)`: the configuration obtained from `c` by applying the transition
`t = (q', a', d)`. -/
def Config.apply (c : M.Config) (t : M.Transition) : M.Config where
  state := t.1
  head :=
    match t.2.2 with
    | .left => c.head - 1
    | .right => c.head + 1
  tape := Function.update c.tape c.head t.2.1

variable (M)

/-- The initial configuration on the input `u`: the state `q₀`, the head on
cell `0`, the input on the cells `0, …, |u| - 1`, and blanks elsewhere. -/
def initial (u : List M.Letter) : M.Config where
  state := M.init
  head := 0
  tape := fun i => if 0 ≤ i then u.getD i.toNat M.blank else M.blank

/-- `c'` is a successor configuration of `c`: the state of `c` is not halting,
and `c'` arises by a transition applicable in `c`. -/
def Step (c c' : M.Config) : Prop :=
  ¬ M.Halting c.state ∧ ∃ t ∈ M.δ c.state c.scanned, c' = c.apply t

/-- `M.ReachIn j c c'`: some computation path leads from `c` to `c'` in
exactly `j` steps. -/
inductive ReachIn : ℕ → M.Config → M.Config → Prop
  | zero (c : M.Config) : ReachIn 0 c c
  | succ {j : ℕ} {c c' c'' : M.Config} : ReachIn j c c' → M.Step c' c'' → ReachIn (j + 1) c c''

/-- The machine works in time `f`: all its computation paths on inputs of
length `n` have at most `f n` steps. -/
def WorksInTime (f : ℕ → ℕ) : Prop :=
  ∀ (u : List M.Letter) (j : ℕ) (c : M.Config), M.ReachIn j (M.initial u) c → j ≤ f u.length

/-- The accepting configurations. -/
inductive Accepting : M.Config → Prop
  | accepting (c : M.Config) : M.kind c.state = .accepting → Accepting c
  | existential (c c' : M.Config) :
      M.kind c.state = .existential → M.Step c c' → Accepting c' → Accepting c
  | universal (c : M.Config) :
      M.kind c.state = .universal → (∀ c', M.Step c c' → Accepting c') → Accepting c

/-- The machine accepts `u` if its initial configuration on `u` is
accepting. -/
def Accepts (u : List M.Letter) : Prop := M.Accepting (M.initial u)

end ATM

end Lax238815.Machines
end

-- Lax238815.AlternatingTime
section
namespace Lax238815.AlternatingTime

open Lax434930.PolynomialTime

open Lax238815.Machines Lax238815.DecisionProblems

/-- `AExpTime`: the languages accepted by an alternating machine that works in
time `2^(n^k)` for some `k ≥ 1`. -/
def AEXPTIME : Set Language :=
  {A | ∃ (M : ATM) (ι : Bool ↪ M.Letter) (k : ℕ),
    1 ≤ k ∧ (∀ b, ι b ≠ M.blank) ∧ M.WorksInTime (fun n => 2 ^ (n ^ k)) ∧
      ∀ w : Word, w ∈ A ↔ M.Accepts (w.map ι)}

/-- `AExpTime = ExpSpace`. -/
axiom alternating_time : AEXPTIME = EXPSPACE

end Lax238815.AlternatingTime
end
