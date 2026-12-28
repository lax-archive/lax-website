-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.BinaryEntropy
import Mathlib.Tactic
import Mathlib.Topology.UnitInterval

-- Lax552819.NoiseThresholds
section
namespace Lax552819.NoiseThresholds

structure Tuning (A b p : ℕ) where
  θ : ℕ → ℝ
  β : ℕ → ℝ
  u : ℕ → ℝ
  τ : ℝ
  ρ : ℝ
  initial : β 0 = 1/8
  noise : ∀ j, 0 < θ j ∧ θ j ≤ 1/8
  monotone : Antitone θ
  pattern : ∀ j, u j = θ j ^ p
  positive : ∀ j, 0 < β j
  mass : ∀ j, 0 < u j
  decreasing : ∀ j, β (j+1) ≤ β j
  scale : ∀ j, p * β (j+1) = u j * (β j / 2)
  precision : 0 < τ ∧ τ ≤ 1/128 ∧ ∀ j ≤ 2*b, 4*τ ≤ β j
  bias : 0 < ρ ∧ ρ ≤ 1/2 ∧ ∀ j ≤ 2*b, ρ ≤ u j
  budget : ∀ j ≤ 2*b, τ * Real.log 2 + 2*A*p * Real.binEntropy (2*θ j) ≤ β j / 2 * Real.log 2

end Lax552819.NoiseThresholds
end

-- Lax552819.ColumnMasks
section
namespace Lax552819.ColumnMasks

open scoped Classical

variable {p : ℕ}

abbrev Vector (p : ℕ) := Fin p → Bool

abbrev Index (p : ℕ) := Fin p → Fin p

def zero (p : ℕ) : Vector p := fun _ => false

def toggle (f : Index p) (x y : Vector p) : Vector p := fun i => x (f i) ^^ y i

structure Law (p : ℕ) where
  mass : Vector p → ℝ
  pos : ∀ x, 0 < mass x
  total : ∑ x, mass x = 1

def Full (P : Law p) (u : ℝ) : Prop := ∀ x, u ≤ P.mass x

def Light (P : Law p) (θ : ℝ) : Prop := 1 - θ ≤ P.mass (zero p)

def Sends (f : Index p) (P R Q : Law p) : Prop :=
  ∀ z, Q.mass z = ∑ x, P.mass x * R.mass (toggle f x z)

def Mix (P Q : Law p) (t : unitInterval) (R : Law p) : Prop :=
  ∀ x, R.mass x = (1-(t:ℝ))*P.mass x + (t:ℝ)*Q.mass x

structure Protocol {A b p : ℕ} (tune : NoiseThresholds.Tuning A b p) where
  start : Law p
  flat : ∀ x, start.mass x = 1 / 2^p
  root : Full start tune.ρ
  next : ℕ → Index p → Law p → Law p
  single : ∀ j f P, ∃ R,
    Full R (tune.u j) ∧ Light R (2*tune.θ j) ∧ Sends f P R (next j f P)
  path : ∀ j (f g h i : Index p) (P : Law p), f ∘ g = h ∘ i →
    let X := next (j+1) g (next j f P)
    let Y := next (j+1) i (next j h P)
    ∃ W : unitInterval → Law p, W 0 = X ∧ W 1 = Y ∧ ∀ t, Mix X Y t (W t) ∧
      ∃ R, Full R (tune.u (j+1)) ∧ Light R (2*tune.θ j) ∧ Sends (f ∘ g) P R (W t)

axiom masks {A b p : ℕ} (hp : 2 ≤ p) (tune : NoiseThresholds.Tuning A b p) :
    Nonempty (Protocol tune)

end Lax552819.ColumnMasks
end
