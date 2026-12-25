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

variable {M}

variable (M)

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

/-- The atoms that occur in a formula. -/
def atoms : Formula ν κ → Set (Atom ν κ)
  | .verum => ∅
  | .atom a => {a}
  | .neg φ => φ.atoms
  | .and φ ψ => φ.atoms ∪ ψ.atoms
  | .or φ ψ => φ.atoms ∪ ψ.atoms
  | .ex _ φ => φ.atoms
  | .all _ φ => φ.atoms
  | .exGe _ _ φ => φ.atoms

end Formula

end Lax238815.Syntax
end

-- Lax238815.Semantics
section
namespace Lax238815.Semantics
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

/-- The `i`-th of the `N` bits of `n`, numbered from `0`, most significant
first. -/
def msbBit (N i n : ℕ) : Bool := n.testBit (N - 1 - i)

namespace Cell

variable {N : ℕ}

end Cell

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

-- Lax238815.UniversalSentences
section
namespace Lax238815.UniversalSentences

open Lax238815.Syntax

variable {ν κ : Type}

/-- `NoExists pos φ`: the negation normal form of `φ`, if `pos` is `true`, or
of `¬φ`, if `pos` is `false`, has no existential quantifier. -/
def NoExists : Bool → Formula ν κ → Prop
  | _, .verum => True
  | _, .atom _ => True
  | pos, .neg φ => NoExists (!pos) φ
  | pos, .and φ ψ => NoExists pos φ ∧ NoExists pos ψ
  | pos, .or φ ψ => NoExists pos φ ∧ NoExists pos ψ
  | pos, .ex _ φ => pos = false ∧ NoExists pos φ
  | pos, .all _ φ => pos = true ∧ NoExists pos φ
  | _, .exGe _ _ _ => False

/-- `φ` is universal: its negation normal form has no existential
quantifier. -/
def Universal (φ : Formula ν κ) : Prop := NoExists true φ

/-- `OnlyNegAt P pos φ`: in the negation normal form of `φ`, if `pos` is
`true`, or of `¬φ`, if `pos` is `false`, the predicate `P` occurs only in
negated atoms, whose terms are variables. -/
def OnlyNegAt (P : ν) : Bool → Formula ν κ → Prop
  | _, .verum => True
  | pos, .atom (.rel P' ts) => P' = P → pos = false ∧ ∀ t ∈ ts, ∃ v, t = Term.var v
  | _, .atom _ => True
  | pos, .neg φ => OnlyNegAt P (!pos) φ
  | pos, .and φ ψ => OnlyNegAt P pos φ ∧ OnlyNegAt P pos ψ
  | pos, .or φ ψ => OnlyNegAt P pos φ ∧ OnlyNegAt P pos ψ
  | pos, .ex _ φ => OnlyNegAt P pos φ
  | pos, .all _ φ => OnlyNegAt P pos φ
  | _, .exGe _ _ _ => False

/-- The predicate `P` occurs only negatively in `φ`. -/
def OnlyNegatively (P : ν) (φ : Formula ν κ) : Prop := OnlyNegAt P true φ

/-- `φ` is equality-free: no atom of `φ` is an equality. -/
def EqualityFree (φ : Formula ν κ) : Prop := ∀ s t, Atom.eq s t ∉ φ.atoms

end Lax238815.UniversalSentences
end

-- Lax238815.UniversalRun
section
namespace Lax238815.UniversalRun

open Lax238815.Syntax Lax238815.ConfigurationTree Lax238815.Machines

open Lax238815.RunFormula Lax238815.UniversalSentences

/-- The sentence `φ_{M,u}` is universal, equality-free, and uses `↓⁺` only
negatively. -/
axiom universal_run (M : ATM) (t₁ t₂ : M.State → M.Letter → M.Transition) (rej : M.State)
    (u : List M.Letter) (N : ℕ) :
    Universal (phiRun M t₁ t₂ rej u N) ∧ EqualityFree (phiRun M t₁ t₂ rej u N) ∧
      OnlyNegatively .desc (phiRun M t₁ t₂ rej u N)

end Lax238815.UniversalRun
end
