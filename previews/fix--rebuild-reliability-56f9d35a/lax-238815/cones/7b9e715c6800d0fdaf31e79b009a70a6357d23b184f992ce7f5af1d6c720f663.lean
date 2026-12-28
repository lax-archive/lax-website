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

/-- The predicate symbols of a formula: the names that occur in it, each with
the arity it is used with. -/
def preds (φ : Formula ν κ) : Set (ν × ℕ) := {p | ∃ ts, Atom.rel p.1 ts ∈ φ.atoms ∧ ts.length = p.2}

/-- The distinguished symbols of a formula. -/
def ordSyms (φ : Formula ν κ) : Set OrdSym := {o | ∃ s t, Atom.ord o s t ∈ φ.atoms}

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

end Lax238815.TreeFormula
end

-- Lax238815.TreeHom
section
namespace Lax238815.TreeHom

open Lax238815.Semantics Lax238815.ConfigurationTree

/-- `h` is a tree homomorphism from the `N`-configuration tree into `𝔅`. -/
def IsTreeHom (N : ℕ) {B : Type} (𝔅 : Struct (Name Empty) Empty B) (h : Cell N → B) : Prop :=
  (∀ P : Name Empty, IsEncUnary N P →
    ∀ a, (configTree N).rel P [a] ↔ 𝔅.rel P [h a]) ∧
  (∀ a b, (configTree N).rel .desc [a, b] → 𝔅.rel .desc [h a, h b])

end Lax238815.TreeHom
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

-- Lax238815.Pullback
section
namespace Lax238815.Pullback

open Lax238815.Syntax Lax238815.Semantics Lax238815.ConfigurationTree

open Lax238815.TreeFormula Lax238815.TreeHom Lax238815.UniversalSentences

/-- Lemma B.3. -/
axiom pullback {α B : Type} [Finite B] [Nonempty B] (N : ℕ)
    (𝔅 : Struct (Name Empty) Empty B) (h : Cell N → B) (hh : IsTreeHom N 𝔅 h)
    (P : α → B → Prop) (θ : Fm α) (hθ : θ.IsSentence)
    (hsig : θ.preds ⊆ sigEnc N ∪ sigAux) (hord : θ.ordSyms = ∅)
    (hu : Universal θ) (he : EqualityFree θ) (hd : OnlyNegatively .desc θ) :
    (expandBy 𝔅 P).Models θ →
      (expandBy (configTree N) fun p c => P p (h c)).Models θ

end Lax238815.Pullback
end
