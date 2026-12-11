-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Fintype.Card
import Mathlib.Order.Basic
import Mathlib.Order.Monotone.Basic

-- Lax977378.Representatives
section
namespace Lax977378.Representatives

axiom representatives {A B T I : Type} (X : Set A) (Y : Set B)
    (exceptional : Y ≃ X) (shapeA : A → T) (shapeB : B → T) (block : A → I)
    (onto : Function.Surjective block)
    (availableA : ∀ y, y ∉ Y → ∃ x ∉ X, shapeA x = shapeB y)
    (availableB : ∀ x, x ∉ X → ∃ y ∉ Y, shapeB y = shapeA x)
    (constant : ∀ x ∉ X, ∀ u ∉ X, shapeA x = shapeA u → block x = block u) :
    ∃ rep : B → A, (∀ y : Y, rep y = (exceptional y).val) ∧
      (∀ y ∉ Y, rep y ∉ X ∧ shapeA (rep y) = shapeB y) ∧
      (∀ x : X, ∃! y, rep y = x.val) ∧ Function.Surjective (block ∘ rep)

end Lax977378.Representatives
end
