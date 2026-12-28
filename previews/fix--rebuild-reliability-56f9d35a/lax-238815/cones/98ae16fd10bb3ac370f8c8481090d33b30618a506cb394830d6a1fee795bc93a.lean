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

namespace Formula

/-- `φ → ψ`. -/
def imp (φ ψ : Formula ν κ) : Formula ν κ := .or (.neg φ) ψ

/-- `φ ↔ ψ`. -/
def iff (φ ψ : Formula ν κ) : Formula ν κ := .and (imp φ ψ) (imp ψ φ)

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

-- Lax238815.OrderedStructures
section
namespace Lax238815.OrderedStructures
end Lax238815.OrderedStructures
end

-- Lax238815.FaithfulSteps
section
namespace Lax238815.FaithfulSteps
end Lax238815.FaithfulSteps
end

-- Lax238815.QuantifierElimination
section
namespace Lax238815.QuantifierElimination

open Lax238815.Syntax Lax238815.Semantics Lax238815.OrderedStructures

open Lax238815.FaithfulSteps

/-- The names of the predicates of Step 4: the old names, and the name of the
fresh predicate `P_θ` for a formula `θ` over these names. -/
inductive Name (ν κ : Type)
  | old (P : ν)
  | sub (θ : Formula (Name ν κ) κ)

variable {ν κ : Type}

/-- The variable other than `v`. -/
def other : Var → Var
  | .x => .y
  | .y => .x

/-- The atom `P_θ(u)` for `θ = ∃v η`, where `u` is the variable other than
`v`. -/
def fresh (v : Var) (η : Formula (Name ν κ) κ) : Formula (Name ν κ) κ :=
  Formula.rel (Name.sub (.ex v η)) [Term.var (other v)]

/-- The sentence `∀u (P_θ(u) ↔ θ)` for `θ = ∃v η`. -/
def asideIff (p : Var × Formula (Name ν κ) κ) : Formula (Name ν κ) κ :=
  .all (other p.1) (Formula.iff (fresh p.1 p.2) (.ex p.1 p.2))

/-- The sentence set aside for `θ = ∃v η`:
`∀u∀v (η → P_θ(u)) ∧ ∀u∃v (P_θ(u) → η)`. -/
def aside (p : Var × Formula (Name ν κ) κ) : Formula (Name ν κ) κ :=
  .and (.all (other p.1) (.all p.1 (Formula.imp p.2 (fresh p.1 p.2))))
    (.all (other p.1) (.ex p.1 (Formula.imp (fresh p.1 p.2) p.2)))

/-- The sentence `∀u (P_θ(u) ↔ θ)` says the same as the sentence set aside. -/
axiom aside_iff {A : Type} [Finite A] [Nonempty A] (𝔄' : Struct (Name ν κ) κ A)
    (p : Var × Formula (Name ν κ) κ) :
    𝔄'.Models (asideIff p) ↔ 𝔄'.Models (aside p)

end Lax238815.QuantifierElimination
end
