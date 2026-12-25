-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Card
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Set.Card
import Mathlib.Data.Set.Lattice
import Mathlib.Logic.Function.Basic
import Mathlib.SetTheory.Cardinal.Finite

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

/-- `φ → ψ`. -/
def imp (φ ψ : Formula ν κ) : Formula ν κ := .or (.neg φ) ψ

/-- `s = t`. -/
def eq (s t : Term κ) : Formula ν κ := .atom (.eq s t)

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

/-- The predicate symbols of a formula: the names that occur in it, each with
the arity it is used with. -/
def preds (φ : Formula ν κ) : Set (ν × ℕ) := {p | ∃ ts, Atom.rel p.1 ts ∈ φ.atoms ∧ ts.length = p.2}

/-- The constant symbols of a formula. -/
def consts (φ : Formula ν κ) : Set κ := {c | ∃ a ∈ φ.atoms, c ∈ a.consts}

/-- The distinguished symbols of a formula. -/
def ordSyms (φ : Formula ν κ) : Set OrdSym := {o | ∃ s t, Atom.ord o s t ∈ φ.atoms}

end Formula

/-- `C²[O]`: the sentences of the two-variable fragment with counting
quantifiers whose distinguished symbols are in `O`. -/
def C2 (O : Set OrdSym) : Set (Formula ν κ) := {φ | φ.IsSentence ∧ φ.ordSyms ⊆ O}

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

-- Lax238815.FaithfulSteps
section
namespace Lax238815.FaithfulSteps

open Lax238815.Syntax Lax238815.Semantics Lax238815.OrderedStructures

variable {ν κ : Type}

/-- A step is faithful for domains with at least `n` elements: for every
finite `A` with at least `n` elements, the input has an ordered model with
domain `A` (`In A`) if and only if the output of some run `r` has one
(`Out r A`). -/
def FaithfulFrom (n : ℕ) {ι : Type} (In : Type → Prop) (Out : ι → Type → Prop) : Prop :=
  ∀ (A : Type) [Finite A], n ≤ Nat.card A → (In A ↔ ∃ r : ι, Out r A)

end Lax238815.FaithfulSteps
end

-- Lax238815.EqualConstants
section
namespace Lax238815.EqualConstants

open Lax238815.Syntax Lax238815.Semantics Lax238815.OrderedStructures

open Lax238815.FaithfulSteps

variable {ν κ : Type}

/-- `φ` has an ordered model with domain `A` in which distinct constants of
`φ` denote distinct elements. -/
def DistinctModelOn (O : Set OrdSym) (A : Type) (φ : Formula ν κ) : Prop :=
  ∃ 𝔄 : Struct ν κ A, Ordered O 𝔄 ∧ 𝔄.Models φ ∧
    ∀ c ∈ φ.consts, ∀ d ∈ φ.consts, 𝔄.const c = 𝔄.const d → c = d

end Lax238815.EqualConstants
end

-- Lax238815.ConstantElimination
section
namespace Lax238815.ConstantElimination

open Lax238815.Syntax Lax238815.Semantics Lax238815.OrderedStructures

open Lax238815.FaithfulSteps Lax238815.EqualConstants

variable {ν κ : Type}

/-- A term with the constant `c` replaced by the variable `u`. -/
def replTerm [DecidableEq κ] (c : κ) (u : Var) : Term κ → Term κ
  | .var v => .var v
  | .const d => if d = c then .var u else .const d

/-- `γ'`: the atom `γ` with the constant `c` replaced by the variable `u`. -/
def replAtom [DecidableEq κ] (c : κ) (u : Var) : Atom ν κ → Atom ν κ
  | .eq s t => .eq (replTerm c u s) (replTerm c u t)
  | .ord o s t => .ord o (replTerm c u s) (replTerm c u t)
  | .rel P ts => .rel P (ts.map (replTerm c u))

/-- An atom of the input in the output: the old names are kept. -/
def oldAtom : Atom ν κ → Atom (ν ⊕ κ) κ
  | .eq s t => .eq s t
  | .ord o s t => .ord o s t
  | .rel P ts => .rel (Sum.inl P) ts

/-- The atom `P_c(u)` of the fresh unary predicate `P_c`. -/
def mark (c : κ) (u : Var) : Formula (ν ⊕ κ) κ :=
  Formula.rel (Sum.inr c) [Term.var u]

/-- `ElimAtom γ ψ`: the formula `ψ` is obtained from the atom `γ` by
replacing, as long as the atom at hand contains a constant `c`, this atom by
`∃u (P_c(u) ∧ γ')`, where `u` does not occur in it. -/
inductive ElimAtom [DecidableEq κ] : Atom ν κ → Formula (ν ⊕ κ) κ → Prop
  | done (γ : Atom ν κ) (h : γ.consts = ∅) : ElimAtom γ (.atom (oldAtom γ))
  | step (γ : Atom ν κ) (c : κ) (u : Var) (ψ : Formula (ν ⊕ κ) κ)
      (hc : c ∈ γ.consts) (hu : u ∉ γ.vars) (h : ElimAtom (replAtom c u γ) ψ) :
      ElimAtom γ (.ex u (.and (mark c u) ψ))

/-- `Elim φ φ'`: the formula `φ'` is obtained from `φ` by eliminating the
constants from every atom. -/
inductive Elim [DecidableEq κ] : Formula ν κ → Formula (ν ⊕ κ) κ → Prop
  | verum : Elim .verum .verum
  | atom (γ : Atom ν κ) (ψ : Formula (ν ⊕ κ) κ) (h : ElimAtom γ ψ) : Elim (.atom γ) ψ
  | neg (φ : Formula ν κ) (φ' : Formula (ν ⊕ κ) κ) (h : Elim φ φ') : Elim (.neg φ) (.neg φ')
  | and (φ ψ : Formula ν κ) (φ' ψ' : Formula (ν ⊕ κ) κ) (h₁ : Elim φ φ') (h₂ : Elim ψ ψ') :
      Elim (.and φ ψ) (.and φ' ψ')
  | or (φ ψ : Formula ν κ) (φ' ψ' : Formula (ν ⊕ κ) κ) (h₁ : Elim φ φ') (h₂ : Elim ψ ψ') :
      Elim (.or φ ψ) (.or φ' ψ')
  | ex (v : Var) (φ : Formula ν κ) (φ' : Formula (ν ⊕ κ) κ) (h : Elim φ φ') :
      Elim (.ex v φ) (.ex v φ')
  | all (v : Var) (φ : Formula ν κ) (φ' : Formula (ν ⊕ κ) κ) (h : Elim φ φ') :
      Elim (.all v φ) (.all v φ')
  | exGe (n : ℕ) (v : Var) (φ : Formula ν κ) (φ' : Formula (ν ⊕ κ) κ) (h : Elim φ φ') :
      Elim (.exGe n v φ) (.exGe n v φ')

/-- The conjunct `∃x P_c(x)`. -/
def someMark (c : κ) : Formula (ν ⊕ κ) κ := .ex .x (mark c .x)

/-- The conjunct `∀x∀y (P_c(x) ∧ P_c(y) → x = y)`. -/
def oneMark (c : κ) : Formula (ν ⊕ κ) κ :=
  .all .x (.all .y (Formula.imp (.and (mark c .x) (mark c .y)) (Formula.eq Term.x Term.y)))

/-- The conjunct `∀x ¬(P_c(x) ∧ P_d(x))`. -/
def apartMarks (c d : κ) : Formula (ν ⊕ κ) κ :=
  .all .x (.neg (.and (mark c .x) (mark d .x)))

/-- The conjuncts added at the end of Step 3 for the constants of `φ`. -/
def Added (φ : Formula ν κ) : Set (Formula (ν ⊕ κ) κ) :=
  {σ | (∃ c ∈ φ.consts, σ = someMark c ∨ σ = oneMark c) ∨
    ∃ c ∈ φ.consts, ∃ d ∈ φ.consts, c ≠ d ∧ σ = apartMarks c d}

/-- `𝔅` is an ordered model of the output of Step 3 for `φ`, where `φ'` is
`φ` with the constants eliminated from its atoms. -/
def IsOutputModel {B : Type} (O : Set OrdSym) (φ : Formula ν κ) (φ' : Formula (ν ⊕ κ) κ)
    (𝔅 : Struct (ν ⊕ κ) κ B) : Prop :=
  Ordered O 𝔅 ∧ 𝔅.Models φ' ∧ ∀ σ ∈ Added φ, 𝔅.Models σ

/-- Step 3 is faithful, for one-element domains as well: the input has an
ordered model with domain `A` in which distinct constants denote distinct
elements if and only if the output has an ordered model with domain `A`. -/
axiom constant_elimination [DecidableEq κ] (O : Set OrdSym) (φ : Formula ν κ)
    (hφ : φ ∈ (C2 O : Set (Formula ν κ))) (har : ∀ p ∈ φ.preds, p.2 = 1 ∨ p.2 = 2)
    (φ' : Formula (ν ⊕ κ) κ) (helim : Elim φ φ') :
    FaithfulFrom 1 (fun A => DistinctModelOn O A φ)
      (fun (_ : Unit) A => ∃ 𝔅 : Struct (ν ⊕ κ) κ A, IsOutputModel O φ φ' 𝔅)

end Lax238815.ConstantElimination
end
