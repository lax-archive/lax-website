-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.Card
import Mathlib.Data.List.Basic
import Mathlib.Order.Basic
import Mathlib.Order.Monotone.Basic

-- Lax977378.Threshold
section
namespace Lax977378.Threshold

def rareTotal (t : Nat) (counts : List Nat) : Nat :=
  ((counts.filter (fun n => decide (n < t))).sum)

end Lax977378.Threshold
end

-- Lax977378.Logic
section
namespace Lax977378.Logic.Formula
end Lax977378.Logic.Formula

namespace Lax977378.Logic.Legal
end Lax977378.Logic.Legal

namespace Lax977378.Logic.Plain
end Lax977378.Logic.Plain

namespace Lax977378.Logic.rank
end Lax977378.Logic.rank

namespace Lax977378.Logic.Formula.disj
end Lax977378.Logic.Formula.disj

namespace Lax977378.Logic.Formula.edge
end Lax977378.Logic.Formula.edge

namespace Lax977378.Logic.Formula.eq
end Lax977378.Logic.Formula.eq

namespace Lax977378.Logic.Formula.ex
end Lax977378.Logic.Formula.ex

namespace Lax977378.Logic.Formula.lt
end Lax977378.Logic.Formula.lt

namespace Lax977378.Logic.Formula.neg
end Lax977378.Logic.Formula.neg

namespace Lax977378.Logic.Formula.pred
end Lax977378.Logic.Formula.pred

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
namespace Lax977378.RecordTests.TestData
end Lax977378.RecordTests.TestData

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

def Eligible {n} (h : Nat → Nat) (v : Fin n → Nat) (cap t : Nat) : Prop :=
  0 < t ∧ t ≤ cap ∧ h (Threshold.rareTotal t (List.ofFn v)) ≤ t

axiom parameters (c d r : Nat) (h : Nat → Nat) (mono : Monotone h) :
    ∃ n : Nat, ∃ types : Fin n → Pointed c, ∃ cap : Nat,
    ∃ threshold : (Fin n → Nat) → Nat,
      (∀ G : Graph c, G.Bounded d → ∀ x, ∃! j, Occurs (types j) r G x) ∧
      ∀ (G : Graph c), G.Bounded d →
        let counts := fun j => (locations (types j) r G).card
        let v := fun j => min cap (counts j)
        let t := threshold v
        Eligible h v cap t ∧ (∀ u, Eligible h v cap u → t ≤ u) ∧
        (∀ j, t ≤ v j ↔ t ≤ counts j) ∧
        (rareSet types r G v t).card = Threshold.rareTotal t (List.ofFn v) ∧
        (rareSet types r G v t).card ≤ n * (cap-1)

end Lax977378.CountParameters
end
