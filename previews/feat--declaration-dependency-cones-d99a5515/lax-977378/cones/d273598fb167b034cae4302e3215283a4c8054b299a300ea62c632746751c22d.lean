-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.Card
import Mathlib.Data.List.Basic
import Mathlib.Order.Basic
import Mathlib.Order.Monotone.Basic

-- Lax977378.Threshold
section
namespace Lax977378
end Lax977378

namespace Lax977378.Threshold
end Lax977378.Threshold
end

-- Lax977378.Logic
section
namespace Lax977378.Logic.Legal
end Lax977378.Logic.Legal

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
namespace Lax977378.OuterContexts.same
end Lax977378.OuterContexts.same

namespace Lax977378.OuterContexts

open Lax977378.Logic

def within {c : Nat} (G : Graph c) : Nat → Fin G.size → Fin G.size → Prop
  | 0, x, y => x = y
  | i+1, x, y => within G i x y ∨ ∃ z, within G i x z ∧ G.edge z y

end Lax977378.OuterContexts
end

-- Lax977378.RecordTests
section
namespace Lax977378.RecordTests

open Lax977378.Logic Lax977378.OuterContexts

def Diagram {c : Nat} (W G : Graph c) (y : Fin W.size → Fin G.size) : Prop :=
  Function.Injective y ∧ (∀ i j, W.edge i j ↔ G.edge (y i) (y j)) ∧
    ∀ p i, W.pred p i ↔ G.pred p (y i)

def Window {c : Nat} (W G : Graph c) (r : Nat) (marked : Finset (Fin W.size))
    (y : Fin W.size → Fin G.size) : Prop :=
  Diagram W G y ∧ ∀ x, (∃ i, y i = x) ↔ ∃ i ∈ marked, within G r (y i) x

structure Pointed (c : Nat) where
  pattern : Graph c
  center : Fin pattern.size

def Occurs {c : Nat} (t : Pointed c) (r : Nat) (G : Graph c) (x : Fin G.size) : Prop :=
  ∃ y, Window t.pattern G r {t.center} y ∧ y t.center = x

def AtLeast {c : Nat} (t : Pointed c) (r k : Nat) (G : Graph c) : Prop :=
  ∃ xs : Fin k → Fin G.size, Function.Injective xs ∧ ∀ i, Occurs t r G (xs i)

structure TestData (c : Nat) where
  radius : Nat
  windowRadius : Nat
  windowGraph : Graph c
  marked : Finset (Fin windowGraph.size)
  rare : Finset (Fin windowGraph.size)
  cap : Nat
  counts : List (Pointed c × Nat)
  frequent : List (Pointed c)

def Passes {c : Nat} (D : TestData c) (G : Graph c) : Prop :=
  (∀ tv ∈ D.counts, tv.2 ≤ D.cap ∧ AtLeast tv.1 D.radius tv.2 G ∧
    (tv.2 < D.cap → ¬ AtLeast tv.1 D.radius (tv.2+1) G)) ∧
  ∃ y, Window D.windowGraph G D.windowRadius D.marked y ∧
    ∀ x, (∃ i ∈ D.rare, y i = x) ↔ ¬ ∃ t ∈ D.frequent, Occurs t D.radius G x

end Lax977378.RecordTests
end

-- Lax977378.Catalogue
section
namespace Lax977378.Catalogue
end Lax977378.Catalogue
end

-- Lax977378.Types
section
namespace Lax977378.Types
end Lax977378.Types
end

-- Lax977378.CountParameters
section
namespace Lax977378.CountParameters

open Lax977378.Logic Lax977378.RecordTests

noncomputable def locations {c} (t : Pointed c) (r : Nat) (G : Graph c) : Finset (Fin G.size) := by
  classical exact Finset.univ.filter (Occurs t r G)

noncomputable def rareSet {c n} (types : Fin n → Pointed c) (r : Nat) (G : Graph c)
    (v : Fin n → Nat) (t : Nat) : Finset (Fin G.size) := by
  classical exact Finset.univ.filter (fun x => ¬ ∃ j, t ≤ v j ∧ Occurs (types j) r G x)

end Lax977378.CountParameters
end

-- Lax977378.Extraction
section
namespace Lax977378.Extraction

open Lax977378.Logic Lax977378.RecordTests Lax977378.CountParameters

axiom extract {c d n} (G : Graph c) (hd : G.Bounded d) (r R cap t : Nat)
    (types : Fin n → Pointed c) (M : Finset (Fin G.size))
    (v : Fin n → Nat) (counts : ∀ j, v j = min cap (locations (types j) r G).card)
    (contains : rareSet types r G v t ⊆ M) :
    ∃ D : TestData c, D.radius = r ∧ D.windowRadius = R ∧ D.cap = cap ∧
      D.counts = List.ofFn (fun j => (types j,v j)) ∧
      D.frequent = ((List.finRange n).filter (fun j => t ≤ v j)).map types ∧
      D.windowGraph.size ≤ M.card * (d+1)^R ∧
      (∃ y, Window D.windowGraph G R D.marked y ∧ D.marked.image y = M ∧
        D.rare.image y = rareSet types r G v t) ∧ Passes D G ∧
      ∃ f, Plain [] f ∧ Unordered G f ∧ ∀ B, Unordered B f ↔ Passes D B

end Lax977378.Extraction
end
