-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime
end Lax434930.PolynomialTime
end

-- Lax956329.Instances
section
namespace Lax956329.Instances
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

axiom independence {V : Type} [Fintype V] (G : SimpleGraph V) (p : ℕ) :
    (graph G p).indepNum = G.indepNum ^ p

end Lax956329.LexicographicPower
end
