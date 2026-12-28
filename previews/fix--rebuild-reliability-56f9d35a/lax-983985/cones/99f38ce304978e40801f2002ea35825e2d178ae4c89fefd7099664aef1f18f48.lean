-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Hamiltonian

-- Lax983985.Weights
section
open Finset

open scoped Classical

noncomputable section

namespace Lax983985.Weights

structure Kernel (V : Type) [Fintype V] where
  w : V → V → ℝ
  nn : ∀ x y, 0 ≤ w x y
  symm : ∀ x y, w x y = w y x
  total : ∀ x, ∑ y, w x y = 1

variable {V : Type} [Fintype V]

def mean (W : Kernel V) (f : V → ℝ) (x : V) := ∑ y, W.w x y * f y

def energy (W : Kernel V) (f : V → ℝ) :=
  (∑ x, ∑ y, W.w x y * (f x - f y)^2) / 2

def supported (G : SimpleGraph V) (W : Kernel V) :=
  ∀ x y, ¬ G.Adj x y → W.w x y = 0

structure Bounds (G : SimpleGraph V) (d : ℝ) (W : Kernel V) : Prop where
  support : supported G W
  positive : ∀ x y, G.Adj x y → 0 < W.w x y
  invariant : ∀ (a : G ≃g G) x y, W.w (a x) (a y) = W.w x y
  lower : ∀ x y, G.Adj x y → 1/(2*d) ≤ W.w x y
  upper : ∀ x y, W.w x y ≤ 2*d^(-(1:ℝ)/2)
  error : ∀ f, (∑ x, (f x-mean W f x)^2) ≤ 2*energy W f
  smooth : ∀ x y, G.Adj x y → ∀ f,
    (mean W f x - mean W f y)^2 ≤ 4*d^(-(1:ℝ)/2)*energy W f
  raw : ∀ x y, G.Adj x y → ∀ f, (f x-f y)^2 ≤ 40*energy W f

axiom invariant :
    ∀ (V : Type) [Fintype V] (G : SimpleGraph V) (d : ℕ),
      G.Connected → (∀ x y : V, ∃ φ : G ≃g G, φ x = y) →
      (∀ v, (G.neighborSet v).ncard = d) → 4 ≤ d →
      ∃ P W X : Kernel V, supported G P ∧
        (∀ x y, G.Adj x y → P.w x y = 1/(d:ℝ)) ∧ Bounds G d W ∧
        ∀ x y, W.w x y = (1 - (d:ℝ)^(-(1:ℝ)/2)) * P.w x y +
          (d:ℝ)^(-(1:ℝ)/2) * X.w x y

end Lax983985.Weights

end
end
