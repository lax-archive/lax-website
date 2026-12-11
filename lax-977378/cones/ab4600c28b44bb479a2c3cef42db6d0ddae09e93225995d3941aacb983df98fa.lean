-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.Basic

-- Lax977378.Separation
section
namespace Lax977378.Separation

axiom separated {V : Type} [DecidableEq V] (halo : V → Finset V)
    (H : Nat) (bound : ∀ x, (halo x).card ≤ H)
    (requests : List (Finset V)) (excluded : Finset V)
    (enough : ∀ s ∈ requests, excluded.card + requests.length * H < s.card) :
    ∃ centres : List V, List.Forall₂ (fun x s => x ∈ s) centres requests ∧
      (∀ x ∈ centres, x ∉ excluded) ∧ centres.Pairwise (fun x y => y ∉ halo x)

end Lax977378.Separation
end
