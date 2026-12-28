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

variable {I J : Type} {A : I → Type} [∀ i, Data (A i)]

def Small (c : Ctx I) (v : ∀ i, A i) : Prop :=
  ∃ k : ℕ, ∀ i y, Rep (v i) y → size y ≤ c.base i ^ k

end Lax610153.Computing

namespace Lax610153.Computing

open Lax610153.BitTree

end Lax610153.Computing

namespace Lax610153.Computing

end Lax610153.Computing
end
