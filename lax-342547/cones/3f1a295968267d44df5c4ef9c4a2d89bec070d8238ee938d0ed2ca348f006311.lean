-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Lean.Elab.Tactic.Omega
import Mathlib.Algebra.Field.ZMod
import Mathlib.Algebra.Module.ZMod
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.ZMod.Basic
import Mathlib.LinearAlgebra.BilinearForm.Basic
import Mathlib.LinearAlgebra.Matrix.BilinearForm
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.LinearAlgebra.Pi
import Mathlib.Probability.Distributions.Uniform
import Mathlib.Tactic.DeriveFintype

-- Lax342547.MomentSpace
section
namespace Lax342547.MomentSpace

abbrev Binary := ZMod 2

variable {Label Coord Base : Type}

end Lax342547.MomentSpace
end

-- Lax342547.TagGeometry
section
namespace Lax342547.TagGeometry

open Lax342547.MomentSpace

abbrev Tag (k : ℕ) := ZMod (2 * k + 1)

end Lax342547.TagGeometry
end

-- Lax342547.ConcreteGeometry
section
namespace Lax342547.ConcreteGeometry
end Lax342547.ConcreteGeometry
end

-- Lax342547.ConcreteCut
section
namespace Lax342547.ConcreteCut
end Lax342547.ConcreteCut
end

-- Lax342547.Atoms
section
namespace Lax342547.Atoms
end Lax342547.Atoms
end

-- Lax342547.WitnessAtoms
section
namespace Lax342547.WitnessAtoms

open Lax342547.MomentSpace Lax342547.TagGeometry Lax342547.ConcreteGeometry

open Lax342547.ConcreteCut Lax342547.Atoms

structure Numerical (k : ℕ) where
  tag : Tag k
  summary : Option (Tag k × Tag k) → Binary

def Numerical.aTag {k : ℕ} (x : Numerical k) (t : Tag k) : Binary :=
  ∑ d, x.summary (some (d, t))

def Numerical.bTag {k : ℕ} (x : Numerical k) (t : Tag k) : Binary :=
  if x.tag = t then 0 else x.summary none

def Numerical.role {k : ℕ} (x : Numerical k) : Binary := ∑ t, x.aTag t

def testerEntry {k : ℕ} (x y : Numerical k) : Binary :=
  x.role * y.role + ∑ t, (x.aTag t * y.bTag t + x.bTag t * y.aTag t)

axiom tester_properties {k : ℕ} :
    (∀ x y : Numerical k, testerEntry x y = testerEntry y x) ∧
      ∀ x : Numerical k, testerEntry x x = x.role

end Lax342547.WitnessAtoms
end
