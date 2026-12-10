-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.Card
import Mathlib.Order.Basic

-- Lax977378.Logic
section
namespace Lax977378.Logic.rank
end Lax977378.Logic.rank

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

def conj {c : Nat} (f g : Formula c) : Formula c :=
  .neg (.disj (.neg f) (.neg g))

def root : Var := ([], 0)

def child (w : List Nat) (a : Nat) : Var := (w ++ [a], 0)

def comparable (x y : Var) : Prop :=
  x.1 = y.1 ∨ (∃ a, x = child y.1 a) ∨ (∃ a, y = child x.1 a)

inductive Legal {c : Nat} : List Var → Formula c → Prop
  | pred {S x p} : x ∈ S → Legal S (.pred p x)
  | edge {S x y} : x ∈ S → y ∈ S → x.1 = y.1 → Legal S (.edge x y)
  | eq {S x y} : x ∈ S → y ∈ S → comparable x y → Legal S (.eq x y)
  | lt {S x y} : x ∈ S → y ∈ S → comparable x y → Legal S (.lt x y)
  | neg {S f} : Legal S f → Legal S (.neg f)
  | disj {S f g} : Legal S f → Legal S g → Legal S (.disj f g)
  | rootEx {f} : Legal [root] f → Legal [] (.ex root f)
  | childEx {S w a f} : (w, 0) ∈ S → child w a ∉ S →
      Legal (child w a :: S) f → Legal S (.ex (child w a) f)
  | continuation {S w i j f} : (w, j) ∈ S → j < i → (w, i) ∉ S →
      (∀ l < i, (w, l) ∈ S) → Legal ((w, i) :: S) f →
      Legal S (.ex (w, i) (conj (.edge (w, i) (w, j)) f))

def Plain {c : Nat} (S : List Var) : Formula c → Prop
  | .pred _ x => x ∈ S
  | .edge x y | .eq x y => x ∈ S ∧ y ∈ S
  | .lt _ _ => False
  | .neg f => Plain S f
  | .disj f g => Plain S f ∧ Plain S g
  | .ex x f => Plain (x :: S) f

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
end Lax977378.OuterContexts

namespace Lax977378.OuterContexts.same
end Lax977378.OuterContexts.same

namespace Lax977378.OuterContexts.within
end Lax977378.OuterContexts.within
end

-- Lax266678.Transfer
section
namespace Lax266678
end Lax266678

namespace Lax266678.Transfer
end Lax266678.Transfer
end

-- Lax266678.Definability
section
namespace Lax266678.Definability
end Lax266678.Definability
end

-- Lax266678.Collapse
section
namespace Lax266678.Collapse

open Lax977378.Logic

axiom orderInvariantCFO_in_FO {c d : Nat} (C : Graph c → Prop)
    (bounded : ∀ G, C G → G.Bounded d) (f : Formula c) (legal : Legal [] f)
    (inv : ∀ G : Graph c, ∀ a b, Holds G a f ↔ Holds G b f) :
    ∃ φ : Formula c, Plain [] φ ∧ ∀ G, C G → ∀ a, Holds G a f ↔ Unordered G φ

end Lax266678.Collapse
end
