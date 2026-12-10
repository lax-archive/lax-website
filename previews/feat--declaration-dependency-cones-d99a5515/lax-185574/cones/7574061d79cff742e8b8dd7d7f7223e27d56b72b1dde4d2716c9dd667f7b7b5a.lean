-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Walk.Basic
import Mathlib.Data.Set.Card
import Mathlib.Logic.Equiv.Fin.Basic
import Mathlib.ModelTheory.Basic
import Mathlib.ModelTheory.Satisfiability

-- Lax185574.FirstOrderTypes
section
namespace Lax185574
end Lax185574

namespace Lax185574.FirstOrderTypes
end Lax185574.FirstOrderTypes

namespace Lax185574.FirstOrderTypes.quantifierRank
end Lax185574.FirstOrderTypes.quantifierRank
end

-- Lax185574.GaifmanGraph
section
namespace Lax185574
end Lax185574

namespace Lax185574.GaifmanGraph
end Lax185574.GaifmanGraph
end

-- Lax185574.LocalFormulas
section
namespace Lax185574.LocalFormulas
end Lax185574.LocalFormulas

namespace Lax185574.LocalFormulas.IsLocal
end Lax185574.LocalFormulas.IsLocal
end

-- Lax185574.GaifmanLocality
section
namespace Lax185574.GaifmanLocality

open FirstOrder FirstOrder.Language

open Lax185574.FirstOrderTypes Lax185574.LocalFormulas

universe u v w z

variable {L : Language.{u, v}}

/-- `IsBooleanCombination P φ`: the formula `φ` is a Boolean combination
of formulas satisfying `P`, built by falsum and implication. -/
inductive IsBooleanCombination {α : Type w} (P : L.Formula α → Prop) :
    L.Formula α → Prop
  /-- A constituent is a Boolean combination. -/
  | atom {φ : L.Formula α} : P φ → IsBooleanCombination P φ
  /-- Falsum is a Boolean combination. -/
  | falsum : IsBooleanCombination P ⊥
  /-- Implications of Boolean combinations are Boolean combinations. -/
  | imp {φ ψ : L.Formula α} :
      IsBooleanCombination P φ → IsBooleanCombination P ψ →
        IsBooleanCombination P (φ.imp ψ)

end Lax185574.GaifmanLocality
end
