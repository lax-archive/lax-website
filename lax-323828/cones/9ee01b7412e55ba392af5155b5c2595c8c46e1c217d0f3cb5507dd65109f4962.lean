-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Expect
import Mathlib.Algebra.Ring.Parity
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Fintype.Option
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.PNat.Basic
import Mathlib.Data.Real.Basic

-- Lax323828.TupleFortification
section
namespace Lax323828.TupleFortification
end Lax323828.TupleFortification
end

-- Lax323828.CenteredProjection
section
namespace Lax323828.CenteredProjection
end Lax323828.CenteredProjection
end

-- Lax323828.Amplification
section
namespace Lax323828.Amplification

open CenteredProjection TupleFortification

open scoped BigOperators

inductive Scheme where
  | base
  | step (t : ℕ+) (previous : Scheme)

namespace Scheme

def centers (S : Scheme) (U : Type) : Type := match S with
  | .base => U
  | .step _ S => centers S U × centers S U

instance centersFintype {U : Type} [Fintype U] (S : Scheme) : Fintype (centers S U) :=
  match S with
  | .base => inferInstanceAs (Fintype U)
  | .step _ S =>
    letI : Fintype (centers S U) := centersFintype S
    inferInstanceAs (Fintype (centers S U × centers S U))

def centerPower : Scheme → ℕ
  | .base => 1
  | .step _ S => S.centerPower * 2

axiom card_centers {U : Type} [Fintype U] (S : Scheme) :
    Fintype.card (S.centers U) = Fintype.card U ^ S.centerPower

end Scheme

end Lax323828.Amplification
end
