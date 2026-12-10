-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds

-- Lax161794.C19IsotropicSymbol
section
namespace Lax161794.C19IsotropicSymbol.Bond
end Lax161794.C19IsotropicSymbol.Bond

namespace Lax161794.C19IsotropicSymbol

noncomputable section

abbrev WaveVector := ℝ × ℝ × ℝ

def scaleWave (h : ℝ) (k : WaveVector) : WaveVector :=
  (h * k.1, h * k.2.1, h * k.2.2)

end

end Lax161794.C19IsotropicSymbol
end
