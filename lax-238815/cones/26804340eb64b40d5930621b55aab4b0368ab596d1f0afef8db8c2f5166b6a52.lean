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

/-- The predicate symbols of a formula: the names that occur in it, each with
the arity it is used with. -/
def preds (φ : Formula ν κ) : Set (ν × ℕ) := {p | ∃ ts, Atom.rel p.1 ts ∈ φ.atoms ∧ ts.length = p.2}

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

end Struct

end Lax238815.Semantics
end

-- Lax238815.OrderedStructures
section
namespace Lax238815.OrderedStructures
end Lax238815.OrderedStructures
end

-- Lax238815.ScottNormalForm
section
namespace Lax238815.ScottNormalForm
end Lax238815.ScottNormalForm
end

-- Lax238815.Types
section
namespace Lax238815.Types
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

end Line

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

end Lax238815.GluingRules
end
