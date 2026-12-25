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

/-- The terms of an atom, in order. -/
def Atom.terms : Atom ν κ → List (Term κ)
  | .eq s t => [s, t]
  | .ord _ s t => [s, t]
  | .rel _ ts => ts

/-- The size of an atom. -/
def Atom.size : Atom ν κ → ℕ
  | .eq _ _ => 3
  | .ord _ _ _ => 3
  | .rel _ ts => 1 + ts.length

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

/-- The size `|φ|` of a formula. -/
def size : Formula ν κ → ℕ
  | .verum => 1
  | .atom a => a.size
  | .neg φ => 1 + φ.size
  | .and φ ψ => 1 + φ.size + ψ.size
  | .or φ ψ => 1 + φ.size + ψ.size
  | .ex _ φ => 2 + φ.size
  | .all _ φ => 2 + φ.size
  | .exGe n _ φ => 2 + (Nat.bits n).length + φ.size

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

/-- The replacement has size `O(|φ|)`. -/
axiom replace_size :
    ∃ c₀ : ℕ, ∀ {ν κ : Type} (c d : κ) (φ : Formula ν κ),
      (replace c d φ).size ≤ c₀ * φ.size

end Lax238815.SwapFormulas
end
