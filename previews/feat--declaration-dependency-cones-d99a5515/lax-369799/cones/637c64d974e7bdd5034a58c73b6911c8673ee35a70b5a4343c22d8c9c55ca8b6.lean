-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Ring.Parity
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

-- Lax369799.Flattening
section
namespace Lax369799.Flattening
end Lax369799.Flattening

namespace Lax369799.Flattening.SetContext
end Lax369799.Flattening.SetContext

namespace Lax369799.Flattening.substitution
end Lax369799.Flattening.substitution
end

-- Lax369799.Morphisms
section
namespace Lax369799.Morphisms
end Lax369799.Morphisms

namespace Lax369799.Morphisms.Morphism
end Lax369799.Morphisms.Morphism
end

-- Lax369799.Algebras
section
namespace Lax369799.Algebras
end Lax369799.Algebras

namespace Lax369799.Algebras.Algebra
end Lax369799.Algebras.Algebra

namespace Lax369799.Algebras.AlgebraMorphism
end Lax369799.Algebras.AlgebraMorphism
end

-- Lax369799.UnfoldAutomata
section
namespace Lax369799.UnfoldAutomata
end Lax369799.UnfoldAutomata

namespace Lax369799.UnfoldAutomata.FiniteBranch
end Lax369799.UnfoldAutomata.FiniteBranch

namespace Lax369799.UnfoldAutomata.InfiniteBranch
end Lax369799.UnfoldAutomata.InfiniteBranch

namespace Lax369799.UnfoldAutomata.Labelling
end Lax369799.UnfoldAutomata.Labelling

namespace Lax369799.UnfoldAutomata.Run
end Lax369799.UnfoldAutomata.Run

namespace Lax369799.UnfoldAutomata.UnfoldAutomaton
end Lax369799.UnfoldAutomata.UnfoldAutomaton

namespace Lax369799.UnfoldAutomata.WordCondition
end Lax369799.UnfoldAutomata.WordCondition

namespace Lax369799.UnfoldAutomata.WordCondition.run
end Lax369799.UnfoldAutomata.WordCondition.run
end

-- Lax369799.WordParity
section
namespace Lax369799.WordParity

def Recurrent (p : ℕ → ℕ) (c : ℕ) : Prop := ∀ N, ∃ n, N ≤ n ∧ p n = c

def LeastRecurring (p : ℕ → ℕ) (c : ℕ) : Prop :=
  Recurrent p c ∧ ∀ b, b < c → ∃ N, ∀ n, N ≤ n → p n ≠ b

end Lax369799.WordParity
end

-- Lax369799.PeriodicPaths
section
namespace Lax369799.PeriodicPaths

def UltimatelyPeriodic {Q : Type} (r : ℕ → Q) : Prop :=
  ∃ N p, 0 < p ∧ ∀ n, N ≤ n → r (n + p) = r n

axiom periodic_test {Q : Type} [Finite Q] (R : Q → Q → Prop)
    (priority : Q → ℕ) (q : Q) :
    (∀ r : ℕ → Q, r 0 = q → (∀ n, R (r n) (r (n + 1))) → UltimatelyPeriodic r →
      ∃ c, Even c ∧ WordParity.LeastRecurring (fun n => priority (r n)) c) ↔
    (∀ r : ℕ → Q, r 0 = q → (∀ n, R (r n) (r (n + 1))) →
      ∃ c, Even c ∧ WordParity.LeastRecurring (fun n => priority (r n)) c)

end Lax369799.PeriodicPaths
end
