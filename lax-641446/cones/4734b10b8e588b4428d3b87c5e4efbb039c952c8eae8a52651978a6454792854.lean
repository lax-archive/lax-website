-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.MeasureTheory.Function.Floor
import Mathlib.MeasureTheory.Integral.Bochner.SumMeasure
import Mathlib.Tactic

-- Lax641446.ScoreKeys
section
namespace Lax641446.ScoreKeys

open MeasureTheory

noncomputable section

open scoped Classical

abbrev Cube (b : ℕ) := Fin b → Bool

abbrev Names (b k : ℕ) := Fin k → Option (Fin b)

abbrev Description (b k g : ℕ) := Names b k × (Cube k → Fin g)

def restrictBits {b k : ℕ} (names : Names b k) (x : Cube b) : Cube k :=
  fun i => ((names i).map x).getD false

def evaluate {b k g : ℕ} (d : Description b k g) (x : Cube b) : Fin g :=
  d.2 (restrictBits d.1 x)

abbrev Key (b k g : ℕ) := ↥(Set.range (evaluate (b:=b) (k:=k) (g:=g)))

def normalize {b k g : ℕ} (d : Fin g) (f : Cube b → Fin g) : Key b k g :=
  if h : f ∈ Set.range evaluate then ⟨f,h⟩ else
    ⟨fun _ => d,⟨(fun _ => none,fun _ => d),rfl⟩⟩

def roundKey {b k g : ℕ} (d : Fin g) (grid : ℝ → Fin g) (score : Cube b → ℝ) : Key b k g :=
  normalize d (fun x => grid (score x))

def gridIndex (A m : ℕ) (x : ℝ) : Fin (2*A*m+1) :=
  ⟨min ⌊(x+A)*m + 1/2⌋₊ (2*A*m),(min_le_right _ _).trans_lt (Nat.lt_succ_self _)⟩

/-- Number the semantic keys once for the entire formula. -/
structure Coding (bits keys : ℕ) where
  arity : ℕ
  radius : ℕ
  mesh : ℕ
  positive : 0 < mesh
  number : Key bits arity (2*radius*mesh+1) ≃ Fin keys

namespace Coding

variable {b k : ℕ} (C : Coding b k)

def round (s : Cube b → ℝ) : Fin k := C.number (roundKey 0 (gridIndex C.radius C.mesh) s)

end Coding

end

end Lax641446.ScoreKeys
end

-- Lax641446.KeyEnumeration
section
namespace Lax641446.KeyEnumeration

open Lax641446.ScoreKeys

/-- All fixed-length tuples over a supplied finite list. -/
def vectors {A : Type} (alphabet : List A) : (n : ℕ) → List (Fin n → A)
  | 0 => [Fin.elim0]
  | n+1 => alphabet.flatMap (fun a => (vectors alphabet n).map (Fin.cons a))

def rows (k : ℕ) := vectors [false,true] k

def extend {b n : ℕ} (names : Names b n) (r : Cube n) (i : Fin b) :=
  ((List.finRange n).find? (fun j => names j == some i)).elim false r

def read {b k g : ℕ} (d : Description b k g) (w : Cube b) :=
  d.2 (fun i => (d.1 i).elim false w)

def equal {b k g : ℕ} (a b' : Description b k g) :=
  (rows (k+k)).all fun r =>
    let w := extend (Fin.addCases a.1 b'.1) r
    read a w == read b' w

def sameRow {k : ℕ} (a d : Cube k) := (List.finRange k).all fun i => a i == d i

def tables {k g : ℕ} (base : Fin g) : List (Cube k) → List (Cube k → Fin g)
  | [] => [fun _ => base]
  | a::as => (List.finRange g).flatMap fun v =>
      (tables base as).map fun f x => if sameRow x a then v else f x

def candidates (b k : ℕ) {g : ℕ} (base : Fin g) : List (Description b k g) :=
  (vectors (none :: (List.finRange b).map some) k).flatMap fun names => (tables base (rows k)).map (fun f => (names,f))

def keep {b k g : ℕ} : List (Description b k g) → List (Description b k g)
  | [] => []
  | a::as =>
    let ks := keep as
    if ks.any (equal a) then ks else a::ks

def keys (b k : ℕ) {g : ℕ} (base : Fin g) := keep (candidates b k base)

def rank {b k g : ℕ} (base : Fin g) (a : Description b k g) := (keys b k base).findIdx (equal a)

axiom grid (b k A m : ℕ) (hA : 0 < A) (hm : 0 < m) :
    let base := (0 : Fin (2*A*m+1))
    let n := (keys b k base).length
    2 ≤ n ∧ ∃ C : Coding b n, C.arity = k ∧ C.radius = A ∧ C.mesh = m ∧
      ∀ (names : Names b k) (f : Cube k → ℝ),
        (C.round (fun w => f (restrictBits names w))).val = rank base (names,fun r => gridIndex A m (f r))

end Lax641446.KeyEnumeration
end
