-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Nat.Log
import Mathlib.Data.Real.Basic

-- Lax490680.Coding
section
namespace Lax490680.Coding

open Finset

open scoped Classical

inductive Circuit : (A : Type) → ((A → Bool) → Bool) → ℕ → Prop where
  | input {A} (i : A) : Circuit A (fun x => x i) 1
  | const {A} (b : Bool) : Circuit A (fun _ => b) 1
  | gate {A f g m n} (op : Bool → Bool → Bool) (left : Circuit A f m)
      (right : Circuit A g n) : Circuit A (fun x => op (f x) (g x)) (m+n+1)
  | rename {A B f n} (e : A → B) (h : Circuit A f n) :
      Circuit B (fun x => f (fun a => x (e a))) n
  | share {A f g m n} (aux : Circuit A f m) (body : Circuit (Option A) g n) :
      Circuit A (fun x => g (fun i => Option.elim i (f x) x)) (m+n)
  | weaken {A f m n} (h : Circuit A f m) (bound : m ≤ n) : Circuit A f n

def Testable (C R : Type) (active : R → C → Prop) (S : ℕ) : Prop :=
  ∃ l : ℕ, 1 ≤ l ∧ l ≤ S ∧ ∃ pred : C → (Fin l → Bool) → Bool,
    (∀ c, Circuit (Fin l) (pred c) S) ∧
    (∀ w : R, ∃ x, ∀ c, ¬active w c → pred c x = true) ∧
    (∀ x, ∃ w : R, ∀ c, active w c → pred c x ≠ true)

end Lax490680.Coding
end
