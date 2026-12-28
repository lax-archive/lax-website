-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Int.Basic
import Mathlib.Data.List.Basic
import Mathlib.Data.List.FinRange
import Mathlib.Data.Nat.Log
import Mathlib.SetTheory.Cardinal.Finite

-- Lax489179.IntegerEncoding
section
namespace Lax489179.IntegerEncoding

def encodeInt : ℤ → ℕ
  | .ofNat n => 2 * n
  | .negSucc n => 2 * n + 1

def encodeOption : Option ℤ → ℕ
  | none => 0
  | some z => encodeInt z + 1

end Lax489179.IntegerEncoding
end

-- Lax489179.WeightedAPSP
section
namespace Lax489179.WeightedAPSP

structure Graph where
  vertices : ℕ
  edge : Fin vertices → Fin vertices → Option ℤ

inductive Walk (G : Graph) : Fin G.vertices → Fin G.vertices → ℤ → Prop
  | nil (v : Fin G.vertices) : Walk G v v 0
  | cons {u v z : Fin G.vertices} {a b : ℤ}
      (edge : G.edge u v = some a) (tail : Walk G v z b) : Walk G u z (a + b)

def Distance (G : Graph) (u v : Fin G.vertices) : Option ℤ → Prop
  | none => ¬ ∃ d, Walk G u v d
  | some d => Walk G u v d ∧ ∀ d', Walk G u v d' → d ≤ d'

def encodeMatrix (n : ℕ) (matrix : Fin n → Fin n → Option ℤ) : List ℕ :=
  (List.finRange n).flatMap fun i =>
    (List.finRange n).map fun j => IntegerEncoding.encodeOption (matrix i j)

def Correct (G : Graph) (output : List ℕ) : Prop :=
  ∃ matrix : Fin G.vertices → Fin G.vertices → Option ℤ,
    output = encodeMatrix G.vertices matrix ∧ ∀ u v, Distance G u v (matrix u v)

end Lax489179.WeightedAPSP
end
