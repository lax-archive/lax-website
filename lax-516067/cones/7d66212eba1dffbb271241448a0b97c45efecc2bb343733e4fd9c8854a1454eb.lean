-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Group.EvenFunction
import Mathlib.NumberTheory.LegendreSymbol.QuadraticChar.Basic

-- Lax516067.OddCharacterSum
section
namespace Lax516067.OddCharacterSum

/-- Over a finite field in which `−1` is a non-square, the quadratic character sum
of any odd function is zero. -/
axiom sum_quadraticChar_comp_eq_zero_of_odd {F : Type*} [Field F] [Fintype F]
    [DecidableEq F] (hF : quadraticChar F (-1) = -1) {f : F → F} (hf : Function.Odd f) :
    ∑ x : F, quadraticChar F (f x) = 0

end Lax516067.OddCharacterSum
end
