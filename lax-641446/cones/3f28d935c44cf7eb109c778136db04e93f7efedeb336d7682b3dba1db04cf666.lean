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

variable [DecidableEq F]

def pivot (B : List (Row F m)) (f : Row F m → F) : Row F m :=
  match B.find? (fun v => decide (f v≠0)) with
  | none => 0
  | some p => (f p)⁻¹ • p

def eliminate (B : List (Row F m)) (f : Row F m → F) :=
  let p := pivot B f
  B.map fun v => tabulate (v - f v • p)

end Lax641446.RowElimination
end

-- Lax641446.RowNormalization
section
namespace Lax641446.RowNormalization

open Lax641446.RowElimination

variable {F : Type} [Field F] [DecidableEq F] {m : ℕ}

def first (B : List (Row F m)) :=
  (List.finRange m).find? fun j => B.any (fun x => decide (x j ≠ 0))

def extend {d : ℕ} (v : Row F m) (j : Fin m)
    (P : (Fin d → Row F m) × (Fin d → Fin m)) :
    (Fin (d+1) → Row F m) × (Fin (d+1) → Fin m) :=
  let u := tabulate (v - ∑ i, v (P.2 i) • P.1 i)
  (Fin.cons u P.1, Fin.cons j P.2)

def select (B : List (Row F m)) : (d : ℕ) → Option ((Fin d → Row F m) × (Fin d → Fin m))
  | 0 => some (Fin.elim0, Fin.elim0)
  | d+1 => (first B).bind fun j =>
      (select (eliminate B (· j)) d).map (extend (pivot B (· j)) j)

axiom systematic (B : List (Row F m)) (d : ℕ) (large : d ≤ Module.finrank F (space B)) :
    ∃ R t, select B d = some (R,t) ∧ (∀ i, R i ∈ space B) ∧
      ∀ i j, R i (t j) = if i=j then 1 else 0

end Lax641446.RowNormalization
end
