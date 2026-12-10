-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation

-- Lax369799.RankedSystems
section
namespace Lax369799
end Lax369799

namespace Lax369799.RankedSystems
end Lax369799.RankedSystems

namespace Lax369799.RankedSystems.Presentation
end Lax369799.RankedSystems.Presentation

namespace Lax369799.RankedSystems.SetSystem
end Lax369799.RankedSystems.SetSystem

namespace Lax369799.RankedSystems.sum
end Lax369799.RankedSystems.sum
end

-- Lax369799.TransitionSystems
section
namespace Lax369799.TransitionSystems
end Lax369799.TransitionSystems

namespace Lax369799.TransitionSystems.TransitionSystem
end Lax369799.TransitionSystems.TransitionSystem
end

-- Lax369799.BisimulationQuotient
section
namespace Lax369799.BisimulationQuotient.SystemMap
end Lax369799.BisimulationQuotient.SystemMap

namespace Lax369799.BisimulationQuotient

structure Graph (P V : Type) where
  edge : V → V → Prop
  valuation : V → Set P

structure BisimulationMap {P V W : Type} (G : Graph P V) (H : Graph P W) where
  toFun : V → W
  valuation : ∀ v, G.valuation v = H.valuation (toFun v)
  forward : ∀ v w, G.edge v w → H.edge (toFun v) (toFun w)
  backward : ∀ v w, H.edge (toFun v) w → ∃ v', G.edge v v' ∧ toFun v' = w

def IsBisimulation {P V W : Type} (G : Graph P V) (H : Graph P W)
    (R : V → W → Prop) : Prop :=
  ∀ v w, R v w → G.valuation v = H.valuation w ∧
    (∀ v', G.edge v v' → ∃ w', H.edge w w' ∧ R v' w') ∧
    (∀ w', H.edge w w' → ∃ v', G.edge v v' ∧ R v' w')

def Related {P V W : Type} (G : Graph P V) (H : Graph P W) (v : V) (w : W) : Prop :=
  ∃ R, IsBisimulation G H R ∧ R v w

abbrev Carrier {P V : Type} (G : Graph P V) := Quot (Related G G)

def quotient {P V : Type} (G : Graph P V) : Graph P (Carrier G) where
  valuation := Quot.lift G.valuation (by
    rintro v w ⟨R, hR, h⟩
    exact (hR v w h).1)
  edge := fun q r => ∃ v w, Quot.mk (Related G G) v = q ∧
    Quot.mk (Related G G) w = r ∧ G.edge v w

axiom quotient_projection {P V : Type} (G : Graph P V) :
    ∃ f : BisimulationMap G (quotient G), f.toFun = Quot.mk (Related G G)

end Lax369799.BisimulationQuotient
end
