-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas

-- Lax641446.RowElimination
section
namespace Lax641446.RowElimination

abbrev Row (F : Type) (m : ℕ) := Fin m → F

variable {F : Type} [Field F] {m n : ℕ}

noncomputable def space (B : List (Row F m)) :=
  Submodule.span F {v | v ∈ B}

def tabulate (x : Row F m) : Row F m :=
  let v := List.ofFn x
  fun i => v.get (i.cast List.length_ofFn.symm)

def dot (a x : Row F m) := ∑ i, x i * a i

def units (F : Type) [Field F] (m : ℕ) : List (Row F m) :=
  List.ofFn fun i => Pi.single i 1

variable [DecidableEq F]

def pivot (B : List (Row F m)) (f : Row F m → F) : Row F m :=
  match B.find? (fun v => decide (f v≠0)) with
  | none => 0
  | some p => (f p)⁻¹ • p

def eliminate (B : List (Row F m)) (f : Row F m → F) :=
  let p := pivot B f
  B.map fun v => tabulate (v - f v • p)

def solve (A : List (Row F m)) :=
  A.foldl (fun B a => eliminate B (dot a)) (units F m)

axiom kernel (A : List (Row F m)) :
    (solve A).length=m ∧ ∀ x, x ∈ space (solve A) ↔ ∀ a ∈ A, dot a x=0

end Lax641446.RowElimination
end
