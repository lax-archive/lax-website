-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds

-- Lax161794.C19IsotropicSymbol
section
namespace Lax161794.C19IsotropicSymbol

noncomputable section

abbrev Site := ℤ × ℤ × ℤ

abbrev WaveVector := ℝ × ℝ × ℝ

structure Bond where
  offset : Site
  weight : ℕ
  deriving DecidableEq

def positiveBonds : List Bond :=
  [⟨(1, 0, 0), 2⟩, ⟨(0, 1, 0), 2⟩, ⟨(0, 0, 1), 2⟩,
   ⟨(1, 1, 0), 1⟩, ⟨(1, -1, 0), 1⟩, ⟨(1, 0, 1), 1⟩,
   ⟨(1, 0, -1), 1⟩, ⟨(0, 1, 1), 1⟩, ⟨(0, 1, -1), 1⟩]

def dotSite (k : WaveVector) (s : Site) : ℝ :=
  k.1 * s.1 + k.2.1 * s.2.1 + k.2.2 * s.2.2

def scaleWave (h : ℝ) (k : WaveVector) : WaveVector :=
  (h * k.1, h * k.2.1, h * k.2.2)

def waveNormSq (k : WaveVector) : ℝ :=
  k.1 ^ 2 + k.2.1 ^ 2 + k.2.2 ^ 2

def speedSq : ℝ :=
  2 * (positiveBonds.map fun b =>
    (b.weight : ℝ) * (b.offset.1 : ℝ) ^ 2).sum

def spaceSymbol (k : WaveVector) : ℝ :=
  4 * (positiveBonds.map fun b =>
    (b.weight : ℝ) * (1 - Real.cos (dotSite k b.offset))).sum

def spatialErrorWeight (k : WaveVector) : ℝ :=
  (positiveBonds.map fun b =>
    (b.weight : ℝ) * (dotSite k b.offset) ^ 4).sum / 6

axiom c19SpatialQuarticError (h : ℝ) (k : WaveVector) :
    |spaceSymbol (scaleWave h k) - h ^ 2 * (speedSq * waveNormSq k)| ≤
      h ^ 4 * spatialErrorWeight k

end

end Lax161794.C19IsotropicSymbol
end
