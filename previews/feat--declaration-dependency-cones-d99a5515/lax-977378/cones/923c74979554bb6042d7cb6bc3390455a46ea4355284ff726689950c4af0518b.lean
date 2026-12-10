-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Sort
import Mathlib.Order.Monotone.Basic

-- Lax977378.Blocks
section
namespace Lax977378
end Lax977378

namespace Lax977378.Blocks
end Lax977378.Blocks

namespace Lax977378.Blocks.Partition
end Lax977378.Blocks.Partition
end

-- Lax977378.Endpoints
section
namespace Lax977378.Endpoints

open Lax977378.Blocks

axiom twoCentres {V I : Type} [DecidableEq V] (block : V → I) (i : I)
    (Γ S : Finset V) (enough : Γ.card + 2 ≤ S.card)
    (ordinary : ∀ x ∈ S, x ∉ Γ → block x = i) :
    ∃ u ∈ S, ∃ v ∈ S, u ∉ Γ ∧ v ∉ Γ ∧ u ≠ v ∧ block u = i ∧ block v = i

end Lax977378.Endpoints
end
