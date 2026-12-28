-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.Language
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.List.Forall2

-- Lax503819.Words
section
namespace Lax503819.Words

abbrev Position {A : Type} (w : List A) := Fin w.length

end Lax503819.Words
end

-- Lax503819.PositiveLogic
section
namespace Lax503819.PositiveLogic
end Lax503819.PositiveLogic
end

-- Lax503819.PositiveGames
section
namespace Lax503819.PositiveGames

open Lax503819.Words Lax503819.PositiveLogic

def Valid {A : Type} [LE A] {u v : List A} {k : ℕ}
    (α : Fin k → Position u) (β : Fin k → Position v) : Prop :=
  (∀ i, u.get (α i) ≤ v.get (β i)) ∧
  (∀ i j, α i ≤ α j ↔ β i ≤ β j)

def Survives {A : Type} [LE A] (u v : List A) :
    ℕ → {k : ℕ} → (Fin k → Position u) → (Fin k → Position v) → Prop
  | 0, _, α, β => Valid α β
  | r + 1, _, α, β => Valid α β ∧
      (∀ x : Position u, ∃ y : Position v,
        Survives u v r (Fin.cons x α) (Fin.cons y β)) ∧
      (∀ y : Position v, ∃ x : Position u,
        Survives u v r (Fin.cons x α) (Fin.cons y β))

def DuplicatorWins {A : Type} [LE A] (r : ℕ) (u v : List A) : Prop :=
  Survives u v r (k := 0) Fin.elim0 Fin.elim0

end Lax503819.PositiveGames
end
