-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.Card
import Mathlib.Order.Basic

-- Lax977378.Logic
section
namespace Lax977378.Logic.Legal
end Lax977378.Logic.Legal

namespace Lax977378.Logic

structure Graph (c : Nat) where
  size : Nat
  edge : Fin size → Fin size → Prop
  symm : ∀ x y, edge x y → edge y x
  loopless : ∀ x, ¬ edge x x
  pred : Fin c → Fin size → Prop

def Graph.Bounded {c : Nat} (G : Graph c) (d : Nat) : Prop :=
  ∀ x, ∃ neighbours : List (Fin G.size), neighbours.Nodup ∧
    neighbours.length ≤ d ∧ ∀ y, y ∈ neighbours ↔ G.edge x y

abbrev Var := List Nat × Nat

inductive Formula (c : Nat)
  | pred (p : Fin c) (x : Var)
  | edge (x y : Var)
  | eq (x y : Var)
  | lt (x y : Var)
  | neg (f : Formula c)
  | disj (f g : Formula c)
  | ex (x : Var) (f : Formula c)

def Plain {c : Nat} (S : List Var) : Formula c → Prop
  | .pred _ x => x ∈ S
  | .edge x y | .eq x y => x ∈ S ∧ y ∈ S
  | .lt _ _ => False
  | .neg f => Plain S f
  | .disj f g => Plain S f ∧ Plain S g
  | .ex x f => Plain (x :: S) f

def rank {c : Nat} : Formula c → Nat
  | .neg f => rank f
  | .disj f g => max (rank f) (rank g)
  | .ex _ f => rank f + 1
  | _ => 0

def eval {c : Nat} (G : Graph c) (ord : LinearOrder (Fin G.size))
    (env : Var → Option (Fin G.size)) : Formula c → Prop
  | .pred p x => ∃ u, env x = some u ∧ G.pred p u
  | .edge x y => ∃ u v, env x = some u ∧ env y = some v ∧ G.edge u v
  | .eq x y => ∃ u, env x = some u ∧ env y = some u
  | .lt x y => ∃ u v, env x = some u ∧ env y = some v ∧ ord.lt u v
  | .neg f => ¬ eval G ord env f
  | .disj f g => eval G ord env f ∨ eval G ord env g
  | .ex x f => ∃ u, eval G ord (fun y => if y = x then some u else env y) f

def Holds {c : Nat} (G : Graph c) (ord : LinearOrder (Fin G.size))
    (f : Formula c) : Prop := eval G ord (fun _ => none) f

def Unordered {c : Nat} (G : Graph c) (f : Formula c) : Prop :=
  Holds G inferInstance f

end Lax977378.Logic
end

-- Lax977378.OuterContexts
section
namespace Lax977378.OuterContexts

open Lax977378.Logic

def within {c : Nat} (G : Graph c) : Nat → Fin G.size → Fin G.size → Prop
  | 0, x, y => x = y
  | i+1, x, y => within G i x y ∨ ∃ z, within G i x z ∧ G.edge z y

abbrev Ball {c : Nat} (G : Graph c) (r : Nat) (x : Fin G.size) :=
  {y : Fin G.size // within G r x y}

def same {c : Nat} (A B : Graph c) (a : LinearOrder (Fin A.size))
    (b : LinearOrder (Fin B.size)) : Nat → Fin A.size → Fin B.size → Prop
  | 0, x, y => ∀ p, A.pred p x ↔ B.pred p y
  | i+1, x, y =>
    ∃ h : Ball A (i+1) x ≃ Ball B (i+1) y,
      (∀ u, u.val = x ↔ (h u).val = y) ∧
      (∀ u v, A.edge u.val v.val ↔ B.edge (h u).val (h v).val) ∧
      (∀ u v, a.lt u.val v.val ↔ b.lt (h u).val (h v).val) ∧
      (∀ u, same A B a b i u.val (h u).val) ∧
      let matched := fun (z : Fin A.size) (w : Fin B.size) =>
        same A B a b i z w ∧ ∀ u,
          (a.lt z u.val ↔ b.lt w (h u).val) ∧ (a.lt u.val z ↔ b.lt (h u).val w)
      (∀ z, ∃ w, matched z w) ∧ (∀ w, ∃ z, matched z w)

def spectrumAgrees {c : Nat} (A B : Graph c) (a : LinearOrder (Fin A.size))
    (b : LinearOrder (Fin B.size)) (i : Nat) : Prop :=
  (∀ x, ∃ y, same A B a b i x y) ∧ (∀ y, ∃ x, same A B a b i x y)

end Lax977378.OuterContexts
end

-- Lax266678.Transfer
section
namespace Lax266678.Transfer

open Lax977378.Logic Lax977378.OuterContexts

def equivalentAt {c : Nat} (q : Nat) (A B : Graph c) : Prop :=
  ∀ f : Formula c, Plain [] f → rank f ≤ q → (Unordered A f ↔ Unordered B f)

axiom transferOrder (c d k : Nat) : ∃ q : Nat, ∀ A : Graph c, A.Bounded d →
  ∃ a : LinearOrder (Fin A.size), ∀ B : Graph c, B.Bounded d → equivalentAt q A B →
    ∃ b : LinearOrder (Fin B.size), spectrumAgrees A B a b k

end Lax266678.Transfer
end
