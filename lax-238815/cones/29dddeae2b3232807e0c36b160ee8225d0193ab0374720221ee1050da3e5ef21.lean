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

/-- `s = t`. -/
def eq (s t : Term κ) : Formula ν κ := .atom (.eq s t)

/-- `s ⪯ᵢ t`. -/
def le (i : ℕ) (s t : Term κ) : Formula ν κ := .atom (.ord (.le i) s t)

/-- `s ≺ᵢ t`, the strict part of `⪯ᵢ`. -/
def lt (i : ℕ) (s t : Term κ) : Formula ν κ := .and (le i s t) (.neg (le i t s))

/-- `Sᵢ(s, t)`. -/
def succ (i : ℕ) (s t : Term κ) : Formula ν κ := .atom (.ord (.succ i) s t)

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

/-- `φ` has a finite ordered model. -/
def FinSat (O : Set OrdSym) (φ : Formula ν κ) : Prop :=
  ∃ (A : Type) (_ : Finite A) (_ : Nonempty A) (𝔄 : Struct ν κ A),
    Ordered O 𝔄 ∧ 𝔄.Models φ

end Lax238815.OrderedStructures
end

-- Lax238815.Invariance
section
namespace Lax238815.Invariance

open Lax238815.Syntax Lax238815.Semantics Lax238815.OrderedStructures

variable {ν κ A : Type}

/-- The expansion `(𝔄, ⪯, S)` of `𝔄` by the linear order `⪯`, as `⪯₁`, and by
its successor relation `S`, as `S₁`. -/
def expand (𝔄 : Struct ν κ A) (le : A → A → Prop) : Struct ν κ A where
  rel := 𝔄.rel
  const := 𝔄.const
  ord
    | .le 1 => le
    | .succ 1 => succOf le
    | o => 𝔄.ord o

/-- `φ` is order-successor-invariant: its truth in `(𝔄, ⪯, S)` does not depend
on the choice of the linear order `⪯`. -/
def Invariant (φ : Formula ν κ) : Prop :=
  ∀ (A : Type) [Finite A] [Nonempty A] (𝔄 : Struct ν κ A) (le le' : A → A → Prop),
    IsLinOrd le → IsLinOrd le' →
      ((expand 𝔄 le).Models φ ↔ (expand 𝔄 le').Models φ)

end Lax238815.Invariance
end

-- Lax238815.SwapFormulas
section
namespace Lax238815.SwapFormulas

open Lax238815.Syntax

variable {ν κ : Type}

/-- `θ_⪯(s, t)`. -/
def thetaLe (c d : κ) (s t : Term κ) : Formula ν κ :=
  .or
    (.and (Formula.le 1 s t)
      (.neg (.and (Formula.eq s (.const c)) (Formula.eq t (.const d)))))
    (.and (Formula.eq s (.const d)) (Formula.eq t (.const c)))

/-- `s, t ∉ {c, d}`: four disequalities. -/
def notIn (c d : κ) (s t : Term κ) : Formula ν κ :=
  .and (.and (.neg (Formula.eq s (.const c))) (.neg (Formula.eq s (.const d))))
    (.and (.neg (Formula.eq t (.const c))) (.neg (Formula.eq t (.const d))))

/-- `θ_S(s, t)`. -/
def thetaS (c d : κ) (s t : Term κ) : Formula ν κ :=
  .or
    (.or
      (.or
        (.and (Formula.succ 1 s t) (notIn c d s t))
        (.and (Formula.succ 1 s (.const c)) (Formula.eq t (.const d))))
      (.and (Formula.eq s (.const d)) (Formula.eq t (.const c))))
    (.and (Formula.eq s (.const c)) (Formula.succ 1 (.const d) t))

/-- `φ[⪯/θ_⪯, S/θ_S]`: every atom `s ⪯ t` is replaced by `θ_⪯(s, t)` and
every atom `S(s, t)` by `θ_S(s, t)`. -/
def replace (c d : κ) : Formula ν κ → Formula ν κ
  | .verum => .verum
  | .atom (.ord (.le 1) s t) => thetaLe c d s t
  | .atom (.ord (.succ 1) s t) => thetaS c d s t
  | .atom a => .atom a
  | .neg φ => .neg (replace c d φ)
  | .and φ ψ => .and (replace c d φ) (replace c d ψ)
  | .or φ ψ => .or (replace c d φ) (replace c d ψ)
  | .ex v φ => .ex v (replace c d φ)
  | .all v φ => .all v (replace c d φ)
  | .exGe n v φ => .exGe n v (replace c d φ)

end Lax238815.SwapFormulas
end

-- Lax238815.OrderNonInvariance
section
namespace Lax238815.OrderNonInvariance

open Lax238815.Syntax Lax238815.OrderedStructures

open Lax238815.Invariance Lax238815.SwapFormulas

/-- `c ≺ d ∧ ¬∃x (c ≺ x ∧ x ≺ d)`: the constant `d` names the successor of the
element named by `c`. -/
def neighbours {ν κ : Type} (c d : κ) : Formula ν κ :=
  .and (Formula.lt 1 (.const c) (.const d))
    (.neg (.ex .x (.and (Formula.lt 1 (.const c) Term.x) (Formula.lt 1 Term.x (.const d)))))

/-- The sentence `ψ_φ` with `S(c, d)` replaced by
`c ≺ d ∧ ¬∃x (c ≺ x ∧ x ≺ d)`. -/
def psiOrder {ν κ : Type} (c d : κ) (φ : Formula ν κ) : Formula ν κ :=
  .and (neighbours c d) (.and φ (.neg (replace c d φ)))

/-- A sentence over `{⪯}` is order-invariant if and only if `ψ_φ`, with
`S(c, d)` replaced, is not finitely satisfiable. -/
axiom order_non_invariance {ν κ : Type} (φ : Formula ν κ)
    (hφ : φ ∈ (C2 {OrdSym.le 1} : Set (Formula ν κ)))
    (c d : κ) (hcd : c ≠ d) (hc : c ∉ φ.consts) (hd : d ∉ φ.consts) :
    Invariant φ ↔ ¬ FinSat {OrdSym.le 1} (psiOrder c d φ)

end Lax238815.OrderNonInvariance
end
