-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.TuringMachine.Computable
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

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime

/-- A finite binary string. -/
abbrev Word := List Bool

end Lax434930.PolynomialTime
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

end Lax238815.PolynomialTime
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

/-- The variables of a term. -/
def Term.vars : Term κ → Set Var
  | .var v => {v}
  | .const _ => ∅

/-- The terms of an atom, in order. -/
def Atom.terms : Atom ν κ → List (Term κ)
  | .eq s t => [s, t]
  | .ord _ s t => [s, t]
  | .rel _ ts => ts

/-- The variables that occur in an atom. -/
def Atom.vars (a : Atom ν κ) : Set Var := {v | ∃ t ∈ a.terms, v ∈ t.vars}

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

/-- The free variables of a formula. -/
def freeVars : Formula ν κ → Set Var
  | .verum => ∅
  | .atom a => a.vars
  | .neg φ => φ.freeVars
  | .and φ ψ => φ.freeVars ∪ ψ.freeVars
  | .or φ ψ => φ.freeVars ∪ ψ.freeVars
  | .ex v φ => φ.freeVars \ {v}
  | .all v φ => φ.freeVars \ {v}
  | .exGe _ v φ => φ.freeVars \ {v}

/-- A sentence is a formula without free variables. -/
def IsSentence (φ : Formula ν κ) : Prop := φ.freeVars = ∅

/-- A formula without counting quantifiers: a formula of `FO²`. -/
def CountingFree : Formula ν κ → Prop
  | .verum => True
  | .atom _ => True
  | .neg φ => φ.CountingFree
  | .and φ ψ => φ.CountingFree ∧ ψ.CountingFree
  | .or φ ψ => φ.CountingFree ∧ ψ.CountingFree
  | .ex _ φ => φ.CountingFree
  | .all _ φ => φ.CountingFree
  | .exGe _ _ _ => False

/-- The predicate symbols of a formula: the names that occur in it, each with
the arity it is used with. -/
def preds (φ : Formula ν κ) : Set (ν × ℕ) := {p | ∃ ts, Atom.rel p.1 ts ∈ φ.atoms ∧ ts.length = p.2}

/-- The distinguished symbols of a formula. -/
def ordSyms (φ : Formula ν κ) : Set OrdSym := {o | ∃ s t, Atom.ord o s t ∈ φ.atoms}

end Formula

/-- `C²[O]`: the sentences of the two-variable fragment with counting
quantifiers whose distinguished symbols are in `O`. -/
def C2 (O : Set OrdSym) : Set (Formula ν κ) := {φ | φ.IsSentence ∧ φ.ordSyms ⊆ O}

/-- `FO²[O]`: the sentences of `C²[O]` without counting quantifiers. -/
def FO2 (O : Set OrdSym) : Set (Formula ν κ) := {φ | φ ∈ C2 O ∧ φ.CountingFree}

end Lax238815.Syntax
end

-- Lax238815.SentenceCodes
section
namespace Lax238815.SentenceCodes

open Lax434930.PolynomialTime Lax238815.Syntax

/-- The tokens of which the code of a formula consists. -/
inductive Token
  | verum
  | neg
  | and
  | or
  | ex
  | all
  | exGe
  | x
  | y
  | const
  | eq
  | le
  | succ
  | rel
  | zero
  | one
  | stop

/-- The number of a token. -/
def Token.index : Token → ℕ
  | .verum => 0
  | .neg => 1
  | .and => 2
  | .or => 3
  | .ex => 4
  | .all => 5
  | .exGe => 6
  | .x => 7
  | .y => 8
  | .const => 9
  | .eq => 10
  | .le => 11
  | .succ => 12
  | .rel => 13
  | .zero => 14
  | .one => 15
  | .stop => 16

/-- A token as five bits: its number in binary, most significant bit first. -/
def Token.bits (t : Token) : Word := [4, 3, 2, 1, 0].map fun i => t.index.testBit i

/-- A number: its binary digits, the least significant one first, and the stop
token. -/
def numTokens (n : ℕ) : List Token :=
  (Nat.bits n).map (fun b => if b then Token.one else Token.zero) ++ [Token.stop]

/-- The token of a variable. -/
def varToken : Var → Token
  | .x => .x
  | .y => .y

/-- The tokens of a term. -/
def termTokens : Term ℕ → List Token
  | .var v => [varToken v]
  | .const c => Token.const :: numTokens c

/-- The tokens of a distinguished symbol. -/
def ordTokens : OrdSym → List Token
  | .le i => Token.le :: numTokens i
  | .succ i => Token.succ :: numTokens i

/-- The tokens of an atom. -/
def atomTokens : Atom ℕ ℕ → List Token
  | .eq s t => Token.eq :: (termTokens s ++ termTokens t)
  | .ord o s t => ordTokens o ++ (termTokens s ++ termTokens t)
  | .rel P ts => Token.rel :: (numTokens P ++ (ts.flatMap termTokens ++ [Token.stop]))

/-- The tokens of a formula, in prefix notation. -/
def tokens : Formula ℕ ℕ → List Token
  | .verum => [Token.verum]
  | .atom a => atomTokens a
  | .neg φ => Token.neg :: tokens φ
  | .and φ ψ => Token.and :: (tokens φ ++ tokens ψ)
  | .or φ ψ => Token.or :: (tokens φ ++ tokens ψ)
  | .ex v φ => Token.ex :: varToken v :: tokens φ
  | .all v φ => Token.all :: varToken v :: tokens φ
  | .exGe n v φ => Token.exGe :: (numTokens n ++ varToken v :: tokens φ)

/-- The code of a formula: its tokens, five bits each. -/
def code (φ : Formula ℕ ℕ) : Word := (tokens φ).flatMap Token.bits

variable {ν κ : Type}

/-- A term with its constants numbered by `g`. -/
def numberTerm (g : κ → ℕ) : Term κ → Term ℕ
  | .var v => .var v
  | .const c => .const (g c)

/-- An atom with its predicate names numbered by `f` and its constants by
`g`. -/
def numberAtom (f : ν → ℕ) (g : κ → ℕ) : Atom ν κ → Atom ℕ ℕ
  | .eq s t => .eq (numberTerm g s) (numberTerm g t)
  | .ord o s t => .ord o (numberTerm g s) (numberTerm g t)
  | .rel P ts => .rel (f P) (ts.map (numberTerm g))

/-- A formula with its predicate names numbered by `f` and its constants by
`g`. -/
def number (f : ν → ℕ) (g : κ → ℕ) : Formula ν κ → Formula ℕ ℕ
  | .verum => .verum
  | .atom a => .atom (numberAtom f g a)
  | .neg φ => .neg (number f g φ)
  | .and φ ψ => .and (number f g φ) (number f g ψ)
  | .or φ ψ => .or (number f g φ) (number f g ψ)
  | .ex v φ => .ex v (number f g φ)
  | .all v φ => .all v (number f g φ)
  | .exGe n v φ => .exGe n v (number f g φ)

end Lax238815.SentenceCodes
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

/-- The unary predicates of `σ_enc`: `Dᵢ` and `Cᵢ` for `i < N`, and `L`. -/
def IsEncUnary {α : Type} (N : ℕ) : Name α → Prop
  | .D i => i < N
  | .C i => i < N
  | .L => True
  | .desc => False
  | .aux _ => False

/-- The signature `σ_enc`: its unary predicates and the binary `↓⁺`. -/
def sigEnc {α : Type} (N : ℕ) : Set (Name α × ℕ) :=
  {s | (IsEncUnary N s.1 ∧ s.2 = 1) ∨ s = (.desc, 2)}

/-- The signature of the further unary predicates. -/
def sigAux {α : Type} : Set (Name α × ℕ) :=
  {s | ∃ p, s = (.aux p, 1)}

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

/-- The first conjunct of `φ_tree`: the first cell of the root configuration
exists. -/
def phiRoot (N : ℕ) : Fm α :=
  .ex .x (.and (.and (valEq N .D 0 Term.x) (valEq N .C 0 Term.x)) (.neg (unary .L Term.x)))

/-- The second conjunct of `φ_tree`: every cell but the last of its
configuration has a next cell. -/
def phiNext (N : ℕ) : Fm α :=
  .all .x (Formula.imp (.neg (valEq N .C (2 ^ N - 1) Term.x))
    (.ex .y
      (.and
        (.and
          (.and (desc Term.x Term.y) (valSame N .D Term.y Term.x))
          (valSucc N .C Term.x Term.y))
        (Formula.iff (unary .L Term.x) (unary .L Term.y)))))

/-- `∃y (x ↓⁺ y ∧ D(y) = D(x) + 1 ∧ C(y) = 0 ∧ μ(y))`. -/
def phiChild (N : ℕ) (μ : Fm α) : Fm α :=
  .ex .y
    (.and
      (.and
        (.and (desc Term.x Term.y) (valSucc N .D Term.x Term.y))
        (valEq N .C 0 Term.y))
      μ)

/-- The third conjunct of `φ_tree`: below the last cell of every configuration
of depth less than `2^N - 1` lie the first cells of a left and of a right
child. -/
def phiChildren (N : ℕ) : Fm α :=
  .all .x (Formula.imp
    (.and (valEq N .C (2 ^ N - 1) Term.x) (.neg (valEq N .D (2 ^ N - 1) Term.x)))
    (.and (phiChild N (unary .L Term.y)) (phiChild N (.neg (unary .L Term.y)))))

/-- The sentence `φ_tree`. -/
def phiTree (N : ℕ) : Fm α :=
  .and (.and (phiRoot N) (phiNext N)) (phiChildren N)

end Lax238815.TreeFormula
end

-- Lax238815.Runs
section
namespace Lax238815.Runs

open Lax238815.Syntax Lax238815.Semantics Lax238815.ConfigurationTree

open Lax238815.TreeFormula Lax238815.Machines

open Lax238815.SentenceCodes Lax238815.PolynomialTime

/-- (ii): some expansion of the `N`-configuration tree by `σ_aux` satisfies
`φ_tree ∧ θ`. -/
def TreeExpansion {α : Type} (N : ℕ) (θ : Fm α) : Prop :=
  ∃ P : α → Cell N → Prop, (expandBy (configTree N) P).Models (.and (phiTree N) θ)

/-- (iii): `φ_tree ∧ θ` has a finite model in which `↓⁺` is transitive. -/
def TransitiveModel {α : Type} (N : ℕ) (θ : Fm α) : Prop :=
  ∃ (B : Type) (_ : Finite B) (_ : Nonempty B) (𝔅 : Struct (Name α) Empty B),
    (∀ a b c : B, 𝔅.rel .desc [a, b] → 𝔅.rel .desc [b, c] → 𝔅.rel .desc [a, c]) ∧
      𝔅.Models (.and (phiTree N) θ)

/-- Lemma 5.3. The sentence `φ_{M,u}` is `F u`, `σ_aux` is the finite type
`α`, and `e` numbers the predicate names. -/
axiom runs (M : ATM) (k : ℕ) (hk : 1 ≤ k) (hM : M.WorksInTime fun n => 2 ^ (n ^ k)) :
    ∃ (r : ℕ) (α : Type) (_ : Finite α) (F : List M.Letter → Fm α) (e : Name α → ℕ),
      Function.Injective e ∧
      PolyTime (fun u : List M.Letter =>
        code (number e Empty.elim (Formula.and (phiTree (u.length ^ k + r)) (F u)))) ∧
      ∀ u : List M.Letter,
        F u ∈ (FO2 ∅ : Set (Fm α)) ∧
        (F u).preds ⊆ sigEnc (u.length ^ k + r) ∪ sigAux ∧
        (M.Accepts u ↔ TreeExpansion (u.length ^ k + r) (F u)) ∧
        (TreeExpansion (u.length ^ k + r) (F u) ↔ TransitiveModel (u.length ^ k + r) (F u))

end Lax238815.Runs
end
