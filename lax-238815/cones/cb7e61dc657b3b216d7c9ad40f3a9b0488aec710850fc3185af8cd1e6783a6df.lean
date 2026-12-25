-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Set.Insert
import Mathlib.Logic.Embedding.Basic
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

/-- The machine is normalised, with rejecting state `rej` and with the order
`t₁ q a`, `t₂ q a` of the two transitions applicable in `q` reading `a`: `rej`
is the only rejecting state, every non-halting configuration has exactly two
successor configurations, and the head never moves left of its initial
position. -/
structure Normal (t₁ t₂ : M.State → M.Letter → M.Transition) (rej : M.State) : Prop where
  /-- `rej` is the only rejecting state. -/
  rej_only : ∀ q, M.kind q = .rejecting ↔ q = rej
  /-- In a non-halting state exactly two transitions are applicable. -/
  two : ∀ q a, ¬ M.Halting q → M.δ q a = {t₁ q a, t₂ q a} ∧ t₁ q a ≠ t₂ q a
  /-- The head never moves left of its initial position. -/
  head_nonneg : ∀ (u : List M.Letter) (j : ℕ) (c : M.Config),
    M.ReachIn j (M.initial u) c → 0 ≤ c.head

end ATM

end Lax238815.Machines
end

-- Lax238815.Normalisation
section
namespace Lax238815.Normalisation

open Lax238815.Machines

/-- For `k ≥ 1` and every machine working in time `2^(n^k)` there is a normalised
machine, working in time `c · 2^(n^k)` for a constant `c`, that accepts the same
inputs: its letters contain those of `M` through the embedding `ι`, and it
accepts `ι(u)` if and only if `M` accepts `u`. -/
axiom normalisation (M : ATM) (k : ℕ) (hk : 1 ≤ k)
    (hM : M.WorksInTime fun n => 2 ^ (n ^ k)) :
    ∃ (M' : ATM) (ι : M.Letter ↪ M'.Letter)
      (t₁ t₂ : M'.State → M'.Letter → M'.Transition) (rej : M'.State) (c : ℕ),
      M'.Normal t₁ t₂ rej ∧
      M'.WorksInTime (fun n => c * 2 ^ (n ^ k)) ∧
      ∀ u : List M.Letter, M'.Accepts (u.map ι) ↔ M.Accepts u

end Lax238815.Normalisation
end
