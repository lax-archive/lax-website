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

/-- `s = t`. -/
def eq (s t : Term κ) : Formula ν κ := .atom (.eq s t)

/-- `s ⪯ᵢ t`. -/
def le (i : ℕ) (s t : Term κ) : Formula ν κ := .atom (.ord (.le i) s t)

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

end Formula

end Lax238815.Syntax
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

/-- The formulas `θ_⪯` and `θ_S` are quantifier-free. -/
axiom theta_quantifier_free (c d : κ) (s t : Term κ) :
    (thetaLe (ν := ν) c d s t).QuantifierFree ∧ (thetaS (ν := ν) c d s t).QuantifierFree

end Lax238815.SwapFormulas
end
