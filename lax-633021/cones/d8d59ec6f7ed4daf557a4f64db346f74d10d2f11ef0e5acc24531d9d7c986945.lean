-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Group.Defs
import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sum

-- Lax633021.BooleanBlocks
section
namespace Lax633021.BooleanBlocks

variable {U K : Type}

abbrev Block (V : Type) := List (List (V × Bool))

def Valid (B : Block U) := ∀ c ∈ B, 0 < c.length ∧ c.length ≤ 3

def Holds (B : Block U) (x : U → Bool) :=
  ∀ c ∈ B, ∃ l ∈ c, x l.1 = l.2

def Certified (M : ℕ) (P : (U → Bool) → Prop) :=
  ∃ (A : Type) (_ : Fintype A) (B : Block (U ⊕ A)),
    Fintype.card A ≤ M ∧ B.length ≤ M ∧ Valid B ∧
      ∀ x, P x ↔ ∃ y, Holds B (Sum.elim x y)

inductive Expr (U K : Type)
  | literal (k : K)
  | read (u : U) (f : Bool → K)
  | gate (f : K → K → K) (a b : Expr U K)

def eval (x : U → Bool) : Expr U K → K
  | .literal k => k
  | .read u f => f (x u)
  | .gate f a b => f (eval x a) (eval x b)

def nodes : Expr U K → ℕ
  | .literal _ => 1
  | .read _ _ => 1
  | .gate _ a b => nodes a + nodes b + 1

def cost (q : ℕ) := (q+1)^3

axiom compile [Fintype K] [Zero K] (a : Expr U K) :
    Certified (cost (Fintype.card K)*nodes a + 1) (fun x => eval x a = 0)

end Lax633021.BooleanBlocks
end
