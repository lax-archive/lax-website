-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Group.Defs
import Mathlib.Computability.DFA
import Mathlib.Computability.Language
import Mathlib.Data.Finite.Defs

-- Lax696206.Expansions
section
namespace Lax696206.Expansions

/-- The expansions `Exp(u)` of a word `u`: every gap of `u` is filled with a word of `F`. -/
def Exp {Ω : Type} (F : Language Ω) : List Ω → Language Ω
  | [] => F
  | ω :: u => {x | ∃ h ∈ F, ∃ x' ∈ Exp F u, x = h ++ ω :: x'}

end Lax696206.Expansions
end

-- Lax696206.Weights
section
namespace Lax696206.Weights

/-- The weight of a word: the product of the weights of its letters in reading order. -/
def weight {Ω G : Type} [Monoid G] (wt : Ω → G) (u : List Ω) : G :=
  (u.map wt).prod

end Lax696206.Weights
end

-- Lax696206.ForestCompletions
section
namespace Lax696206.ForestCompletions

open Lax696206.Weights Lax696206.Expansions

/-- If a regular language `K` contains all expansions of `u₊` and no expansion of `u₋`, with
gaps filled with words of a language `F` that satisfies (F1)–(F3), then some homomorphism `η`
to a finite group sends every word of `F` to `1` and distinguishes `u₊` from `u₋`. -/
axiom exists_hom {Ω : Type} [Finite Ω] (F : Language Ω)
    (hF1 : [] ∈ F)
    (hF2 : ∀ u₁ u₂ h : List Ω, u₁ ++ u₂ ∈ F → h ∈ F → u₁ ++ h ++ u₂ ∈ F)
    (hF3 : ∀ ω : Ω, ∃ h ∈ F, ω ∈ h)
    (K : Language Ω) (hK : K.IsRegular) (uPlus uMinus : List Ω)
    (hPlus : Exp F uPlus ≤ K) (hMinus : Exp F uMinus ⊓ K = ⊥) :
    ∃ (G : Type) (_ : Group G) (_ : Finite G) (η : Ω → G),
      (∀ h ∈ F, weight η h = 1) ∧ weight η uPlus ≠ weight η uMinus

end Lax696206.ForestCompletions
end
