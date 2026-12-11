-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation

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

end Lax369799.TransitionSystems
end

-- Lax369799.BisimulationQuotient
section
namespace Lax369799.BisimulationQuotient

structure Graph (P V : Type) where
  edge : V → V → Prop
  valuation : V → Set P

def ofSystem {P : Type} (S : TransitionSystems.TransitionSystem P) : Graph P S.Vertex :=
  ⟨S.edge, S.valuation⟩

end Lax369799.BisimulationQuotient
end
