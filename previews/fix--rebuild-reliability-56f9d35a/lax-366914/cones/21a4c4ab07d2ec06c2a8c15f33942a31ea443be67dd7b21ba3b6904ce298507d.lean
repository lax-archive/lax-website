-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Hasse
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Image
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Finset.Range
import Mathlib.Order.ConditionallyCompleteLattice.Basic
import Mathlib.Order.Lattice.Nat

-- Lax783278.ArcKayles
section
namespace Lax783278.ArcKayles
end Lax783278.ArcKayles
end

-- Lax783278.Grundy
section
namespace Lax783278.Grundy

open ArcKayles

/-- The least natural number not in the finite set `S`. -/
noncomputable def mex (S : Finset ℕ) : ℕ := sInf {n : ℕ | n ∉ S}

end Lax783278.Grundy
end

-- Lax366914.NodeKayles
section
namespace Lax366914.NodeKayles

open scoped Classical

variable {V : Type}

/-- The surviving vertices after choosing a legal vertex v. -/
noncomputable def move (G : SimpleGraph V) (S : Finset V) (v : V) : Finset V :=
  S.filter fun w => w ≠ v ∧ ¬ G.Adj v w

/-- Normal play with at most the indicated number of moves remaining. -/
def WinningAfter (G : SimpleGraph V) : ℕ → Finset V → Prop
  | 0, _ => False
  | rounds + 1, S => ∃ v ∈ S, ¬ WinningAfter G rounds (move G S v)

/-- The value after the specified number of rounds of backward induction. -/
noncomputable def valueAfter (G : SimpleGraph V) : ℕ → Finset V → ℕ
  | 0, _ => 0
  | rounds + 1, S =>
      Lax783278.Grundy.mex (S.image fun v => valueAfter G rounds (move G S v))

/-- The Sprague–Grundy value of the position. -/
noncomputable def value (G : SimpleGraph V) (S : Finset V) : ℕ :=
  valueAfter G S.card S

/-- The set of values attainable in one move. -/
noncomputable def options (G : SimpleGraph V) (S : Finset V) : Finset ℕ :=
  S.image fun v => value G (move G S v)

end Lax366914.NodeKayles
end

-- Lax366914.Paths
section
namespace Lax366914.Paths

/-- The value of the path on all n vertices. -/
noncomputable def p (n : ℕ) : ℕ :=
  NodeKayles.value (SimpleGraph.pathGraph n) Finset.univ

/-- The actual option set computed from the graph's deletion rule. -/
noncomputable def Q (n : ℕ) : Finset ℕ :=
  NodeKayles.options (SimpleGraph.pathGraph n) Finset.univ

/-- Natural-number subtraction truncates at zero, including at either end. -/
axiom recurrence (n : ℕ) :
  (∀ i : Fin n,
    NodeKayles.value (SimpleGraph.pathGraph n)
      (NodeKayles.move (SimpleGraph.pathGraph n) Finset.univ i) =
      p (i.val - 1) ^^^ p (n - i.val - 2)) ∧
  p n = Lax783278.Grundy.mex (Q n)

end Lax366914.Paths
end
