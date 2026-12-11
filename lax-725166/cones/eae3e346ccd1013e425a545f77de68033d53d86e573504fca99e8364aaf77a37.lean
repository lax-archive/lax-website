-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic

-- Lax725166.C19CoupledPhaseGap
section
namespace Lax725166.C19CoupledPhaseGap

noncomputable section

def structureFactor (k0 k1 k2 : ℝ) : ℝ :=
  8 * ((1 - Real.cos k0) + (1 - Real.cos k1) + (1 - Real.cos k2)) +
    8 * ((1 - Real.cos k0 * Real.cos k1) +
      (1 - Real.cos k0 * Real.cos k2) +
      (1 - Real.cos k1 * Real.cos k2))

def chi0 : ℝ := 19

def substrateInertia : ℝ := 1197

def phaseStiffness
    (psiRadius chiRadius k0 k1 k2 : ℝ) : ℝ :=
  (psiRadius ^ 2 * chiRadius ^ 2 / chi0 ^ 2) *
    structureFactor k0 k1 k2

def phaseOmegaSquared
    (psiRadius chiRadius k0 k1 k2 : ℝ) : ℝ :=
  phaseStiffness psiRadius chiRadius k0 k1 k2 *
    (1 / psiRadius ^ 2 + 1 / (substrateInertia * chiRadius ^ 2))

end

end Lax725166.C19CoupledPhaseGap
end
