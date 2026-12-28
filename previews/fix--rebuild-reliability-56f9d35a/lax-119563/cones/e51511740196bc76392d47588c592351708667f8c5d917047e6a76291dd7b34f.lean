-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.ENat.Lattice
import Mathlib.Data.ZMod.Defs

-- Lax119563.ParitySystems
section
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

/-- The set `K_r` of facts known after round `r` of unit propagation. In round `r + 1`, an
equation `h` and a variable `X ∈ h` infer `X = ∑_{Y ∈ h \ {X}} b_Y` from known facts
`Y = b_Y` for all other variables `Y ∈ h`. -/
def known (P : ParitySystem V) : ℕ → Set (V × ZMod 2)
  | 0 => P.initial
  | r + 1 => P.known r ∪
      {f | ∃ h ∈ P.equations, f.1 ∈ h ∧ ∃ b : V → ZMod 2,
        (∀ Y ∈ h, Y ≠ f.1 → (Y, b Y) ∈ P.known r) ∧ f.2 = ∑ Y ∈ h.erase f.1, b Y}

/-- `K_r` contains a conflict. -/
def HasConflict (P : ParitySystem V) (r : ℕ) : Prop :=
  ∃ X, (X, 0) ∈ P.known r ∧ (X, 1) ∈ P.known r

/-- The conflict round `τ(P)`: the first round with a conflict, or `⊤ = ∞` if none occurs. -/
noncomputable def conflictRound (P : ParitySystem V) : ℕ∞ :=
  ⨅ (r : ℕ) (_ : P.HasConflict r), (r : ℕ∞)

end ParitySystem

end Lax119563.ParitySystems
end
