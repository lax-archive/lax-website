-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Card
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Set.Card
import Mathlib.Data.Set.Insert
import Mathlib.Data.Set.Lattice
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

-- Lax238815.Syntax
section
namespace Lax238815.Syntax

/-- The two variables. -/
inductive Var
  | x
  | y
  deriving DecidableEq

/-- A term is a variable or a constant symbol. -/
inductive Term (κ : Type)
  | var (v : Var)
  | const (c : κ)

/-- The distinguished binary symbols: `le i` is the symbol `⪯ᵢ` of a linear
order and `succ i` is the symbol `Sᵢ` of its successor relation. -/
inductive OrdSym
  | le (i : ℕ)
  | succ (i : ℕ)

/-- An atom: an equality, a distinguished symbol applied to two terms, or a
predicate name applied to a list of terms, whose length is its arity. -/
inductive Atom (ν κ : Type)
  | eq (s t : Term κ)
  | ord (o : OrdSym) (s t : Term κ)
  | rel (P : ν) (ts : List (Term κ))

/-- The formulas of the two-variable fragment with counting quantifiers. -/
inductive Formula (ν κ : Type)
  | verum
  | atom (a : Atom ν κ)
  | neg (φ : Formula ν κ)
  | and (φ ψ : Formula ν κ)
  | or (φ ψ : Formula ν κ)
  | ex (v : Var) (φ : Formula ν κ)
  | all (v : Var) (φ : Formula ν κ)
  | exGe (n : ℕ) (v : Var) (φ : Formula ν κ)

variable {ν κ : Type}

/-- The variable `x` as a term. -/
def Term.x : Term κ := .var .x

/-- The variable `y` as a term. -/
def Term.y : Term κ := .var .y

namespace Formula

/-- `φ → ψ`. -/
def imp (φ ψ : Formula ν κ) : Formula ν κ := .or (.neg φ) ψ

/-- `φ ↔ ψ`. -/
def iff (φ ψ : Formula ν κ) : Formula ν κ := .and (imp φ ψ) (imp ψ φ)

/-- The conjunction of a list of formulas; the empty conjunction is `⊤`. -/
def bigAnd : List (Formula ν κ) → Formula ν κ
  | [] => .verum
  | φ :: l => .and φ (bigAnd l)

/-- The disjunction of a list of formulas; the empty disjunction is `¬⊤`. -/
def bigOr : List (Formula ν κ) → Formula ν κ
  | [] => .neg .verum
  | φ :: l => .or φ (bigOr l)

/-- `P(t₁, …, tₙ)`. -/
def rel (P : ν) (ts : List (Term κ)) : Formula ν κ := .atom (.rel P ts)

end Formula

end Lax238815.Syntax
end

-- Lax238815.Semantics
section
namespace Lax238815.Semantics

open Lax238815.Syntax

/-- A structure with domain `A`, over predicate names `ν` and constant symbols
`κ`. A predicate name applied to `n` terms is read at arity `n`, so `rel P`
takes the list of its arguments. -/
structure Struct (ν κ A : Type) where
  /-- The interpretation of the predicate names, at every arity. -/
  rel : ν → List A → Prop
  /-- The interpretation of the constant symbols. -/
  const : κ → A
  /-- The interpretation of the distinguished symbols `⪯ᵢ` and `Sᵢ`. -/
  ord : OrdSym → A → A → Prop

variable {ν κ A : Type}

namespace Struct

/-- The value of a term under an assignment. -/
def val (𝔄 : Struct ν κ A) (g : Var → A) : Term κ → A
  | .var v => g v
  | .const c => 𝔄.const c

/-- The truth of an atom under an assignment. -/
def HoldsAtom (𝔄 : Struct ν κ A) (g : Var → A) : Atom ν κ → Prop
  | .eq s t => 𝔄.val g s = 𝔄.val g t
  | .ord o s t => 𝔄.ord o (𝔄.val g s) (𝔄.val g t)
  | .rel P ts => 𝔄.rel P (ts.map (𝔄.val g))

/-- The satisfaction relation: `𝔄.Sat g φ` says that `φ` holds in `𝔄` under
the assignment `g`. -/
def Sat (𝔄 : Struct ν κ A) : (Var → A) → Formula ν κ → Prop
  | _, .verum => True
  | g, .atom a => 𝔄.HoldsAtom g a
  | g, .neg φ => ¬ 𝔄.Sat g φ
  | g, .and φ ψ => 𝔄.Sat g φ ∧ 𝔄.Sat g ψ
  | g, .or φ ψ => 𝔄.Sat g φ ∨ 𝔄.Sat g ψ
  | g, .ex v φ => ∃ a, 𝔄.Sat (Function.update g v a) φ
  | g, .all v φ => ∀ a, 𝔄.Sat (Function.update g v a) φ
  | g, .exGe n v φ =>
      ∃ s : Finset A, s.card = n ∧ ∀ a ∈ s, 𝔄.Sat (Function.update g v a) φ

/-- `𝔄 ⊨ φ`: the formula holds under every assignment. -/
def Models (𝔄 : Struct ν κ A) (φ : Formula ν κ) : Prop := ∀ g : Var → A, 𝔄.Sat g φ

end Struct

end Lax238815.Semantics
end

-- Lax238815.ConfigurationTree
section
namespace Lax238815.ConfigurationTree

open Lax238815.Syntax Lax238815.Semantics

/-- The predicate names: `Dᵢ`, `Cᵢ`, `L` and `↓⁺` of `σ_enc`, and the names
`aux p` of further unary predicates. -/
inductive Name (α : Type)
  | D (i : ℕ)
  | C (i : ℕ)
  | L
  | desc
  | aux (p : α)

/-- A cell `w·w'` of the `N`-configuration tree: `|w| < 2^N` and `|w'| = N`. -/
structure Cell (N : ℕ) where
  /-- The word `w`: the configuration of the cell. -/
  w : List Bool
  /-- The word `w'`: the position of the cell, in binary. -/
  w' : List Bool
  /-- `|w| < 2^N`. -/
  hw : w.length < 2 ^ N
  /-- `|w'| = N`. -/
  hw' : w'.length = N

/-- The number written by a word in binary, most significant bit first. -/
def binValue (l : List Bool) : ℕ := l.foldl (fun n b => 2 * n + b.toNat) 0

/-- The `i`-th of the `N` bits of `n`, numbered from `0`, most significant
first. -/
def msbBit (N i n : ℕ) : Bool := n.testBit (N - 1 - i)

namespace Cell

variable {N : ℕ}

/-- The depth of the cell `w·w'`: the length of `w`. -/
def depth (c : Cell N) : ℕ := c.w.length

/-- The position of the cell `w·w'`: the number written `w'` in binary. -/
def position (c : Cell N) : ℕ := binValue c.w'

end Cell

/-- The `N`-configuration tree. -/
def configTree (N : ℕ) : Struct (Name Empty) Empty (Cell N) where
  rel
    | .D i, [c] => i < N ∧ msbBit N i c.depth = true
    | .C i, [c] => i < N ∧ msbBit N i c.position = true
    | .L, [c] => c.w.getLast? = some false
    | .desc, [c, c'] =>
        (c.w <+: c'.w ∧ c.w ≠ c'.w) ∨ (c.w = c'.w ∧ List.Lex (· < ·) c.w' c'.w')
    | _, _ => False
  const := fun e => nomatch e
  ord := fun _ _ _ => False

/-- The expansion of a `σ_enc`-structure by the unary predicates `P`. -/
def expandBy {α B : Type} (𝔅 : Struct (Name Empty) Empty B) (P : α → B → Prop) :
    Struct (Name α) Empty B where
  rel
    | .D i, ts => 𝔅.rel (.D i) ts
    | .C i, ts => 𝔅.rel (.C i) ts
    | .L, ts => 𝔅.rel .L ts
    | .desc, ts => 𝔅.rel .desc ts
    | .aux p, [b] => P p b
    | .aux _, _ => False
  const := 𝔅.const
  ord := 𝔅.ord

end Lax238815.ConfigurationTree
end

-- Lax238815.TreeFormula
section
namespace Lax238815.TreeFormula

open Lax238815.Syntax Lax238815.ConfigurationTree

/-- The formulas over the predicate names of `σ_enc`, for all `N`, and further
names; they have no constants. The type fixes no arities, and distinguished
symbols may occur: where the signature matters, it is a hypothesis. -/
abbrev Fm (α : Type) : Type := Formula (Name α) Empty

variable {α : Type}

/-- The atom `P(t)` for a unary predicate `P`. -/
def unary (P : Name α) (t : Term Empty) : Fm α := Formula.rel P [t]

/-- The atom `s ↓⁺ t`. -/
def desc (s t : Term Empty) : Fm α := Formula.rel .desc [s, t]

/-- The literal `Bᵢ(t)` if `b` is `1`, and `¬Bᵢ(t)` if `b` is `0`. -/
def bitLit (B : ℕ → Name α) (i : ℕ) (b : Bool) (t : Term Empty) : Fm α :=
  if b then unary (B i) t else .neg (unary (B i) t)

/-- `B(t) = ℓ`, for `ℓ < 2^N` and the number `B(t)` encoded at `t` by the bits
`B₀, …, B_{N-1}`: the conjunction of `Bᵢ(t)` for the bits `1` of `ℓ` and of
`¬Bᵢ(t)` for its bits `0`. -/
def valEq (N : ℕ) (B : ℕ → Name α) (ℓ : ℕ) (t : Term Empty) : Fm α :=
  Formula.bigAnd ((List.range N).map fun i => bitLit B i (msbBit N i ℓ) t)

/-- `B(t) ≥ ℓ`, for `ℓ < 2^N`: either `B(t) = ℓ`, or at the first bit where they
differ `B(t)` has `1` and `ℓ` has `0`. -/
def valGe (N : ℕ) (B : ℕ → Name α) (ℓ : ℕ) (t : Term Empty) : Fm α :=
  .or (valEq N B ℓ t)
    (Formula.bigOr (((List.range N).filter fun i => !msbBit N i ℓ).map fun i =>
      .and (unary (B i) t)
        (Formula.bigAnd ((List.range i).map fun j => bitLit B j (msbBit N j ℓ) t))))

/-- `B(s) = B(t)`. -/
def valSame (N : ℕ) (B : ℕ → Name α) (s t : Term Empty) : Fm α :=
  Formula.bigAnd ((List.range N).map fun i => Formula.iff (unary (B i) s) (unary (B i) t))

/-- `B(t) = B(s) + 1`. -/
def valSucc (N : ℕ) (B : ℕ → Name α) (s t : Term Empty) : Fm α :=
  Formula.bigOr ((List.range N).map fun i =>
    .and
      (.and
        (.and (.neg (unary (B i) s)) (unary (B i) t))
        (Formula.bigAnd (((List.range N).filter fun j => i < j).map fun j =>
          .and (unary (B j) s) (.neg (unary (B j) t)))))
      (Formula.bigAnd ((List.range i).map fun j =>
        Formula.iff (unary (B j) s) (unary (B j) t))))

end Lax238815.TreeFormula
end

-- Lax238815.RunFormula
section
namespace Lax238815.RunFormula

open Lax238815.Syntax Lax238815.ConfigurationTree Lax238815.TreeFormula

open Lax238815.Machines

/-- The predicates of `σ_aux`: `A a` for letters, `Q q` for states, and `H`. -/
inductive Aux (M : ATM)
  | A (a : M.Letter)
  | Q (q : M.State)
  | H

variable {M : ATM}

/-- The atom `A_a(t)`. -/
def letter (a : M.Letter) (t : Term Empty) : Fm (Aux M) := unary (.aux (.A a)) t

/-- The atom `Q_q(t)`. -/
def state (q : M.State) (t : Term Empty) : Fm (Aux M) := unary (.aux (.Q q)) t

/-- The atom `H(t)`. -/
def head (t : Term Empty) : Fm (Aux M) := unary (.aux .H) t

/-- `Next(s, t)`: `t` is the next cell after `s`. -/
def next {α : Type} (N : ℕ) (s t : Term Empty) : Fm α :=
  .and (.and (desc s t) (valSame N .D s t)) (valSucc N .C s t)

/-- `Down(s, t)`: `t` has the position of `s` and lies in a child of its
configuration. -/
def down {α : Type} (N : ℕ) (s t : Term Empty) : Fm α :=
  .and (.and (desc s t) (valSucc N .D s t)) (valSame N .C t s)

/-- `Φ₁`: every cell carries exactly one letter. -/
def phi1 (M : ATM) : Fm (Aux M) :=
  .all .x (Formula.bigOr ((List.finRange M.numLetters).map fun a =>
    .and (letter a Term.x)
      (Formula.bigAnd (((List.finRange M.numLetters).filter fun a' => a' ≠ a).map fun a' =>
        .neg (letter a' Term.x)))))

/-- `Φ₂`: every configuration has at most one head. -/
def phi2 (M : ATM) (N : ℕ) : Fm (Aux M) :=
  .all .x (.all .y (Formula.imp
    (.and (desc Term.x Term.y) (valSame N .D Term.x Term.y))
    (.neg (.and (head Term.x) (head Term.y)))))

/-- `Φ₃`: exactly the head cells carry a state, one each. -/
def phi3 (M : ATM) : Fm (Aux M) :=
  .all .x (.and
    (Formula.iff (head Term.x)
      (Formula.bigOr ((List.finRange M.numStates).map fun q => state q Term.x)))
    (Formula.bigAnd ((List.finRange M.numStates).flatMap fun q =>
      ((List.finRange M.numStates).filter fun q' => q ≠ q').map fun q' =>
        .neg (.and (state q Term.x) (state q' Term.x)))))

/-- `Φ₄`: the first cell of the root configuration carries the head in the
initial state. -/
def phi4 (M : ATM) (N : ℕ) : Fm (Aux M) :=
  .all .x (Formula.imp
    (.and (valEq N .D 0 Term.x) (valEq N .C 0 Term.x))
    (.and (head Term.x) (state M.init Term.x)))

/-- `Φ₅`: the cells `0, …, n - 1` of the root configuration carry the
input. -/
def phi5 (M : ATM) (u : List M.Letter) (N : ℕ) : Fm (Aux M) :=
  Formula.bigAnd (List.ofFn fun i : Fin u.length =>
    .all .x (Formula.imp
      (.and (valEq N .D 0 Term.x) (valEq N .C i.val Term.x))
      (letter (u.get i) Term.x)))

/-- `Φ₆`: the other cells of the root configuration are blank. -/
def phi6 (M : ATM) (u : List M.Letter) (N : ℕ) : Fm (Aux M) :=
  .all .x (Formula.imp
    (.and (valEq N .D 0 Term.x) (valGe N .C u.length Term.x))
    (letter M.blank Term.x))

/-- `Φ₇`: cells not under the head keep their letters in both child
configurations. -/
def phi7 (M : ATM) (N : ℕ) : Fm (Aux M) :=
  .all .x (.all .y (Formula.imp
    (.and (down N Term.x Term.y) (.neg (head Term.x)))
    (Formula.bigAnd ((List.finRange M.numLetters).map fun a =>
      Formula.iff (letter a Term.x) (letter a Term.y)))))

/-- `ψ_t(y)`: `y` looks like the formerly scanned cell after applying the
transition `t`. -/
def psi (N : ℕ) : M.Transition → Fm (Aux M)
  | (q', a', .right) =>
      .and
        (.and (letter a' Term.y) (.neg (valEq N .C (2 ^ N - 1) Term.y)))
        (.all .x (Formula.imp (next N Term.y Term.x) (.and (head Term.x) (state q' Term.x))))
  | (q', a', .left) =>
      .and
        (.and (letter a' Term.y) (.neg (valEq N .C 0 Term.y)))
        (.all .x (Formula.imp (next N Term.x Term.y) (.and (head Term.x) (state q' Term.x))))

/-- `A_a(x) ∧ Q_q(x) ∧ H(x) ∧ Down(x, y)`. -/
def scans (N : ℕ) (q : M.State) (a : M.Letter) : Fm (Aux M) :=
  .and (.and (.and (letter a Term.x) (state q Term.x)) (head Term.x)) (down N Term.x Term.y)

/-- `Φ^∃_{q,a}`: the left child configuration arises by `t₁` or by `t₂`. -/
def phiEx (N : ℕ) (q : M.State) (a : M.Letter) (t₁ t₂ : M.Transition) : Fm (Aux M) :=
  .all .x (.all .y (Formula.imp
    (.and (scans N q a) (unary .L Term.y))
    (.or (psi N t₁) (psi N t₂))))

/-- `Φ^∀_{q,a}`: the left child configuration arises by `t₁` and the right one
by `t₂`. -/
def phiAll (N : ℕ) (q : M.State) (a : M.Letter) (t₁ t₂ : M.Transition) : Fm (Aux M) :=
  .all .x (.all .y (Formula.imp
    (scans N q a)
    (.and
      (Formula.imp (unary .L Term.y) (psi N t₁))
      (Formula.imp (.neg (unary .L Term.y)) (psi N t₂)))))

/-- `Φ₈`: no cell carries the rejecting state. -/
def phi8 (M : ATM) (rej : M.State) : Fm (Aux M) :=
  .all .x (.neg (state rej Term.x))

/-- The states of a given kind, in the order of their numbering. -/
def statesOf (M : ATM) (k : StateKind) : List M.State :=
  (List.finRange M.numStates).filter fun q =>
    match M.kind q, k with
    | .existential, .existential => true
    | .universal, .universal => true
    | .accepting, .accepting => true
    | .rejecting, .rejecting => true
    | _, _ => false

/-- The sentence `φ_{M,u}`, for the order `t₁`, `t₂` of the transitions, the
rejecting state `rej`, and the number `N`. -/
def phiRun (M : ATM) (t₁ t₂ : M.State → M.Letter → M.Transition) (rej : M.State)
    (u : List M.Letter) (N : ℕ) : Fm (Aux M) :=
  .and
    (.and
      (Formula.bigAnd
        [phi1 M, phi2 M N, phi3 M, phi4 M N, phi5 M u N, phi6 M u N, phi7 M N, phi8 M rej])
      (Formula.bigAnd ((statesOf M .existential).flatMap fun q =>
        (List.finRange M.numLetters).map fun a => phiEx N q a (t₁ q a) (t₂ q a))))
    (Formula.bigAnd ((statesOf M .universal).flatMap fun q =>
      (List.finRange M.numLetters).map fun a => phiAll N q a (t₁ q a) (t₂ q a)))

end Lax238815.RunFormula
end

-- Lax238815.RunsTree
section
namespace Lax238815.RunsTree

open Lax238815.Semantics Lax238815.ConfigurationTree Lax238815.Machines

open Lax238815.RunFormula

/-- Lemma B.1. -/
axiom runs_tree (M : ATM) (t₁ t₂ : M.State → M.Letter → M.Transition) (rej : M.State)
    (hM : M.Normal t₁ t₂ rej) (u : List M.Letter) (N : ℕ) (hu : u.length < 2 ^ N)
    (hN : ∀ (j : ℕ) (c : M.Config), M.ReachIn j (M.initial u) c → j < 2 ^ N) :
    M.Accepts u ↔
      ∃ P : Aux M → Cell N → Prop,
        (expandBy (configTree N) P).Models (phiRun M t₁ t₂ rej u N)

end Lax238815.RunsTree
end
