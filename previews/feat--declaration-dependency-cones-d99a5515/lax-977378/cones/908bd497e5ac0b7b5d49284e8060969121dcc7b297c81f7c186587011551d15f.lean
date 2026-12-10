-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.Card
import Mathlib.Order.Basic

-- Lax977378.Logic
section
namespace Lax977378.Logic.Graph
end Lax977378.Logic.Graph

namespace Lax977378.Logic.Plain
end Lax977378.Logic.Plain

namespace Lax977378.Logic.rank
end Lax977378.Logic.rank

namespace Lax977378.Logic

abbrev Var := List Nat × Nat

inductive Formula (c : Nat)
  | pred (p : Fin c) (x : Var)
  | edge (x y : Var)
  | eq (x y : Var)
  | lt (x y : Var)
  | neg (f : Formula c)
  | disj (f g : Formula c)
  | ex (x : Var) (f : Formula c)

def conj {c : Nat} (f g : Formula c) : Formula c :=
  .neg (.disj (.neg f) (.neg g))

def root : Var := ([], 0)

def child (w : List Nat) (a : Nat) : Var := (w ++ [a], 0)

def comparable (x y : Var) : Prop :=
  x.1 = y.1 ∨ (∃ a, x = child y.1 a) ∨ (∃ a, y = child x.1 a)

inductive Legal {c : Nat} : List Var → Formula c → Prop
  | pred {S x p} : x ∈ S → Legal S (.pred p x)
  | edge {S x y} : x ∈ S → y ∈ S → x.1 = y.1 → Legal S (.edge x y)
  | eq {S x y} : x ∈ S → y ∈ S → comparable x y → Legal S (.eq x y)
  | lt {S x y} : x ∈ S → y ∈ S → comparable x y → Legal S (.lt x y)
  | neg {S f} : Legal S f → Legal S (.neg f)
  | disj {S f g} : Legal S f → Legal S g → Legal S (.disj f g)
  | rootEx {f} : Legal [root] f → Legal [] (.ex root f)
  | childEx {S w a f} : (w, 0) ∈ S → child w a ∉ S →
      Legal (child w a :: S) f → Legal S (.ex (child w a) f)
  | continuation {S w i j f} : (w, j) ∈ S → j < i → (w, i) ∉ S →
      (∀ l < i, (w, l) ∈ S) → Legal ((w, i) :: S) f →
      Legal S (.ex (w, i) (conj (.edge (w, i) (w, j)) f))

end Lax977378.Logic
end
