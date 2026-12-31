-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.List.Basic
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Size
import Mathlib.Data.Nat.Sqrt
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Basic
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
import Mathlib.LinearAlgebra.Matrix.PosDef
import Mathlib.Tactic.DeriveFintype

-- Lax633021.BufferedEllipsoid
section
namespace Lax633021.BufferedEllipsoid

open Matrix

def scale {K : Type} [Field K] {n : ℕ} (z : Fin n → K) : Fin n → K := fun i => z i / (4 * (n : K))

end Lax633021.BufferedEllipsoid
end

-- Lax633021.RationalCutBuffer
section
namespace Lax633021.RationalCutBuffer

open BufferedEllipsoid (scale)

open Matrix

def denominator {n : ℕ} (a : Fin n → ℚ) : ℕ := ∏ i, (a i).den

def integerNormal {n : ℕ} (a : Fin n → ℚ) (i : Fin n) : ℤ :=
  (a i).num * (denominator a / (a i).den : ℕ)

end Lax633021.RationalCutBuffer
end

-- Lax109476.LinearProgram
section
namespace Lax109476.LinearProgram
end Lax109476.LinearProgram
end

-- Lax109476.RationalCertificates
section
namespace Lax109476.RationalCertificates
end Lax109476.RationalCertificates
end

-- Lax759944.BinaryWordEncoding
section
set_option backward.isDefEq.respectTransparency false

namespace Lax759944.BinaryWordEncoding

/-- The finite alphabet used to encode lists of natural numbers. -/
inductive Symbol
  | separator
  | zero
  | one
  deriving DecidableEq, Fintype, Inhabited

/-- Encode one natural number, including the separator which begins it. -/
def encodeNat (n : ℕ) : List Symbol :=
  .separator :: n.bits.map (fun b => if b then .one else .zero)

/-- The canonical binary encoding of a finite list of natural numbers. -/
def encode (x : List ℕ) : List Symbol :=
  x.flatMap encodeNat

/-- The bit-size of a finite list of natural numbers. -/
def bitSize (x : List ℕ) : ℕ :=
  (encode x).length

end Lax759944.BinaryWordEncoding
end

-- Lax109476.RationalEncoding
section
namespace Lax109476.RationalEncoding

open Lax109476.LinearProgram Lax109476.RationalCertificates

/-- Encode a reduced rational by sign, magnitude, and denominator. -/
def encodeRational (q : ℚ) : List ℕ :=
  [if q.num < 0 then 1 else 0, q.num.natAbs, q.den]

end Lax109476.RationalEncoding
end

-- Lax633021.RoundedOracleSearch
section
namespace Lax633021.RoundedOracleSearch

open BufferedEllipsoid (scale)

open Lax109476.RationalEncoding (encodeRational)

open Lax759944.BinaryWordEncoding (bitSize)

open Matrix

abbrev State (n : ℕ) := Matrix (Fin n) (Fin n) ℚ × (Fin n → ℚ)

inductive Reply (n : ℕ) (Result : Type)
  | found (answer : Result)
  | reject
  | cut (normal : Fin n → ℤ)

def rationalNormal {n : ℕ} (a : Fin n → ℤ) : Fin n → ℚ := fun i => a i

def roundDown (q : ℚ) (D : ℕ) : ℚ := (Int.floor (q * D) : ℚ) / D

def sqrtUpper (q : ℚ) (D : ℕ) : ℚ :=
  ((Nat.sqrt (Nat.ceil (q * (D : ℚ) ^ 2)) + 1 : ℕ) : ℚ) / D

def cutShape {n : ℕ} (A : Matrix (Fin n) (Fin n) ℚ) (a : Fin n → ℚ) :
    Matrix (Fin n) (Fin n) ℚ :=
  ((n : ℚ) ^ 2 / ((n : ℚ) ^ 2 - 1)) •
    (A - (2 / (((n : ℚ) + 1) * (a ⬝ᵥ (A *ᵥ a)))) •
      Matrix.vecMulVec (A *ᵥ a) (A *ᵥ a))

def grid (n k : ℕ) : ℕ := 2 ^ ((2 * k + 2) + (2 * n + 4) + n + 3)

def cached {n : ℕ} (state : State n) : State n :=
  let rows : Vector (Vector ℚ n) n := Vector.ofFn (fun i => Vector.ofFn (state.1 i))
  let center : Vector ℚ n := Vector.ofFn state.2
  ((fun i j => (rows.get i).get j), fun i => center.get i)

def update {n : ℕ} (k : ℕ) (state : State n) (a : Fin n → ℤ) : State n :=
  let a := rationalNormal a
  let D := grid n k
  let η : ℚ := 1 / (2 : ℚ) ^ (2 * n + 4)
  let shape := ((1 + η) ^ 2) •
    ((Matrix.of fun i j => roundDown (cutShape state.1 a i j) D) + ((n : ℚ) / D) • 1)
  let center := fun i => roundDown
    (state.2 i - (1 / (((n : ℚ) + 1) * sqrtUpper (a ⬝ᵥ (state.1 *ᵥ a)) D)) *
      (state.1 *ᵥ a) i) D
  cached (shape, center)

def scan {n : ℕ} {Result : Type} (oracle : ℕ → (Fin n → ℚ) → Reply n Result) :
    ℕ → ℕ → State n → Option Result
  | _, 0, _ => none
  | k, count + 1, state =>
    match oracle k state.2 with
    | .found answer => some answer
    | .reject => none
    | .cut a => scan oracle (k + 1) count (update k state a)

def steps (n B : ℕ) : ℕ := 4 * (n + 1) * (B * n + 1)

def search {n : ℕ} {Result : Type} (oracle : ℕ → (Fin n → ℚ) → Reply n Result)
    (B : ℕ) : Option Result := scan oracle 0 (steps n B) (1, 0)

end Lax633021.RoundedOracleSearch
end

-- Lax633021.ExactSearch
section
namespace Lax633021.ExactSearch

open Matrix Lax633021.RoundedOracleSearch Lax633021.RationalCutBuffer

variable {n d m : ℕ} {R : Type}

abbrev Row (n : ℕ) := Fin (n+1) → ℤ

abbrev Oracle (n : ℕ) (R : Type) := (Fin n → ℚ) → R ⊕ Row n

def lift (x : Fin n → ℚ) : Fin (n+1) → ℚ := Fin.cons 1 x

def eval (a : Row n) (x : Fin n → ℚ) : ℚ := rationalNormal a ⬝ᵥ lift x

def Spec (H : ℕ) (target : (Fin n → ℚ) → Prop) (good : R → Prop)
    (oracle : Oracle n R) :=
  ∀ x, match oracle x with
    | .inl r => good r
    | .inr a => (∀ i, (a i).natAbs ≤ H) ∧ 0 < eval a x ∧
        ∀ z, target z → eval a z ≤ 0

def bound (d H : ℕ) := d.factorial * (d*H^2+1)^d

def factor (d H : ℕ) := d*H*(d*bound d H)+1

def growth (d H : ℕ) := (d*H+1)*factor d H+1

def denom (d H : ℕ) := 2 * growth d H ^ (d+1)

def margin (d H : ℕ) : ℚ := 1 / (denom d H : ℚ)

def bits (n H : ℕ) := Nat.size (8*n*(n*H)*denom (n+1) H) + 2

abbrev Rows (d m : ℕ) := Fin m → Fin d → ℤ

def columns (C : Rows d m) : Matrix (Fin d) (Fin m) ℚ :=
  Matrix.of fun i j => C j i

noncomputable def project (C : Rows d m) (x : Fin d → ℚ) :=
  let A := columns C
  x - A *ᵥ ((Aᵀ * A)⁻¹ *ᵥ (Aᵀ *ᵥ x))

def unscale (y : Fin (n+1) → ℚ) (i : Fin n) := y i.succ / y 0

def separate (a : Row n) : Reply n R :=
  let v : Fin n → ℚ := fun i => a i.succ
  if ∃ i, integerNormal v i ≠ 0 then .cut (integerNormal v) else .reject

noncomputable def refineQuery (H : ℕ) (oracle : Oracle n R) (x : Fin n → ℚ) :
    ℕ → {m : ℕ} → Rows (n+1) m → Reply n R
  | 0, _, _ => .reject
  | fuel+1, _, C =>
    match oracle (unscale (project C (lift x))) with
    | .inl r => .found r
    | .inr a =>
      if margin (n+1) H ≤ eval a x then separate a
      else refineQuery H oracle x fuel (Fin.cons a C)

noncomputable def buffered (H : ℕ) (oracle : Oracle n R) (_ : ℕ) (x : Fin n → ℚ) :=
  refineQuery H oracle (fun i => 4*n*x i) (n+2) (m := 0) Fin.elim0

noncomputable def solve (H : ℕ) (oracle : Oracle n R) :=
  search (buffered H oracle) (bits n H)

axiom correct (dim : 2 ≤ n) (H : ℕ) (target : (Fin n → ℚ) → Prop)
    (cube : ∀ z, target z → ∀ i, 0 ≤ z i ∧ z i ≤ 1) (good : R → Prop)
    (oracle : Oracle n R) (spec : Spec H target good oracle) :
    match solve H oracle with
    | some r => good r
    | none => ∀ z, ¬ target z

end Lax633021.ExactSearch
end
