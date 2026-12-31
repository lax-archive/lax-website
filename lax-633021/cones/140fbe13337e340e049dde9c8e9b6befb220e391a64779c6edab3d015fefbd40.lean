-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card

-- Lax633021.GraphClasses
section
namespace Lax633021.GraphClasses
end Lax633021.GraphClasses
end

-- Lax228581.TwinWidth
section
namespace Lax228581.TwinWidth
end Lax228581.TwinWidth
end

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime
end Lax434930.PolynomialTime
end

-- Lax434930.NondeterministicPolynomialTime
section
namespace Lax434930.NondeterministicPolynomialTime
end Lax434930.NondeterministicPolynomialTime
end

-- Lax956329.Instances
section
namespace Lax956329.Instances

open Lax228581.TwinWidth Lax434930.PolynomialTime Lax434930.NondeterministicPolynomialTime

structure Graph where
  n : ℕ
  graph : SimpleGraph (Fin n)

end Lax956329.Instances
end

-- Lax956329.LexicographicPower
section
namespace Lax956329.LexicographicPower

open Instances Lax434930.PolynomialTime

def product {V W : Type} (G : SimpleGraph V) (H : SimpleGraph W) : SimpleGraph (V × W) where
  Adj x y := G.Adj x.1 y.1 ∨ (x.1 = y.1 ∧ H.Adj x.2 y.2)
  symm := ⟨fun _ _ h => h.elim (fun a => Or.inl a.symm) (fun ⟨a, b⟩ => Or.inr ⟨a.symm, b.symm⟩)⟩
  loopless := ⟨fun x h => h.elim (G.loopless.irrefl x.1) (fun h => H.loopless.irrefl x.2 h.2)⟩

def Vertex (V : Type) : ℕ → Type
  | 0 => Unit
  | p + 1 => V × Vertex V p

def graph {V : Type} (G : SimpleGraph V) : (p : ℕ) → SimpleGraph (Vertex V p)
  | 0 => ⊥
  | p + 1 => product G (graph G p)

end Lax956329.LexicographicPower
end

-- Lax956329.Subdivision
section
namespace Lax956329.Subdivision

open Instances

abbrev Edge (K : Graph) := {p : Fin K.n × Fin K.n // p.1 < p.2 ∧ K.graph.Adj p.1 p.2}

abbrev Vertex (K : Graph) (l : ℕ) := Fin K.n ⊕ (Edge K × Fin (2 * l))

/-- Orient every old edge from its smaller endpoint to its larger one. -/
def forward (K : Graph) (l : ℕ) : Vertex K l → Vertex K l → Prop
  | .inl u, .inl v => l = 0 ∧ K.graph.Adj u v
  | .inl u, .inr (e, i) => u = e.val.1 ∧ i.val = 0
  | .inr (e, i), .inl v => v = e.val.2 ∧ i.val + 1 = 2 * l
  | .inr (e, i), .inr (f, j) => e = f ∧ i.val + 1 = j.val

def graph (K : Graph) (l : ℕ) : SimpleGraph (Vertex K l) := SimpleGraph.fromRel (forward K l)

end Lax956329.Subdivision
end

-- Lax633021.PowerClasses
section
namespace Lax633021.PowerClasses

open Lax956329 Lax956329.Instances Lax633021.GraphClasses

noncomputable def edgeCount (F : Graph) : ℕ := Nat.card (Subdivision.Edge F)

end Lax633021.PowerClasses
end

-- Lax633021.Amplification
section
namespace Lax633021.Amplification

open PowerClasses Lax956329 Lax956329.Instances

def Amplifies (ρ : ℝ) : Prop :=
  ∀ (d : ℕ) (γ : ℝ), 0 < γ → γ < 1 →
    ∃ C : ℕ, 0 < C ∧ ∀ (F : Graph) (q r : ℕ), 0 < q → 0 < r → edgeCount F ≤ d * q →
      let H := Subdivision.graph F r
      let A := (LexicographicPower.graph H (C * r)).indepNum
      let B := r * edgeCount F + q
      (F.graph.indepNum = q → A = B ^ (C * r)) ∧
      ((F.graph.indepNum : ℝ) ≤ (1 - γ) * q → ρ * A < (B : ℝ) ^ (C * r))

axiom amplify (ρ : ℝ) (hρ : 1 ≤ ρ) : Amplifies ρ

end Lax633021.Amplification
end
