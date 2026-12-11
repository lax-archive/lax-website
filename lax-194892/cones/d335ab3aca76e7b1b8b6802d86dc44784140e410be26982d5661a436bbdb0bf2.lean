-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finite.Defs
import Mathlib.Data.List.Basic
import Mathlib.Data.Nat.Find

-- Lax194892.PebbleTransducers
section
namespace Lax194892.PebbleTransducers
end Lax194892.PebbleTransducers
end

-- Lax194892.PebbleConfigurationEncoding
section
namespace Lax194892.PebbleConfigurationEncoding

open Lax194892.PebbleTransducers

/-- The pebbles of the stack `st` sitting in the gap `p`. -/
def ann (k : ℕ) (st : List ℕ) (p : ℕ) : Fin k → Bool := fun i => decide (st[(i : ℕ)]? = some p)

end Lax194892.PebbleConfigurationEncoding
end

-- Lax194892.ChildConfigurationGraphs
section
namespace Lax194892.ChildConfigurationGraphs

open Lax194892.PebbleTransducers Lax194892.PebbleConfigurationEncoding

/-- A vertex of a child configuration graph: a state and a gap. -/
abbrev Vtx (Q : Type) := Q × ℕ

/-- The direction of an edge: inside the column, one column right, one column left. -/
abbrev Dir := Option Bool

/-- The direction from the column `a` to the adjacent column `b`. -/
def dirOf (a b : ℕ) : Dir := if b = a then none else if a < b then some true else some false

/-- A letter of the representation of a child configuration graph: one gap of the
input, with the input letter, the fixed pebbles, the index of the moving pebble,
the states that are the first child in this column, and the outgoing and
incoming edges of the vertices of this column. -/
structure CGLetter (A Q : Type) (k : ℕ) where
  /-- The input letter following this gap, absent for the last gap. -/
  lett : Option A
  /-- The fixed pebbles sitting in this gap. -/
  peb : Fin k → Bool
  /-- The index of the moving pebble. -/
  nid : Fin k
  /-- The states `q` for which `(q, this column)` is the first child. -/
  src : Q → Bool
  /-- The outgoing edge of `(q, this column)`. -/
  nxt : Q → Option (Q × Dir)
  /-- The incoming edge of `(q, this column)`. -/
  prv : Q → Option (Q × Dir)

open scoped Classical in
/-- The index at which `v` occurs among the first `m` children, if any. -/
noncomputable def idxAt {Q : Type} (ch : ℕ → Vtx Q) (m : ℕ) (v : Vtx Q) : Option ℕ :=
  if h : ∃ t, t < m ∧ ch t = v then some (Nat.find h) else none

open scoped Classical in
/-- The index `t < m` such that `v` is the child following `ch t`, if any. -/
noncomputable def idxSuccAt {Q : Type} (ch : ℕ → Vtx Q) (m : ℕ) (v : Vtx Q) : Option ℕ :=
  if h : ∃ t, t < m ∧ ch (t + 1) = v then some (Nat.find h) else none

open scoped Classical in
/-- The representation of the child configuration graph whose children are
`ch 0, …, ch m`, over an input with `n + 1` gaps carrying the letters `lett` and
the fixed pebbles `peb`, the moving pebble having the index `nid`. -/
noncomputable def cgOfPath {A Q : Type} {k : ℕ} (lett : ℕ → Option A) (peb : ℕ → Fin k → Bool)
    (nid : Fin k) (n : ℕ) (ch : ℕ → Vtx Q) (m : ℕ) : List (CGLetter A Q k) :=
  (List.range (n + 1)).map fun j =>
    { lett := lett j
      peb := peb j
      nid := nid
      src := fun q' => decide ((q', j) = ch 0)
      nxt := fun q' => (idxAt ch m (q', j)).map fun t => ((ch (t + 1)).1, dirOf j (ch (t + 1)).2)
      prv := fun q' => (idxSuccAt ch m (q', j)).map fun t => ((ch t).1, dirOf (ch t).2 j) }

/-- The representation of the child configuration graph of a configuration of `w`
with stack `st`, moving pebble `nid` and children `ch 0, …, ch m`. -/
noncomputable def cgOfChildren {A Q : Type} {k : ℕ} (w : List A) (st : List ℕ) (nid : Fin k)
    (ch : ℕ → Vtx Q) (m : ℕ) : List (CGLetter A Q k) :=
  cgOfPath (fun j => w[j]?) (fun j => ann k st j) nid w.length ch m

end Lax194892.ChildConfigurationGraphs
end
