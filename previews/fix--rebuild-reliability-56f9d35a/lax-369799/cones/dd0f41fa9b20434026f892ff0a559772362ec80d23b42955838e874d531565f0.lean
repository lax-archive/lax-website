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

abbrev RankedSet := ℕ → Type

abbrev Symbol (A : RankedSet) := (n : ℕ) × A n

structure Presentation (A : RankedSet) (n : ℕ) (V : Type) where
  label : V → Symbol A
  initial : Set V
  root : Set V
  edge : V → ℕ → V ⊕ Fin n → Prop
  direction_valid : ∀ v d t, edge v d t → d < (label v).1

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

-- Lax369799.DeterministicPieces
section
namespace Lax369799.DeterministicPieces
end Lax369799.DeterministicPieces
end

-- Lax369799.DeterministicNormalForms
section
namespace Lax369799.DeterministicNormalForms

open RankedSystems Flattening Algebras DeterministicPieces

/-- Missing unary pieces are copies of the distinguished vertex. -/
def label {A : RankedSet} {k : ℕ} (a : A k) (P : Fin (k + 1) → Option (A 1)) :
    Fin (k + 2) → Symbol A :=
  Fin.cases ⟨k, a⟩ (fun i => match P i with
    | none => ⟨k, a⟩
    | some b => ⟨1, b⟩)

def holeNext (k d : ℕ) : Fin (k + 2) :=
  if h : d < k then ⟨d + 2, Nat.add_lt_add_right h 2⟩ else 0

def next {A : RankedSet} {k : ℕ} (_a : A k) (P : Fin (k + 1) → Option (A 1))
    (v : Fin (k + 2)) (d : ℕ) : Fin (k + 2) :=
  Fin.cases (holeNext k d) (fun i => (P i).elim (holeNext k d) (fun _ => 0)) v

def graph {A : RankedSet} {k : ℕ} (a : A k) (P : Fin (k + 1) → Option (A 1)) :
    Presentation A 0 (Fin (k + 2)) where
  label := label a P
  initial := {1}
  root := ∅
  edge := fun v d t => ∃ _hd : d < (label a P v).1, t = .inl (next a P v d)
  direction_valid := fun _ _ _ h => h.choose

end Lax369799.DeterministicNormalForms
end
