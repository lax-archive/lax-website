-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.List.Nodup

-- Lax983985.Positions
section
open Finset

open scoped Classical

noncomputable section

namespace Lax983985.Positions

structure System (X C : Type) where
  label : X → C
  link : X → X
  back : Function.Involutive link
  turn : Bool → X → X
  undo : ∀ b, Function.Involutive (turn b)
  stay : ∀ b x, label (turn b x) = label x
  mark : X → Prop
  same : ∀ x, mark (link x) ↔ mark x

namespace System

variable {X C : Type} (S : System X C)

end System

end Lax983985.Positions

end
end

-- Lax983985.ReturnTree
section
open Finset

open scoped Classical

noncomputable section

namespace Lax983985.ReturnTree

open Positions

variable {X C : Type} (S : System X C)

def distinctTurns :=
  (∀ x b, S.turn b x ≠ x) ∧ ∀ x, Function.Injective (fun b => S.turn b x)

end Lax983985.ReturnTree

end
end
