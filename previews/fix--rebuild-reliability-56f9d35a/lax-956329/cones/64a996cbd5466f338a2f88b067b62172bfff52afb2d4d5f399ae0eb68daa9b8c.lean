-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.InformationTheory.Hamming

-- Lax956329.TesterDistance
section
namespace Lax956329.TesterDistance

abbrev Block (l : ℕ) := Fin l → Bool

def Separated {A : Type} {l : ℕ} (code : A → Block l) : Prop :=
  ∀ a b, a ≠ b → l ≤ 2 * hammingDist (code a) (code b)

def Nearest {A : Type} {l : ℕ} (code : A → Block l) (x : Block l) (a : A) : Prop :=
  ∀ b, hammingDist x (code a) ≤ hammingDist x (code b)

axiom distance {A R : Type} {l : ℕ} (labels : A → Block l) (relations : R → Block l)
    (accepts : R → A → A → Prop) (hl : Separated labels) (hr : Separated relations)
    (x y : Block l) {a b u v : A} {r s : R} (hx : Nearest labels x a)
    (hy : Nearest labels y b) (reject : ¬ accepts r a b) (pass : accepts s u v) :
    3*l ≤ 12*(hammingDist x (labels u) + hammingDist y (labels v) +
      hammingDist (relations r) (relations s))

end Lax956329.TesterDistance
end
