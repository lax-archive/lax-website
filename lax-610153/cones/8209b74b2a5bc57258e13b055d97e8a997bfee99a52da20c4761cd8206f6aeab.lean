-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Basic
import Mathlib.Data.List.Dedup
import Mathlib.Data.Nat.Basic
import Mathlib.Data.Nat.Log

-- Lax610153.BitTree
section
namespace Lax610153.BitTree

inductive T where
  | z
  | p (a b : T)
  deriving DecidableEq, Repr

def size : T → ℕ
  | .z => 1
  | .p a b => 1 + size a + size b

def flag (b : Bool) : T := if b then .p .z .z else .z

inductive Prog where
  | skip
  | zero
  | fst
  | snd
  | comp (f g : Prog)
  | pair (f g : Prog)
  | test (c y n : Prog)
  | loop (body : Prog)
  deriving Repr

/-- Time is a budget. Only the two projections require a nonleaf.
A conditional is strict in the guard and runs just the selected branch. -/
inductive Eval : Prog → T → T → ℕ → Prop where
  | skip (x) : Eval .skip x x (size x + 1)
  | zero (x) : Eval .zero x .z (size x + 1)
  | fst (a b) : Eval .fst (.p a b) a (size a + size b + 2)
  | snd (a b) : Eval .snd (.p a b) b (size a + size b + 2)
  | comp {f g x y out i j} : Eval f x y i → Eval g y out j → Eval (.comp f g) x out (i+j+1)
  | pair {f g x a b i j} : Eval f x a i → Eval g x b j →
      Eval (.pair f g) x (.p a b) (i+j+size x+size a+size b+1)
  | yes {c y n x a b out i j} : Eval c x (.p a b) i → Eval y x out j →
      Eval (.test c y n) x out (i+j+size x+size (.p a b)+1)
  | no {c y n x out i j} : Eval c x .z i → Eval n x out j →
      Eval (.test c y n) x out (i+j+size x+size .z+1)
  | stop {f x out i} : Eval f x (.p .z out) i → Eval (.loop f) x out (i+1)
  | more {f x y out i j} : Eval f x (.p (.p .z .z) y) i → Eval (.loop f) y out j →
      Eval (.loop f) x out (i+j+1)
  | weaken {f x y i j} : Eval f x y i → i ≤ j → Eval f x y j

end Lax610153.BitTree
end

-- Lax610153.Computing
section
namespace Lax610153.Computing

open Lax610153.BitTree

def Bdd {I : Type} (b m : I → ℕ) : Prop := ∃ k : ℕ, ∀ i, m i ≤ (b i)^k

structure Ctx (I : Type) where
  base : I → ℕ
  tape : I → T
  two : ∀ i, 2 ≤ base i
  fits : Bdd base (fun i => size (tape i))

class Data (A : Type) where
  Rep : A → T → Prop

export Data (Rep)

instance : Data T := ⟨Eq⟩

instance : Data Bool := ⟨fun b t => flag b = t⟩

variable {I J : Type} {A : I → Type} [∀ i, Data (A i)]

def Poly (c : Ctx I) (v : ∀ i, A i) : Prop :=
  ∃ (p : Prog) (k : ℕ), ∀ i, ∃ y, Rep (v i) y ∧ Eval p (c.tape i) y (c.base i ^ k)

structure Ext (c : Ctx I) (d : Ctx J) (r : J → I) : Prop where
  same : ∀ j, d.base j = c.base (r j)
  prev : Poly d (fun j => c.tape (r j))

end Lax610153.Computing

namespace Lax610153.Computing

open Lax610153.BitTree

end Lax610153.Computing

namespace Lax610153.Computing

def TestsEq {I : Type} (c : Ctx I) (A : I → Type)
    [∀ i, Data (A i)] [∀ i, DecidableEq (A i)] : Prop :=
  ∀ {J : Type} {d : Ctx J} {r : J → I} {x y : ∀ j, A (r j)},
    Ext c d r → Poly d x → Poly d y → Poly d (fun j => decide (x j = y j))

end Lax610153.Computing
end
