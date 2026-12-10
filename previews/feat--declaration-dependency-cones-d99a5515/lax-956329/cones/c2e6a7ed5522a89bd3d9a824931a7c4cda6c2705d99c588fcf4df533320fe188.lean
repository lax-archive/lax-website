-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.InformationTheory.Hamming

-- Lax956329.TesterDistance
section
namespace Lax956329.TesterDistance

abbrev Block (l : ℕ) := Fin l → Bool

def Nearest {A : Type} {l : ℕ} (code : A → Block l) (x : Block l) (a : A) : Prop :=
  ∀ b, hammingDist x (code a) ≤ hammingDist x (code b)

end Lax956329.TesterDistance
end
