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
namespace Lax977378.RecordTests.Pointed
end Lax977378.RecordTests.Pointed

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
end Lax977378.CountParameters
end

-- Lax977378.Planting
section
namespace Lax977378.Planting.Request
end Lax977378.Planting.Request

namespace Lax977378.Planting

open Lax977378.Logic Lax977378.OuterContexts Lax977378.RecordTests Lax977378.CountParameters

def ProperOn {c q} (G : Graph c) (p : Nat) (P : Finset (Fin G.size))
    (k : Fin G.size → Fin q) : Prop :=
  ∀ u ∈ P, ∀ v ∈ P, u ≠ v → within G p u v → k u ≠ k v

end Lax977378.Planting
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
end Lax977378.TargetWindow
end

-- Lax977378.Window
section
namespace Lax977378.Window
end Lax977378.Window
end

-- Lax977378.WindowColour
section
namespace Lax977378.WindowColour

open Lax977378.Logic Lax977378.OuterContexts Lax977378.RecordTests Lax977378.Planting

axiom precolour {c d q r p} (W A B : Graph c) (hd : B.Bounded d) (mark : Finset (Fin W.size))
    (y : Fin W.size → Fin A.size) (z : Fin W.size → Fin B.size)
    (wy : Window W A (r+p) mark y) (wz : Window W B (r+p) mark z)
    (κ : Fin A.size → Fin q) (proper : ProperOn A p Finset.univ κ) (nonempty : 0 < q) :
    ∃ (P : Finset (Fin B.size)) (paint : Fin B.size → Fin q),
      P.card ≤ mark.card*(d+1)^r ∧ ProperOn B p P paint ∧
      (∀ j, (∃ m ∈ mark, within W r m j) → z j ∈ P ∧ paint (z j) = κ (y j))

end Lax977378.WindowColour
end
