-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Tactic

-- Lax552819.ObservationEntropy
section
namespace Lax552819.ObservationEntropy

open scoped Classical

variable {I Ω : Type} [Fintype Ω]

structure Experiment (I Ω : Type) [Fintype Ω] where
  prob : Ω → ℝ
  pos : ∀ x, 0 < prob x
  total : ∑ x, prob x = 1
  read : I → Ω → ℕ

def Agree (E : Experiment I Ω) (A : Finset I) (x y : Ω) : Prop :=
  ∀ i ∈ A, E.read i x = E.read i y

noncomputable def mass (E : Experiment I Ω) (A : Finset I) (x : Ω) : ℝ :=
  ∑ y ∈ Finset.univ.filter (Agree E A x), E.prob y

noncomputable def entropy (E : Experiment I Ω) (A : Finset I) : ℝ :=
  -(∑ x, E.prob x * Real.log (mass E A x))

end Lax552819.ObservationEntropy
end

-- Lax552819.Reweight
section
namespace Lax552819.Reweight

open ObservationEntropy

variable {I Ω : Type} [DecidableEq I] [Fintype Ω]

noncomputable def gain (P : Experiment I Ω) (j : I) (A B : Finset I) : ℝ :=
  (entropy P (insert j A) - entropy P A) - (entropy P (insert j B) - entropy P B)

structure Change (P Q : Experiment I Ω) (B : Finset I) (c : ℝ) : Prop where
  same : P.read = Q.read
  domination : ∀ x, c * P.prob x ≤ Q.prob x
  constant : ∀ x y, Agree P B x y → Q.prob x / P.prob x = Q.prob y / P.prob y

end Lax552819.Reweight
end

-- Lax552819.ColumnInformation
section
namespace Lax552819.ColumnInformation

open ObservationEntropy Reweight

variable {I Ω L : Type} [DecidableEq I] [Fintype Ω] [DecidableEq L]

/-- Adding $i$ supplies the same entropy under both conditionings. -/
def Stable (P : Experiment I Ω) (i : I) (A B : Finset I) : Prop :=
  entropy P (insert i A) - entropy P A = entropy P (insert i B) - entropy P B

/-- $A$ is the background and past columns. The new column consists of
the observations $x(a)$ for the labels $a$ in $S$. The set $R(a)$
contains every other string. The two stable increments express
independence within the comparison column and across original columns. -/
def Column (P : Experiment I Ω) (S : Finset L) (R : L → Finset I) (u : ℝ)
    (A B : Finset I) : Prop :=
  ∃ (x : L → I) (Q : Experiment I Ω) (c e : ℝ),
    B = A ∪ S.image x ∧ 0 ≤ c ∧ 0 ≤ e ∧ c*e = u ∧
    Change P Q B c ∧ Change Q P B e ∧
    ∀ a ∈ S, (S.erase a).image x ⊆ R a ∧
      (∀ U ⊆ S.erase a, Stable Q (x a) (A ∪ U.image x) (A ∪ (S.erase a).image x)) ∧
      Stable P (x a) (A ∪ (S.erase a).image x) (A ∪ R a)

axiom strings {I Ω L : Type} [DecidableEq I] [Fintype Ω] [DecidableEq L]
    (P : Experiment I Ω) (j : I) (S : Finset L) (R : L → Finset I) (u : ℝ)
    (A B : Finset I) (path : Relation.ReflTransGen (Column P S R u) A B) :
    u * gain P j A B ≤ ∑ a ∈ S, gain P j (A ∪ R a) (B ∪ R a)

end Lax552819.ColumnInformation
end
