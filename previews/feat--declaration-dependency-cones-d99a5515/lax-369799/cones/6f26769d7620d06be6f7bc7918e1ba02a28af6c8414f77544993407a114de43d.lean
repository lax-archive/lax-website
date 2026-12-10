-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Group.Nat.Even
import Mathlib.Data.Fintype.Basic
import Mathlib.Order.FixedPoints

-- Lax369799.FiniteParityGames
section
namespace Lax369799.FiniteParityGames

structure Game (V : Type) where
  eve : V → Prop
  edge : V → V → Prop
  priority : V → ℕ
  total : ∀ v, ∃ w, edge v w

end Lax369799.FiniteParityGames
end

-- Lax369799.ParityWinningRegions
section
namespace Lax369799.ParityWinningRegions
end Lax369799.ParityWinningRegions
end

-- Lax369799.ParityFixedPoints
section
namespace Lax369799.ParityFixedPoints

open FiniteParityGames ParityWinningRegions

attribute [local instance] Classical.propDecidable

def Owned {V : Type} (G : Game V) (player : Bool) (v : V) : Prop :=
  G.eve v ↔ player = true

def pre {V : Type} (G : Game V) (player : Bool) (X : Set V) : Set V :=
  {v | (Owned G player v → ∃ w, G.edge v w ∧ w ∈ X) ∧
    (¬ Owned G player v → ∀ w, G.edge v w → w ∈ X)}

noncomputable def stop {V : Type} (G : Game V) (C W : Set V) : Game V where
  eve := G.eve
  edge := fun v w => if v ∈ C then w = v else G.edge v w
  priority := fun v => if v ∈ C then if v ∈ W then 0 else 1 else G.priority v
  total := by
    classical
    intro v
    by_cases h : v ∈ C
    · exact ⟨v, by simp [h]⟩
    · obtain ⟨w, hw⟩ := G.total v
      exact ⟨w, by simp [h, hw]⟩

end Lax369799.ParityFixedPoints
end

-- Lax369799.ParityGameEquations
section
namespace Lax369799.ParityGameEquations.solve
end Lax369799.ParityGameEquations.solve

namespace Lax369799.ParityGameEquations

open FiniteParityGames ParityWinningRegions ParityFixedPoints

attribute [local instance] Classical.propDecidable

noncomputable def cut {V : Type} (G : Game V) (n : ℕ) (ρ : ℕ → Set V) : Game V :=
  stop G {v | n ≤ G.priority v} {v | v ∈ pre G true (ρ (G.priority v))}

end Lax369799.ParityGameEquations
end
