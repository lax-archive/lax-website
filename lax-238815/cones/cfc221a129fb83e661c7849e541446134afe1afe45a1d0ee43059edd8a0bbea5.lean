-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Nat.Bits
import Mathlib.Data.Set.Card
import Mathlib.Data.Set.Lattice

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

end Formula

end Lax238815.Syntax
end

-- Lax238815.UniversalSentences
section
namespace Lax238815.UniversalSentences

open Lax238815.Syntax

variable {ν κ : Type}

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

end Lax238815.UniversalSentences
end
