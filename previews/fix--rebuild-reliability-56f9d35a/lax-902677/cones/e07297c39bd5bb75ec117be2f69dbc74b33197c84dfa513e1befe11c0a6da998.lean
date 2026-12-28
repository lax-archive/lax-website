-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Data.ZMod.Basic
import Mathlib.Topology.Instances.Real.Lemmas

-- Lax902677.Multiplicities
section
namespace Lax902677.Multiplicities

universe u

def edgeSum {V : Type u} {m : ℕ} (label : V → ZMod m) : Sym2 V → ZMod m :=
  Sym2.lift ⟨fun v w => label v + label w, fun v w => add_comm (label v) (label w)⟩

end Lax902677.Multiplicities
end
