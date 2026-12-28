-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Set.Insert
import Mathlib.Logic.Function.Basic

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

/-- `c'` is a successor configuration of `c`: the state of `c` is not halting,
and `c'` arises by a transition applicable in `c`. -/
def Step (c c' : M.Config) : Prop :=
  ¬ M.Halting c.state ∧ ∃ t ∈ M.δ c.state c.scanned, c' = c.apply t

/-- The accepting configurations. -/
inductive Accepting : M.Config → Prop
  | accepting (c : M.Config) : M.kind c.state = .accepting → Accepting c
  | existential (c c' : M.Config) :
      M.kind c.state = .existential → M.Step c c' → Accepting c' → Accepting c
  | universal (c : M.Config) :
      M.kind c.state = .universal → (∀ c', M.Step c c' → Accepting c') → Accepting c

end ATM

end Lax238815.Machines
end
