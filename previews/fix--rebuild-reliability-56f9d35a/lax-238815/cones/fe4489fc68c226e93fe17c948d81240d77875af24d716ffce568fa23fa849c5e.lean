-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.TuringMachine.Computable

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime

/-- A finite binary string. -/
abbrev Word := List Bool

/-- A language of finite binary strings. -/
abbrev Language := Set Word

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

/-- `A` reduces to `B` in polynomial time. -/
def Reduces {Γ Δ : Type} (A : Set (List Γ)) (B : Set (List Δ)) : Prop :=
  ∃ f : List Γ → List Δ, PolyTime f ∧ ∀ w, w ∈ A ↔ f w ∈ B

/-- `B` is hard for the class `C`: every language of `C` reduces to `B`. -/
def Hard (C : Set Language) {Γ : Type} (B : Set (List Γ)) : Prop :=
  ∀ A ∈ C, Reduces A B

/-- `B` is complete for the class `C`: it belongs to `C` and is hard for
it. -/
def Complete (C : Set Language) (B : Language) : Prop :=
  B ∈ C ∧ Hard C B

end Lax238815.PolynomialTime
end
