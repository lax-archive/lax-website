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

/-- `y` is a run of the procedure on the input `x`: a string of at most
`bound(|x|)` guessed bits. -/
def Procedure.IsRun (T : Procedure) (x y : Word) : Prop :=
  y.length ≤ T.bound.eval x.length

end Lax238815.PolynomialTime
end
