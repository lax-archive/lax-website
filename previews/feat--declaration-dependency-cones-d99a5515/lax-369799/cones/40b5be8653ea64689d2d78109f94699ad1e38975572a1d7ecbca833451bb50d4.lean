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

structure TransitionSystem (P : Type) where
  size : ℕ
  initial : Fin size
  edge : Fin size → Fin size → Prop
  valuation : Fin size → Set P
  reachable : ∀ v, Relation.ReflTransGen edge initial v

abbrev TransitionSystem.Vertex {P : Type} (S : TransitionSystem P) := Fin S.size

def Bisimulation {P : Type} (S T : TransitionSystem P)
    (R : S.Vertex → T.Vertex → Prop) : Prop :=
  R S.initial T.initial ∧ ∀ v w, R v w →
    S.valuation v = T.valuation w ∧
    (∀ v', S.edge v v' → ∃ w', T.edge w w' ∧ R v' w') ∧
    (∀ w', T.edge w w' → ∃ v', S.edge v v' ∧ R v' w')

def Bisimilar {P : Type} (S T : TransitionSystem P) : Prop :=
  ∃ R, Bisimulation S T R

end Lax369799.TransitionSystems
end

-- Lax369799.BisimulationQuotient
section
namespace Lax369799.BisimulationQuotient

structure Graph (P V : Type) where
  edge : V → V → Prop
  valuation : V → Set P

structure BisimulationMap {P V W : Type} (G : Graph P V) (H : Graph P W) where
  toFun : V → W
  valuation : ∀ v, G.valuation v = H.valuation (toFun v)
  forward : ∀ v w, G.edge v w → H.edge (toFun v) (toFun w)
  backward : ∀ v w, H.edge (toFun v) w → ∃ v', G.edge v v' ∧ toFun v' = w

def ofSystem {P : Type} (S : TransitionSystems.TransitionSystem P) : Graph P S.Vertex :=
  ⟨S.edge, S.valuation⟩

structure SystemMap {P : Type} (S T : TransitionSystems.TransitionSystem P)
    extends BisimulationMap (ofSystem S) (ofSystem T) where
  initial : toFun S.initial = T.initial

axiom common_quotient {P : Type} (S T : TransitionSystems.TransitionSystem P)
    (h : TransitionSystems.Bisimilar S T) :
    ∃ U : TransitionSystems.TransitionSystem P, Nonempty (SystemMap S U) ∧ Nonempty (SystemMap T U)

end Lax369799.BisimulationQuotient
end
