-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.CharP.Two
import Mathlib.Algebra.Polynomial.Roots
import Mathlib.FieldTheory.Finite.Basic
import Mathlib.GroupTheory.Index

-- Lax641446.TowerPoints
section
namespace Lax641446.TowerPoints

open scoped Classical BigOperators

noncomputable section

variable (K : Type) [Field K] [Fintype K] [CharP K 2]

def trace (s : ℕ) : K →+ K := (iterateFrobenius K 2 s).toAddMonoidHom + AddMonoidHom.id K

def rhs (s : ℕ) (x : K) := x^(2^s+1) / trace K s x

def good (s : ℕ) := Finset.univ.filter (fun x : K => trace K s x ≠ 0)

def successors (s : ℕ) (x : K) := Finset.univ.filter (fun y : K => trace K s y=rhs K s x)

/-- Tuples list the most recent coordinate first. Level zero is the base field coordinate. -/
def tuples (s : ℕ) : ℕ → Finset (List K)
  | 0 => (good K s).image (fun x => [x])
  | n+1 => (tuples s n).biUnion (fun xs => (successors K s (xs.headD 0)).image (fun y => y::xs))

axiom count (s : ℕ) (positive : 0 < s) (size : Fintype.card K = (2^s)^2) (n : ℕ) :
    (tuples K s n).card = (Fintype.card K-2^s)*(2^s)^n

end

end Lax641446.TowerPoints
end
