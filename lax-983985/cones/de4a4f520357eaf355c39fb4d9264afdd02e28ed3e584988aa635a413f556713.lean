-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.Basic

-- Lax983985.ExitTree
section
open Finset

open scoped Classical

noncomputable section

namespace Lax983985.ExitTree

variable {E K X : Type}

def joined (l r : E → K) (A : Finset E) (u v : K) :=
  ∀ b : K → Bool, (∀ e ∈ A, b (l e) = b (r e)) → b u = b v

def connected (l r : E → K) (A : Finset E) := ∀ u v, joined l r A u v

def tree (l r : E → K) (A : Finset E) :=
  connected l r A ∧ ∀ e ∈ A, ¬ joined l r (A.erase e) (l e) (r e)

end Lax983985.ExitTree

end
end
