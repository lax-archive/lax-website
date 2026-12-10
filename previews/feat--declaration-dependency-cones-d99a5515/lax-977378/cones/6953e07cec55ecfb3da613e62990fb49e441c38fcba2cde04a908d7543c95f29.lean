-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Sort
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

-- Lax977378.Planting
section
namespace Lax977378.Planting
end Lax977378.Planting

namespace Lax977378.Planting.Request
end Lax977378.Planting.Request
end

-- Lax977378.ContextLabels
section
namespace Lax977378.ContextLabels
end Lax977378.ContextLabels
end

-- Lax977378.Blocks
section
namespace Lax977378
end Lax977378

namespace Lax977378.Blocks
end Lax977378.Blocks

namespace Lax977378.Blocks.Partition
end Lax977378.Blocks.Partition
end

-- Lax977378.Endpoints
section
namespace Lax977378.Endpoints
end Lax977378.Endpoints
end

-- Lax977378.Refinement
section
namespace Lax977378.Refinement
end Lax977378.Refinement
end

-- Lax977378.Stage
section
namespace Lax977378.Stage
end Lax977378.Stage
end

-- Lax977378.TagSafety
section
namespace Lax977378.TagSafety
end Lax977378.TagSafety

namespace Lax977378.TagSafety.radius
end Lax977378.TagSafety.radius
end

-- Lax977378.SourceRun
section
namespace Lax977378.SourceRun
end Lax977378.SourceRun

namespace Lax977378.SourceRun.History
end Lax977378.SourceRun.History

namespace Lax977378.SourceRun.Layer
end Lax977378.SourceRun.Layer

namespace Lax977378.SourceRun.limit
end Lax977378.SourceRun.limit
end

-- Lax977378.ColouredRun
section
namespace Lax977378.ColouredRun
end Lax977378.ColouredRun
end

-- Lax977378.Extraction
section
namespace Lax977378.Extraction
end Lax977378.Extraction
end

-- Lax977378.SourceTables
section
namespace Lax977378.SourceTables
end Lax977378.SourceTables

namespace Lax977378.SourceTables.Table
end Lax977378.SourceTables.Table
end

-- Lax977378.SourceRecord
section
namespace Lax977378.SourceRecord
end Lax977378.SourceRecord
end

-- Lax977378.TargetWindow
section
namespace Lax977378.TargetWindow

open Lax977378.Logic Lax977378.RecordTests Lax977378.CountParameters

axiom targetWindow {c n} (A B : Graph c) (D : TestData c) (types : Fin n → Pointed c)
    (v : Fin n → Nat) (t : Nat) (tcap : t ≤ D.cap)
    (counts : D.counts = List.ofFn (fun j => (types j,v j)))
    (freq : D.frequent = ((List.finRange n).filter (fun j => t ≤ v j)).map types)
    (y : Fin D.windowGraph.size → Fin A.size) (wy : Window D.windowGraph A D.windowRadius D.marked y)
    (pass : Passes D B) :
    (∀ j, v j = min D.cap (locations (types j) D.radius B).card) ∧
    (∀ j, t ≤ v j ↔ t ≤ (locations (types j) D.radius B).card) ∧
    ∃ z, Window D.windowGraph B D.windowRadius D.marked z ∧
      D.rare.image z = rareSet types D.radius B v t ∧
      ∃ e : (D.marked.image z) ≃ (D.marked.image y),
        ∀ j (hj : j ∈ D.marked), (e ⟨z j, Finset.mem_image_of_mem _ hj⟩).val = y j

end Lax977378.TargetWindow
end
