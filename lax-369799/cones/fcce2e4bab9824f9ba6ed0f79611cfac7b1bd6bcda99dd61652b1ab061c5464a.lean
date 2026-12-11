-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Option
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation
import Mathlib.SetTheory.Cardinal.Finite

-- Lax369799.RankedSystems
section
namespace Lax369799.RankedSystems
end Lax369799.RankedSystems
end

-- Lax369799.Flattening
section
namespace Lax369799.Flattening
end Lax369799.Flattening
end

-- Lax369799.Algebras
section
namespace Lax369799.Algebras
end Lax369799.Algebras
end

-- Lax369799.Resolutions
section
namespace Lax369799.Resolutions
end Lax369799.Resolutions
end

-- Lax369799.OptimalResolutions
section
namespace Lax369799.OptimalResolutions

open RankedSystems Flattening Resolutions Algebras

def BoundedMap {m n : ℕ} (bound : ℕ) (σ : Fin m → Fin n) : Prop :=
  ∀ j, Nat.card {i // σ i = j} ≤ bound

end Lax369799.OptimalResolutions
end
