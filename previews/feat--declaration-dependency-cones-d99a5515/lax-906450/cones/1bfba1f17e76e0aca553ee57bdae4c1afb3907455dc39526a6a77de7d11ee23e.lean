-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.VertexCover
import Mathlib.Data.Finset.BooleanAlgebra

-- Lax906450.Partition
section
namespace Lax906450.Partition

variable {V : Type*} [Fintype V] [DecidableEq V]

/-- The vertices left in the induced subproblem. -/
def middle (Z O : Finset V) : Finset V := (Z ∪ O)ᶜ

/-- The edges with both endpoints in the specified set are covered by C. -/
def CoversOn (G : SimpleGraph V) (H C : Finset V) : Prop :=
  ∀ u ∈ H, ∀ v ∈ H, G.Adj u v → u ∈ C ∨ v ∈ C

/-- The three conclusions of the strong Nemhauser–Trotter theorem. -/
structure IsPartition (G : SimpleGraph V) (Z O : Finset V) : Prop where
  disjoint : Disjoint Z O
  neighbors : ∀ u ∈ Z, ∀ v, G.Adj u v → v ∈ O
  half_bound : ∀ C ⊆ middle Z O, CoversOn G (middle Z O) C →
    (middle Z O).card ≤ 2 * C.card
  persistent : ∀ S : Finset V, G.IsVertexCover (S : Set V) →
    (∀ T : Finset V, G.IsVertexCover (T : Set V) → S.card ≤ T.card) →
    O ⊆ S ∧ Disjoint Z S

end Lax906450.Partition
end

-- Lax906450.Deficiency
section
namespace Lax906450.Deficiency

variable {V : Type*} [Fintype V] [DecidableEq V]

def Admissible (G : SimpleGraph V) (A B : Finset V) : Prop :=
  ∀ u ∈ A, ∀ v, G.Adj u v → v ∈ B

def deficiency (A B : Finset V) : ℤ := (A.card : ℤ) - B.card

axiom partition_of_maximum (G : SimpleGraph V) (A B : Finset V)
    (h : Admissible G A B)
    (hmax : ∀ X Y, Admissible G X Y → deficiency X Y ≤ deficiency A B)
    (hmin : ∀ X Y, Admissible G X Y → deficiency X Y = deficiency A B → A.card ≤ X.card) :
    Partition.IsPartition G A B

end Lax906450.Deficiency
end
