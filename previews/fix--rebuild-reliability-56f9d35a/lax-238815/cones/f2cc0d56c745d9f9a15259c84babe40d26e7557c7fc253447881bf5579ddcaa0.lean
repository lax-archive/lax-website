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

/-- `φ ↔ ψ`. -/
def iff (φ ψ : Formula ν κ) : Formula ν κ := .and (imp φ ψ) (imp ψ φ)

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

-- Lax238815.ArityReduction
section
namespace Lax238815.ArityReduction

open Lax238815.Syntax Lax238815.Semantics Lax238815.OrderedStructures

variable {ν κ : Type}

/-- `Γ`: the atoms of `φ` whose predicate has arity `0` or at least `3`. -/
def Gamma (φ : Formula ν κ) : Set (Atom ν κ) :=
  {γ | γ ∈ φ.atoms ∧ ∃ R ts, γ = Atom.rel R ts ∧ (ts.length = 0 ∨ 3 ≤ ts.length)}

/-- A substitution: a map from `{x, y}` to the constants of `φ` and the
variables. -/
def IsSubst (φ : Formula ν κ) (ρ : Var → Term κ) : Prop :=
  ∀ v, (∃ v', ρ v = Term.var v') ∨ (∃ c ∈ φ.consts, ρ v = Term.const c)

/-- A substitution applied to a term: constants are left alone. -/
def substTerm (ρ : Var → Term κ) : Term κ → Term κ
  | .var v => ρ v
  | .const c => .const c

/-- A substitution applied to an atom. -/
def substAtom (ρ : Var → Term κ) : Atom ν κ → Atom ν κ
  | .eq s t => .eq (substTerm ρ s) (substTerm ρ t)
  | .ord o s t => .ord o (substTerm ρ s) (substTerm ρ t)
  | .rel R ts => .rel R (ts.map (substTerm ρ))

/-- `Γ⁺`: the atoms `ρ(γ)` for `γ ∈ Γ` and substitutions `ρ`. -/
def GammaPlus (φ : Formula ν κ) : Set (Atom ν κ) :=
  {γ' | ∃ γ ∈ Gamma φ, ∃ ρ, IsSubst φ ρ ∧ γ' = substAtom ρ γ}

/-- The atom `P_γ(s, t)` of the fresh binary predicate `P_γ`. -/
def fresh (γ : Atom ν κ) (s t : Term κ) : Formula (ν ⊕ Atom ν κ) κ :=
  Formula.rel (Sum.inr γ) [s, t]

/-- An atom of `φ` in the output: `P_γ(x, y)` if `γ ∈ Γ`, and the atom itself
otherwise. -/
def hatAtom : Atom ν κ → Formula (ν ⊕ Atom ν κ) κ
  | .eq s t => .atom (.eq s t)
  | .ord o s t => .atom (.ord o s t)
  | .rel R ts =>
      if ts.length = 0 ∨ 3 ≤ ts.length then fresh (.rel R ts) Term.x Term.y
      else Formula.rel (Sum.inl R) ts

/-- `φ̂`: the formula `φ` with every `γ ∈ Γ` replaced by `P_γ(x, y)`. -/
def hat : Formula ν κ → Formula (ν ⊕ Atom ν κ) κ
  | .verum => .verum
  | .atom a => hatAtom a
  | .neg φ => .neg (hat φ)
  | .and φ ψ => .and (hat φ) (hat ψ)
  | .or φ ψ => .or (hat φ) (hat ψ)
  | .ex v φ => .ex v (hat φ)
  | .all v φ => .all v (hat φ)
  | .exGe n v φ => .exGe n v (hat φ)

/-- The sentence `(♥)` for `γ` and `ρ`:
`∀x∀y (P_{ρ(γ)}(x, y) ↔ P_γ(ρ(x), ρ(y)))`. -/
def heart (γ : Atom ν κ) (ρ : Var → Term κ) : Formula (ν ⊕ Atom ν κ) κ :=
  .all .x (.all .y (Formula.iff (fresh (substAtom ρ γ) Term.x Term.y) (fresh γ (ρ .x) (ρ .y))))

/-- `𝔅` is an ordered model of the output of Step 2 for `φ`, in which distinct
constants of `φ` denote distinct elements. -/
structure IsOutputModel {B : Type} (O : Set OrdSym) (φ : Formula ν κ)
    (𝔅 : Struct (ν ⊕ Atom ν κ) κ B) : Prop where
  /-- The structure is ordered. -/
  ordered : Ordered O 𝔅
  /-- Distinct constants denote distinct elements. -/
  distinct : ∀ c ∈ φ.consts, ∀ d ∈ φ.consts, 𝔅.const c = 𝔅.const d → c = d
  /-- The structure satisfies `∀x∀y φ̂`. -/
  hat : 𝔅.Models (.all .x (.all .y (hat φ)))
  /-- The structure satisfies every sentence `(♥)`. -/
  heart : ∀ γ ∈ GammaPlus φ, ∀ ρ, IsSubst φ ρ → 𝔅.Models (heart γ ρ)

/-- `w[b̄]`: the tuple obtained from the word `w` by replacing `x` by `b₁`,
`y` by `b₂`, and every constant by the element that it denotes. -/
def tuple {μ B : Type} (𝔅 : Struct μ κ B) (w : List (Term κ)) (b₁ b₂ : B) : List B :=
  w.map (𝔅.val (asg b₁ b₂))

end Lax238815.ArityReduction
end

-- Lax238815.FaithfulSteps
section
namespace Lax238815.FaithfulSteps
end Lax238815.FaithfulSteps
end

-- Lax238815.EqualConstants
section
namespace Lax238815.EqualConstants
end Lax238815.EqualConstants
end

-- Lax238815.ArityFaithful
section
namespace Lax238815.ArityFaithful

open Lax238815.Syntax Lax238815.Semantics Lax238815.OrderedStructures

open Lax238815.ArityReduction Lax238815.FaithfulSteps Lax238815.EqualConstants

variable {ν κ : Type}

/-- The structure `𝔄` obtained from `𝔅`: every predicate `R` is interpreted,
at arity `0` or at least `3`, as the set of all tuples `w[b̄]` with
`R(w) ∈ Γ⁺` and `𝔅 ⊨ P_{R(w)}[b̄]`. Everything else is as in `𝔅`. -/
def back {B : Type} (φ : Formula ν κ) (𝔅 : Struct (ν ⊕ Atom ν κ) κ B) : Struct ν κ B where
  rel R as :=
    if as.length = 0 ∨ 3 ≤ as.length then
      ∃ (w : List (Term κ)) (b₁ b₂ : B), Atom.rel R w ∈ GammaPlus φ ∧
        as = tuple 𝔅 w b₁ b₂ ∧ 𝔅.Sat (asg b₁ b₂) (fresh (Atom.rel R w) Term.x Term.y)
    else 𝔅.rel (Sum.inl R) as
  const := 𝔅.const
  ord := 𝔅.ord

/-- `𝔄 ⊨ γ[b̄]` if and only if `𝔅 ⊨ P_γ[b̄]`, for all `γ ∈ Γ⁺` and
`b̄ ∈ B²`. -/
axiom back_atom {B : Type} [Finite B] [Nonempty B] (O : Set OrdSym) (φ : Formula ν κ)
    (hφ : φ ∈ (C2 O : Set (Formula ν κ)))
    (𝔅 : Struct (ν ⊕ Atom ν κ) κ B) (h𝔅 : IsOutputModel O φ 𝔅)
    (γ : Atom ν κ) (hγ : γ ∈ GammaPlus φ) (b₁ b₂ : B) :
    (back φ 𝔅).Sat (asg b₁ b₂) (.atom γ) ↔ 𝔅.Sat (asg b₁ b₂) (fresh γ Term.x Term.y)

end Lax238815.ArityFaithful
end
