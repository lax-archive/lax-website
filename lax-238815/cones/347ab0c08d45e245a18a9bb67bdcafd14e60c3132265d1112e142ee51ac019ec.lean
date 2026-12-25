-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Card
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Set.Card
import Mathlib.Data.Set.Lattice
import Mathlib.Logic.Function.Basic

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

/-- The constants of a term. -/
def Term.consts : Term κ → Set κ
  | .var _ => ∅
  | .const c => {c}

/-- The terms of an atom, in order. -/
def Atom.terms : Atom ν κ → List (Term κ)
  | .eq s t => [s, t]
  | .ord _ s t => [s, t]
  | .rel _ ts => ts

/-- The variables that occur in an atom. -/
def Atom.vars (a : Atom ν κ) : Set Var := {v | ∃ t ∈ a.terms, v ∈ t.vars}

/-- The constants that occur in an atom. -/
def Atom.consts (a : Atom ν κ) : Set κ := {c | ∃ t ∈ a.terms, c ∈ t.consts}

namespace Formula

/-- The conjunction of a list of formulas; the empty conjunction is `⊤`. -/
def bigAnd : List (Formula ν κ) → Formula ν κ
  | [] => .verum
  | φ :: l => .and φ (bigAnd l)

/-- `s = t`. -/
def eq (s t : Term κ) : Formula ν κ := .atom (.eq s t)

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

/-- A formula without quantifiers. -/
def QuantifierFree : Formula ν κ → Prop
  | .verum => True
  | .atom _ => True
  | .neg φ => φ.QuantifierFree
  | .and φ ψ => φ.QuantifierFree ∧ ψ.QuantifierFree
  | .or φ ψ => φ.QuantifierFree ∧ ψ.QuantifierFree
  | .ex _ _ => False
  | .all _ _ => False
  | .exGe _ _ _ => False

/-- The predicate symbols of a formula: the names that occur in it, each with
the arity it is used with. -/
def preds (φ : Formula ν κ) : Set (ν × ℕ) := {p | ∃ ts, Atom.rel p.1 ts ∈ φ.atoms ∧ ts.length = p.2}

/-- The constant symbols of a formula. -/
def consts (φ : Formula ν κ) : Set κ := {c | ∃ a ∈ φ.atoms, c ∈ a.consts}

/-- The distinguished symbols of a formula. -/
def ordSyms (φ : Formula ν κ) : Set OrdSym := {o | ∃ s t, Atom.ord o s t ∈ φ.atoms}

/-- The formula has no constants, and its predicates have arity `1` or `2`. -/
def UnaryBinary (φ : Formula ν κ) : Prop :=
  φ.consts = ∅ ∧ ∀ p ∈ φ.preds, p.2 = 1 ∨ p.2 = 2

end Formula

/-- `C²[O]`: the sentences of the two-variable fragment with counting
quantifiers whose distinguished symbols are in `O`. -/
def C2 (O : Set OrdSym) : Set (Formula ν κ) := {φ | φ.IsSentence ∧ φ.ordSyms ⊆ O}

/-- `FO²[O]`: the sentences of `C²[O]` without counting quantifiers. -/
def FO2 (O : Set OrdSym) : Set (Formula ν κ) := {φ | φ ∈ C2 O ∧ φ.CountingFree}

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

/-- The assignment `x ↦ a`, `y ↦ b`. -/
def asg (a b : A) : Var → A
  | .x => a
  | .y => b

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

-- Lax238815.OrderedStructures
section
namespace Lax238815.OrderedStructures

open Lax238815.Syntax Lax238815.Semantics

variable {ν κ A : Type}

/-- A (non-strict) linear order on `A`. -/
structure IsLinOrd (le : A → A → Prop) : Prop where
  /-- Reflexivity. -/
  refl : ∀ a, le a a
  /-- Antisymmetry. -/
  antisymm : ∀ a b, le a b → le b a → a = b
  /-- Transitivity. -/
  trans : ∀ a b c, le a b → le b c → le a c
  /-- Totality. -/
  total : ∀ a b, le a b ∨ le b a

/-- The strict part `≺` of `⪯`. -/
def strict (le : A → A → Prop) (a b : A) : Prop := le a b ∧ ¬ le b a

/-- The successor relation of `⪯`: `b` is strictly above `a`, and no element
lies strictly between them. -/
def succOf (le : A → A → Prop) (a b : A) : Prop :=
  strict le a b ∧ ¬ ∃ c, strict le a c ∧ strict le c b

/-- A structure is ordered, with respect to the set `O` of distinguished
symbols: every `⪯ᵢ ∈ O` is a linear order, and every `Sᵢ ∈ O` is the successor
relation of some linear order on the domain, namely of `⪯ᵢ` if `⪯ᵢ ∈ O`. -/
def Ordered (O : Set OrdSym) (𝔄 : Struct ν κ A) : Prop :=
  (∀ i, OrdSym.le i ∈ O → IsLinOrd (𝔄.ord (.le i))) ∧
  (∀ i, OrdSym.succ i ∈ O → ∃ le : A → A → Prop,
    IsLinOrd le ∧ 𝔄.ord (.succ i) = succOf le ∧
      (OrdSym.le i ∈ O → le = 𝔄.ord (.le i)))

end Lax238815.OrderedStructures
end

-- Lax238815.ScottNormalForm
section
namespace Lax238815.ScottNormalForm

open Lax238815.Syntax Lax238815.Semantics Lax238815.OrderedStructures

variable {ν κ : Type}

/-- The sentence `∀x∀y χ ∧ ⋀ᵢ ∀x∃y (x ≠ y ∧ χᵢ)`. -/
def scott {m : ℕ} (χ : Formula ν κ) (χs : Fin m → Formula ν κ) : Formula ν κ :=
  .and (.all .x (.all .y χ))
    (Formula.bigAnd (List.ofFn fun i =>
      .all .x (.ex .y (.and (.neg (Formula.eq Term.x Term.y)) (χs i)))))

/-- `χ` and `χ₁, …, χₘ` are the conjuncts of an `FO²[O]`-sentence in Scott
normal form: they are quantifier-free, and the sentence built from them is in
`FO²[O]`, has no constants, and has only predicates of arity `1` or `2`. -/
def IsNormalForm (O : Set OrdSym) {m : ℕ} (χ : Formula ν κ) (χs : Fin m → Formula ν κ) :
    Prop :=
  χ.QuantifierFree ∧ (∀ i, (χs i).QuantifierFree) ∧
    scott χ χs ∈ (FO2 O : Set (Formula ν κ)) ∧ (scott χ χs).UnaryBinary

end Lax238815.ScottNormalForm
end

-- Lax238815.Types
section
namespace Lax238815.Types

open Lax238815.Syntax Lax238815.Semantics Lax238815.OrderedStructures

variable {ν κ A : Type}

/-- The symbol of an atom belongs to the signature of `φ`: equality always
does, a distinguished symbol if it is in `O`, and a predicate symbol if it
occurs in `φ` with this arity. -/
def SymbolInSig (O : Set OrdSym) (φ : Formula ν κ) : Atom ν κ → Prop
  | .eq _ _ => True
  | .ord o _ _ => o ∈ O
  | .rel P ts => (P, ts.length) ∈ φ.preds

/-- The atoms over the signature of `φ` whose variables are among `V`. -/
def sigAtoms (O : Set OrdSym) (φ : Formula ν κ) (V : Set Var) : Set (Atom ν κ) :=
  {a | SymbolInSig O φ a ∧ a.consts ⊆ φ.consts ∧ a.vars ⊆ V}

/-- `tp^𝔄(a)`: the atoms in `x` over the signature of `φ` that hold at `a`. -/
def tp1 (O : Set OrdSym) (φ : Formula ν κ) (𝔄 : Struct ν κ A) (a : A) : Set (Atom ν κ) :=
  {α | α ∈ sigAtoms O φ {Var.x} ∧ 𝔄.HoldsAtom (asg a a) α}

/-- `α_φ`: the `1`-types over the signature of `φ`, that is, those realised in
finite ordered structures. -/
def oneTypes (O : Set OrdSym) (φ : Formula ν κ) : Set (Set (Atom ν κ)) :=
  {τ | ∃ (A : Type) (_ : Finite A) (_ : Nonempty A) (𝔄 : Struct ν κ A) (a : A),
    Ordered O 𝔄 ∧ τ = tp1 O φ 𝔄 a}

end Lax238815.Types
end

-- Lax238815.ProcessingLine
section
namespace Lax238815.ProcessingLine

open Lax238815.Syntax Lax238815.Semantics Lax238815.OrderedStructures

open Lax238815.Types Lax238815.ScottNormalForm

/-- The distinguished symbols with which Section 6 works after exchanging the
two orders: `⪯₁`, `⪯₂` and `S₂`. Its theorem is about `⪯₁`, `S₁` and `⪯₂`. -/
def O : Set OrdSym := {OrdSym.le 1, OrdSym.le 2, OrdSym.succ 2}

/-- The two sides `↓` (below, processed) and `↑` (above, to be processed) of a
line. -/
inductive Side
  | below
  | above

/-- The two kinds of extremal elements: `min` (leftmost) and `max`
(rightmost). -/
inductive Extreme
  | min
  | max

variable {ν κ U : Type}

/-- `le` is a linear order on the set `X`. -/
structure IsLinOrdOn (X : Set U) (le : U → U → Prop) : Prop where
  /-- Reflexivity. -/
  refl : ∀ a ∈ X, le a a
  /-- Antisymmetry. -/
  antisymm : ∀ a ∈ X, ∀ b ∈ X, le a b → le b a → a = b
  /-- Transitivity. -/
  trans : ∀ a ∈ X, ∀ b ∈ X, ∀ c ∈ X, le a b → le b c → le a c
  /-- Totality. -/
  total : ∀ a ∈ X, ∀ b ∈ X, le a b ∨ le b a

/-- `min(X)` and `max(X)`, read as operators: the `k` leftmost, respectively
rightmost, elements of `X` in the order `le`, or all of `X` if it is smaller.
An element is among the `k` leftmost if fewer than `k` elements of `X` lie
strictly to its left. -/
def extremal (le : U → U → Prop) (k : ℕ) : Extreme → Set U → Set U
  | .min, X => {b | b ∈ X ∧ {c | c ∈ X ∧ strict le c b}.ncard < k}
  | .max, X => {b | b ∈ X ∧ {c | c ∈ X ∧ strict le b c}.ncard < k}

/-- The data of a line: a structure on the universe of names, the domain `P`,
the distinguished element, the sets `B^{δ,η}`, and the partial witness
sets. -/
structure Line (ν κ U : Type) where
  /-- The structure `λ`; only its part on the domain matters. -/
  str : Struct ν κ U
  /-- The domain `P`. -/
  dom : Set U
  /-- The distinguished element `a`. -/
  a : U
  /-- The sets `B^{δ,η}`. -/
  B : Side → Extreme → Set U
  /-- The partial witness sets `wst^λ(b)`. -/
  wst : U → Set U

namespace Line

variable (ℓ : Line ν κ U)

/-- `P^↓`: the elements of the line below it, the distinguished element
included. -/
def below : Set U := {b | b ∈ ℓ.dom ∧ ℓ.str.ord (.le 2) b ℓ.a}

/-- `P^↑`: the elements of the line above it. -/
def above : Set U := {b | b ∈ ℓ.dom ∧ strict (ℓ.str.ord (.le 2)) ℓ.a b}

/-- `P^δ`. -/
def side : Side → Set U
  | .below => ℓ.below
  | .above => ℓ.above

/-- `X(α)`: the elements of `X` whose `1`-type in the line is `α`. -/
def ofType (φ : Formula ν κ) (α : Set (Atom ν κ)) (X : Set U) : Set U :=
  {b | b ∈ X ∧ tp1 O φ ℓ.str b = α}

/-- `min(X)` and `max(X)` for `k` elements, taken in the order `⪯₁` of the
line. -/
def extreme (k : ℕ) (η : Extreme) (X : Set U) : Set U :=
  extremal (ℓ.str.ord (.le 1)) k η X

end Line

/-- A processing line for the sentence in Scott normal form with conjuncts `χ`
and `χ₁, …, χₘ`. -/
structure IsProcessingLine {m : ℕ} (χ : Formula ν κ) (χs : Fin m → Formula ν κ)
    (ℓ : Line ν κ U) : Prop where
  /-- The line is finite. -/
  finite : ℓ.dom.Finite
  /-- The distinguished element belongs to the line. -/
  a_mem : ℓ.a ∈ ℓ.dom
  /-- `B^{δ,η} ⊆ P`. -/
  B_sub : ∀ δ η, ℓ.B δ η ⊆ ℓ.dom
  /-- `wst^λ(b) ⊆ P ∖ {b}`. -/
  wst_sub : ∀ b ∈ ℓ.dom, ℓ.wst b ⊆ ℓ.dom \ {b}
  /-- At most `m` recorded witnesses. -/
  wst_card : ∀ b ∈ ℓ.dom, (ℓ.wst b).ncard ≤ m
  /-- (L1): `⪯₁` is a linear order. -/
  L1_le₁ : IsLinOrdOn ℓ.dom (ℓ.str.ord (.le 1))
  /-- (L1): `⪯₂` is a linear order. -/
  L1_le₂ : IsLinOrdOn ℓ.dom (ℓ.str.ord (.le 2))
  /-- (L1): every realised `1`-type entails `χ(x, x)`. -/
  L1_one : ∀ b ∈ ℓ.dom, ℓ.str.Sat (asg b b) χ
  /-- (L1): every realised `2`-type entails `χ(x, y)`. -/
  L1_two : ∀ b ∈ ℓ.dom, ∀ c ∈ ℓ.dom, b ≠ c → ℓ.str.Sat (asg b c) χ
  /-- (L1): every `S₂`-edge points to the immediate successor in the local
  `⪯₂`-order. -/
  L1_succ : ∀ b ∈ ℓ.dom, ∀ c ∈ ℓ.dom, ℓ.str.ord (.succ 2) b c →
    strict (ℓ.str.ord (.le 2)) b c ∧
      ¬ ∃ d ∈ ℓ.dom, strict (ℓ.str.ord (.le 2)) b d ∧ strict (ℓ.str.ord (.le 2)) d c
  /-- (L2): `B^{δ,η}(α) = η(P^δ(α))`. -/
  L2 : ∀ α ∈ oneTypes O (scott χ χs), ∀ δ η,
    ℓ.ofType (scott χ χs) α (ℓ.B δ η) =
      ℓ.extreme (m + 1) η (ℓ.ofType (scott χ χs) α (ℓ.side δ))
  /-- (L3): at the distinguished element all demands are served. -/
  L3 : ∀ t : Fin m, ∃ w ∈ ℓ.wst ℓ.a, ℓ.str.Sat (asg ℓ.a w) (χs t)

end Lax238815.ProcessingLine
end

-- Lax238815.GluingRules
section
namespace Lax238815.GluingRules

open Lax238815.Syntax Lax238815.Semantics Lax238815.OrderedStructures

open Lax238815.Types Lax238815.ScottNormalForm Lax238815.ProcessingLine

variable {ν κ U : Type}

/-- The structures `𝔄` and `𝔅` induce the same substructure on `X`, over the
signature of `φ`. -/
def SameOn (φ : Formula ν κ) (X : Set U) (𝔄 𝔅 : Struct ν κ U) : Prop :=
  (∀ p ∈ φ.preds, ∀ ts : List U, ts.length = p.2 → (∀ t ∈ ts, t ∈ X) →
    (𝔄.rel p.1 ts ↔ 𝔅.rel p.1 ts)) ∧
  (∀ o ∈ O, ∀ b ∈ X, ∀ c ∈ X, 𝔄.ord o b c ↔ 𝔅.ord o b c)

/-- `T_{i,α}`, for consecutive lines `ℓ = λᵢ` and `ℓ' = λᵢ₊₁`: the set
`{aᵢ₊₁}` if the `1`-type of `aᵢ₊₁` in `λᵢ` is `α`, and the empty set
otherwise. -/
def crossing (φ : Formula ν κ) (ℓ ℓ' : Line ν κ U) (α : Set (Atom ν κ)) : Set U :=
  {b | b = ℓ'.a ∧ tp1 O φ ℓ.str ℓ'.a = α}

/-- The rules (G1)–(G4) for two consecutive lines `ℓ = λᵢ` and
`ℓ' = λᵢ₊₁`. -/
structure Glue {m : ℕ} (χ : Formula ν κ) (χs : Fin m → Formula ν κ) (ℓ ℓ' : Line ν κ U) :
    Prop where
  /-- (G1): `aᵢ, aᵢ₊₁ ∈ Pᵢ ∩ Pᵢ₊₁`. -/
  G1_mem : ℓ.a ∈ ℓ.dom ∩ ℓ'.dom ∧ ℓ'.a ∈ ℓ.dom ∩ ℓ'.dom
  /-- (G1): `S₂(aᵢ, aᵢ₊₁)` holds in both lines. -/
  G1_succ : ℓ.str.ord (.succ 2) ℓ.a ℓ'.a ∧ ℓ'.str.ord (.succ 2) ℓ.a ℓ'.a
  /-- (G2): both lines induce the same substructure on `Pᵢ ∩ Pᵢ₊₁`. -/
  G2_same : SameOn (scott χ χs) (ℓ.dom ∩ ℓ'.dom) ℓ.str ℓ'.str
  /-- (G2): witness continuity. -/
  G2_wst : ∀ b ∈ ℓ.dom ∩ ℓ'.dom, ℓ.wst b ∩ ℓ'.dom = ℓ'.wst b ∩ ℓ.dom
  /-- (G3): `Pᵢ^↑ ∖ {aᵢ₊₁} ⊆ Pᵢ₊₁^↑`. -/
  G3_above : ℓ.above \ {ℓ'.a} ⊆ ℓ'.above
  /-- (G3): `Pᵢ₊₁^↓ ∖ {aᵢ₊₁} ⊆ Pᵢ^↓`. -/
  G3_below : ℓ'.below \ {ℓ'.a} ⊆ ℓ.below
  /-- (G4): `Bᵢ₊₁^{↓,η}(α) = η(Bᵢ^{↓,η}(α) ∪ T_{i,α})`, with `η` taken in
  `λᵢ`. -/
  G4_below : ∀ α ∈ oneTypes O (scott χ χs), ∀ η,
    ℓ'.ofType (scott χ χs) α (ℓ'.B .below η) =
      ℓ.extreme (m + 1) η
        (ℓ.ofType (scott χ χs) α (ℓ.B .below η) ∪ crossing (scott χ χs) ℓ ℓ' α)
  /-- (G4): `Bᵢ^{↑,η}(α) = η(Bᵢ₊₁^{↑,η}(α) ∪ T_{i,α})`, with `η` taken in
  `λᵢ₊₁`. -/
  G4_above : ∀ α ∈ oneTypes O (scott χ χs), ∀ η,
    ℓ.ofType (scott χ χs) α (ℓ.B .above η) =
      ℓ'.extreme (m + 1) η
        (ℓ'.ofType (scott χ χs) α (ℓ'.B .above η) ∪ crossing (scott χ χs) ℓ ℓ' α)

/-- The line is initial: `P^↓ = {a}`. -/
def Initial (ℓ : Line ν κ U) : Prop := ℓ.below = {ℓ.a}

/-- The line is final: `P^↑ = ∅`. -/
def Final (ℓ : Line ν κ U) : Prop := ℓ.above = ∅

/-- The sequence `ls` consists of processing lines and satisfies the gluing
rules: its first line is initial, its last line is final, and (G1)–(G4) hold
for every two consecutive lines. -/
structure Satisfied {m : ℕ} (χ : Formula ν κ) (χs : Fin m → Formula ν κ)
    (ls : List (Line ν κ U)) : Prop where
  /-- The sequence has at least one line. -/
  nonempty : ls ≠ []
  /-- Every member of the sequence is a processing line. -/
  lines : ∀ ℓ ∈ ls, IsProcessingLine χ χs ℓ
  /-- The first line is initial. -/
  initial : ∀ ℓ, ls.head? = some ℓ → Initial ℓ
  /-- The last line is final. -/
  final : ∀ ℓ, ls.getLast? = some ℓ → Final ℓ
  /-- (G1)–(G4) hold for consecutive lines. -/
  glue : ∀ (i : ℕ) (ℓ ℓ' : Line ν κ U), ls[i]? = some ℓ → ls[i + 1]? = some ℓ' →
    Glue χ χs ℓ ℓ'

end Lax238815.GluingRules
end

-- Lax238815.LinesOfModel
section
namespace Lax238815.LinesOfModel

open Lax238815.Syntax Lax238815.Semantics Lax238815.OrderedStructures

open Lax238815.Types Lax238815.ScottNormalForm Lax238815.ProcessingLine

variable {ν κ : Type}

/-- A model of the sentence `∀x∀y χ ∧ ⋀ᵢ ∀x∃y (x ≠ y ∧ χᵢ)` built from `χ`
and `χ₁, …, χₘ`: an ordered structure satisfying it, with a fixed witnessing
set of size at most `m` for every element. -/
structure Model {m : ℕ} (χ : Formula ν κ) (χs : Fin m → Formula ν κ) (A : Type) where
  /-- The underlying structure. -/
  str : Struct ν κ A
  /-- The structure is ordered. -/
  ordered : Ordered O str
  /-- The structure satisfies the sentence. -/
  models : str.Models (scott χ χs)
  /-- The fixed witnessing set `wst^𝔄(a)` of every element. -/
  wst : A → Set A
  /-- `wst^𝔄(a) ⊆ A ∖ {a}`. -/
  wst_ne : ∀ a, a ∉ wst a
  /-- Every demand of `a` is served by some witness. -/
  wst_serves : ∀ a (t : Fin m), ∃ w ∈ wst a, str.Sat (asg a w) (χs t)
  /-- Every witness of `a` serves some demand. -/
  wst_used : ∀ a, ∀ w ∈ wst a, ∃ t : Fin m, str.Sat (asg a w) (χs t)
  /-- At most `m` witnesses. -/
  wst_card : ∀ a, (wst a).ncard ≤ m

/-- The direction opposite to `δ`. -/
def opp : Side → Side
  | .below => .above
  | .above => .below

namespace Model

variable {m : ℕ} {χ : Formula ν κ} {χs : Fin m → Formula ν κ} {A : Type}

variable (𝔄 : Model χ χs A)

/-- `A_a^δ`: the elements below the line of `a`, that is, with `b ⪯₂ a`, and
the elements above it, that is, all others. -/
def side (a : A) : Side → Set A
  | .below => {b | 𝔄.str.ord (.le 2) b a}
  | .above => {b | ¬ 𝔄.str.ord (.le 2) b a}

/-- `X(α)`: the elements of `X` of `1`-type `α` in `𝔄`. -/
def ofType (α : Set (Atom ν κ)) (X : Set A) : Set A :=
  {b | b ∈ X ∧ tp1 O (scott χ χs) 𝔄.str b = α}

/-- `B_a^{δ,η}`: the union over `α` of `η(A_a^δ(α))`, with extrema taken in
`𝔄`. -/
def B (a : A) (δ : Side) (η : Extreme) : Set A :=
  {b | ∃ α ∈ oneTypes O (scott χ χs),
    b ∈ extremal (𝔄.str.ord (.le 1)) (m + 1) η (𝔄.ofType α (𝔄.side a δ))}

/-- `B_a`: the union of the four sets `B_a^{δ,η}`. -/
def Ball (a : A) : Set A := {b | ∃ δ η, b ∈ 𝔄.B a δ η}

/-- `C_a^{δ,×}`: the elements on the side opposite to `δ` with a witness on
the side `δ` outside `B_a`. -/
def Ccross (a : A) (δ : Side) : Set A :=
  {b | b ∈ 𝔄.side a (opp δ) ∧ (𝔄.wst b ∩ (𝔄.side a δ \ 𝔄.Ball a)).Nonempty}

/-- `C_a^{δ,wst}`: the witnesses of the elements of `C_a^{δ,×}` that lie on
the side `δ` outside `B_a`. -/
def Cwst (a : A) (δ : Side) : Set A :=
  {w | (∃ b ∈ 𝔄.Ccross a δ, w ∈ 𝔄.wst b) ∧ w ∈ 𝔄.side a δ \ 𝔄.Ball a}

/-- `C_a`: the union of the four exceptional sets. -/
def Call (a : A) : Set A := {b | ∃ δ, b ∈ 𝔄.Ccross a δ ∨ b ∈ 𝔄.Cwst a δ}

/-- `P_a`: the element `a`, its `S₂`-neighbours, its witnesses, and the
elements of `B_a` and `C_a`. -/
def P (a : A) : Set A :=
  {b | b = a ∨ 𝔄.str.ord (.succ 2) a b ∨ 𝔄.str.ord (.succ 2) b a ∨
    b ∈ 𝔄.wst a ∨ b ∈ 𝔄.Ball a ∨ b ∈ 𝔄.Call a}

/-- `pl^𝔄(a)`: the processing line of `a`. -/
def lineOf (a : A) : Line ν κ A where
  str := 𝔄.str
  dom := 𝔄.P a
  a := a
  B := 𝔄.B a
  wst := fun b => 𝔄.wst b ∩ 𝔄.P a

end Model

end Lax238815.LinesOfModel
end

-- Lax238815.ModelGluing
section
namespace Lax238815.ModelGluing

open Lax238815.Syntax Lax238815.OrderedStructures Lax238815.ScottNormalForm

open Lax238815.ProcessingLine Lax238815.LinesOfModel Lax238815.GluingRules

/-- Lemma 6.6. -/
axiom model_gluing {ν κ : Type} {m : ℕ} (χ : Formula ν κ) (χs : Fin m → Formula ν κ)
    (hφ : IsNormalForm O χ χs)
    (A : Type) [Finite A] [Nonempty A] (𝔄 : Model χ χs A) (as : List A)
    (hsorted : as.Pairwise (strict (𝔄.str.ord (.le 2)))) (hall : ∀ a : A, a ∈ as) :
    Satisfied χ χs (as.map 𝔄.lineOf)

end Lax238815.ModelGluing
end
