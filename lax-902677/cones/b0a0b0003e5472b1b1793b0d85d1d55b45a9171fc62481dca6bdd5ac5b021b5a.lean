-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Data.ZMod.Basic

-- Lax902677.Labels
section
namespace Lax902677.Labels

variable {V A : Type*}

def colour [AddCommMagma A] (f : V → A) : Sym2 V → A :=
  Sym2.lift ⟨fun u v => f u + f v, fun u v => add_comm (f u) (f v)⟩

def distinct [AddCommMagma A] (G : SimpleGraph V) (f : V → A) : Prop :=
  Set.InjOn (colour f) G.edgeSet

end Lax902677.Labels
end

-- Lax902677.Modular
section
namespace Lax902677.Modular

open Labels

axiom uniform_modulus :
    ∀ L : ℕ, ∃ B : ℕ, ∀ n ≤ L, ∀ G : SimpleGraph (Fin n), G.IsTree →
      ∀ r m, B ≤ m → ∃ f : Fin n → ZMod m,
        f r = 0 ∧ distinct G f ∧ Set.MapsTo (colour f) G.edgeSet (Set.range f)

end Lax902677.Modular
end
