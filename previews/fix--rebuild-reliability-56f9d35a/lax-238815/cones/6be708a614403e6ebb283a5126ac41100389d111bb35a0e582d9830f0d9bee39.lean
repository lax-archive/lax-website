-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.TuringMachine.Computable

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime

/-- A finite binary string. -/
abbrev Word := List Bool

end Lax434930.PolynomialTime
end

-- Lax434930.Certificates
section
namespace Lax434930.Certificates

open PolynomialTime

/-- A self-delimiting encoding of the first string, followed by the second. -/
def pair : Word → Word → Word
  | [], y => true :: y
  | b :: x, y => false :: b :: pair x y

end Lax434930.Certificates
end

-- Lax238815.PolynomialTime
section
namespace Lax238815.PolynomialTime

open Lax434930.PolynomialTime Lax434930.Certificates

/-- The function `f` from words to words is computable in polynomial time. -/
def PolyTime {Γ Δ : Type} (f : List Γ → List Δ) : Prop :=
  Nonempty (Turing.TM2ComputableInPolyTime id id f)

/-- A nondeterministic polynomial-time procedure. -/
structure Procedure where
  /-- The function applied to the input paired with the guessed bits. -/
  compute : Word → Word
  /-- The function is computable in polynomial time. -/
  polyTime : PolyTime compute
  /-- The bound on the number of guessed bits. -/
  bound : Polynomial ℕ

/-- The output of the run `y` on the input `x`. -/
def Procedure.output (T : Procedure) (x y : Word) : Word := T.compute (pair x y)

end Lax238815.PolynomialTime
end
