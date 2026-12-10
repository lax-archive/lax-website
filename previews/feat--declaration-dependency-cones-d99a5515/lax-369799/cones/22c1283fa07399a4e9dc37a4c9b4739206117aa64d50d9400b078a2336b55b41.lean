-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation
import Mathlib.Order.CompleteLattice.Basic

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

-- Lax369799.ModalMuCalculus
section
namespace Lax369799.ModalMuCalculus.Formula.eval
end Lax369799.ModalMuCalculus.Formula.eval

namespace Lax369799.ModalMuCalculus

open TransitionSystems

inductive Formula (P : Type) : ℕ → Type
  | top {n} : Formula P n
  | bot {n} : Formula P n
  | proposition {n} : P → Formula P n
  | negProposition {n} : P → Formula P n
  | variable {n} : Fin n → Formula P n
  | conj {n} : Formula P n → Formula P n → Formula P n
  | disj {n} : Formula P n → Formula P n → Formula P n
  | diamond {n} : Formula P n → Formula P n
  | box {n} : Formula P n → Formula P n
  | mu {n} : Formula P (n + 1) → Formula P n
  | nu {n} : Formula P (n + 1) → Formula P n

end Lax369799.ModalMuCalculus
end

-- Lax369799.MuSubstitution
section
namespace Lax369799.MuSubstitution
end Lax369799.MuSubstitution

namespace Lax369799.MuSubstitution.rename
end Lax369799.MuSubstitution.rename
end

-- Lax369799.FiniteMuEquations
section
namespace Lax369799.FiniteMuEquations.solve
end Lax369799.FiniteMuEquations.solve

namespace Lax369799.FiniteMuEquations.value
end Lax369799.FiniteMuEquations.value

namespace Lax369799.FiniteMuEquations

open ModalMuCalculus TransitionSystems MuSubstitution

inductive Binder where | least | greatest

def bind {P : Type} {m : ℕ} : Binder → Formula P (m + 1) → Formula P m
  | .least, φ => .mu φ
  | .greatest, φ => .nu φ

end Lax369799.FiniteMuEquations
end
