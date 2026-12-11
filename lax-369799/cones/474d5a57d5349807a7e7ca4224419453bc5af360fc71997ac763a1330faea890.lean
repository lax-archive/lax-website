-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation
import Mathlib.SetTheory.Cardinal.Finite

-- Lax369799.RankedSystems
section
namespace Lax369799.RankedSystems

abbrev RankedSet := ℕ → Type

end Lax369799.RankedSystems
end

-- Lax369799.Flattening
section
namespace Lax369799.Flattening
end Lax369799.Flattening
end

-- Lax369799.Morphisms
section
namespace Lax369799.Morphisms
end Lax369799.Morphisms
end

-- Lax369799.Algebras
section
namespace Lax369799.Algebras
end Lax369799.Algebras
end

-- Lax369799.Resolutions
section
namespace Lax369799.Resolutions

open RankedSystems Morphisms Flattening Algebras

noncomputable def SmallBound (B : RankedSet) : ℕ := Nat.card (B 0) + Nat.card (B 1) + 1

def SmallMap (B : RankedSet) {m n : ℕ} (σ : Fin m → Fin n) : Prop :=
  ∀ j, Nat.card {i // σ i = j} ≤ SmallBound B

end Lax369799.Resolutions
end
