-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.ENat.Lattice
import Mathlib.Data.ZMod.Defs

-- Lax119563.ParitySystems
section
namespace Lax119563.ParitySystems.ParitySystem.known
end Lax119563.ParitySystems.ParitySystem.known

namespace Lax119563.ParitySystems

/-- A *parity system* with variables of type `V`: homogeneous equations over `𝔽₂` in two or
three distinct variables, each given by its set of variables, and initial facts. -/
structure ParitySystem (V : Type*) where
  /-- The equations; `h` stands for `∑_{X ∈ h} X = 0`. -/
  equations : Set (Finset V)
  /-- Every equation involves two or three variables. -/
  card_equation : ∀ h ∈ equations, h.card = 2 ∨ h.card = 3
  /-- The initial facts `K₀`. -/
  initial : Set (V × ZMod 2)

namespace ParitySystem

variable {V : Type*} [DecidableEq V]

end ParitySystem

end Lax119563.ParitySystems
end

-- Lax119563.ContradictionTrees
section
namespace Lax119563.ContradictionTrees

open Lax119563.ParitySystems

variable {V : Type*} [DecidableEq V]

/-- The fact `f` has a derivation tree in `P` with at most `s` nodes. Either `f` is an initial
fact, or `f = (X, ∑_{Y ∈ h \ {X}} b_Y)` is inferred from an equation `h ∋ X` and derivation
trees of the facts `(Y, b_Y)` with at most `s_Y` nodes each, where `1 + ∑_Y s_Y ≤ s`. -/
inductive HasDerivationWithin (P : ParitySystem V) : V × ZMod 2 → ℕ → Prop
  | initial {f : V × ZMod 2} {s : ℕ} (hf : f ∈ P.initial) (hs : 1 ≤ s) :
      HasDerivationWithin P f s
  | infer {X : V} {h : Finset V} {s : ℕ} (b : V → ZMod 2) (size : V → ℕ)
      (hh : h ∈ P.equations) (hX : X ∈ h)
      (children : ∀ Y ∈ h.erase X, HasDerivationWithin P (Y, b Y) (size Y))
      (hs : 1 + ∑ Y ∈ h.erase X, size Y ≤ s) :
      HasDerivationWithin P (X, ∑ Y ∈ h.erase X, b Y) s

/-- `P` has a contradiction tree with at most `s` nodes: derivation trees of `(X, 0)` and
`(X, 1)` for some variable `X`, with at most `s - 1` nodes in total. -/
def HasContradictionWithin (P : ParitySystem V) (s : ℕ) : Prop :=
  ∃ X : V, ∃ s₀ s₁ : ℕ, HasDerivationWithin P (X, 0) s₀ ∧ HasDerivationWithin P (X, 1) s₁ ∧
    1 + s₀ + s₁ ≤ s

end Lax119563.ContradictionTrees
end
