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

/-- The predicate symbols of a formula: the names that occur in it, each with
the arity it is used with. -/
def preds (φ : Formula ν κ) : Set (ν × ℕ) := {p | ∃ ts, Atom.rel p.1 ts ∈ φ.atoms ∧ ts.length = p.2}

end Formula

end Lax238815.Syntax
end

-- Lax238815.Semantics
section
namespace Lax238815.Semantics
end Lax238815.Semantics
end

-- Lax238815.OrderedStructures
section
namespace Lax238815.OrderedStructures
end Lax238815.OrderedStructures
end

-- Lax238815.ArityReduction
section
namespace Lax238815.ArityReduction

open Lax238815.Syntax Lax238815.Semantics Lax238815.OrderedStructures

variable {ν κ : Type}

/-- A substitution applied to a term: constants are left alone. -/
def substTerm (ρ : Var → Term κ) : Term κ → Term κ
  | .var v => ρ v
  | .const c => .const c

/-- A substitution applied to an atom. -/
def substAtom (ρ : Var → Term κ) : Atom ν κ → Atom ν κ
  | .eq s t => .eq (substTerm ρ s) (substTerm ρ t)
  | .ord o s t => .ord o (substTerm ρ s) (substTerm ρ t)
  | .rel R ts => .rel R (ts.map (substTerm ρ))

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

-- Lax238815.ConstantElimination
section
namespace Lax238815.ConstantElimination

open Lax238815.Syntax Lax238815.Semantics Lax238815.OrderedStructures

open Lax238815.FaithfulSteps Lax238815.EqualConstants

variable {ν κ : Type}

/-- After Step 2, every predicate has arity `1` or `2`: this holds for `φ̂` and
for every sentence `(♥)`. -/
axiom now_arity (φ : Formula ν κ) :
    (∀ p ∈ (ArityReduction.hat φ).preds, p.2 = 1 ∨ p.2 = 2) ∧
      ∀ (γ : Atom ν κ) (ρ : Var → Term κ),
        ∀ p ∈ (ArityReduction.heart γ ρ).preds, p.2 = 1 ∨ p.2 = 2

end Lax238815.ConstantElimination
end
