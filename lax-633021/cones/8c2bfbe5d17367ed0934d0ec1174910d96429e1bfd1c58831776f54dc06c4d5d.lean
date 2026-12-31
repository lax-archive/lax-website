-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Connectivity.Connected
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card

-- Lax228581.Treewidth
section
namespace Lax228581.Treewidth
end Lax228581.Treewidth
end

-- Lax633021.GraphClasses
section
namespace Lax633021.GraphClasses
end Lax633021.GraphClasses
end

-- Lax956329.Instances
section
namespace Lax956329
end Lax956329

namespace Lax956329.Instances
end Lax956329.Instances
end

-- Lax633021.PowerClasses
section
namespace Lax633021.PowerClasses
end Lax633021.PowerClasses
end

-- Lax633021.SubpowerClass
section
namespace Lax633021.SubpowerClass

open PowerClasses Lax633021.GraphClasses Lax228581.Treewidth Lax956329 Lax956329.Instances

def Subpolynomial (f : ℕ → ℝ) : Prop :=
  (∀ m, 0 < m → 1 ≤ f m) ∧
  ∀ ε : ℝ, 0 < ε → ∃ M : ℕ, ∀ m ≥ M, f m ≤ (m : ℝ) ^ ε

end Lax633021.SubpowerClass
end
