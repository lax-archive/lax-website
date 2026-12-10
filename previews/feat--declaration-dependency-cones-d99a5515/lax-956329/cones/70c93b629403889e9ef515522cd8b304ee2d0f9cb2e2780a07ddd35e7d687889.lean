-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.ZMod.Basic
import Mathlib.InformationTheory.Hamming

-- Lax956329.TesterDistance
section
namespace Lax956329
end Lax956329

namespace Lax956329.TesterDistance
end Lax956329.TesterDistance
end

-- Lax956329.UniversalTester
section
namespace Lax956329.UniversalTester

abbrev Bit := ZMod 2

abbrev Rel (a : ℕ) := Fin a → Fin a → Bool

inductive Site (I V : Type)
  | left : I → Site I V
  | right : I → Site I V
  | relation : I → Site I V
  | aux : V → Site I V

def Site.read {I V : Type} (x y r : I → Bit) (p : V → Bit) : Site I V → Bit
  | .left i => x i
  | .right i => y i
  | .relation i => r i
  | .aux v => p v

structure Gadget (a : ℕ) where
  Index : Type
  Private : Type
  Coin : Type
  indices : Fintype Index
  privateIndices : Fintype Private
  coins : Fintype Coin
  positive : Nonempty Coin
  query : Coin → Fin 22 → Site Index Private
  verdict : Coin → (Fin 22 → Bit) → Bool
  code : Fin a → Index → Bit
  decode : (Index → Bit) → Fin a
  relation : Rel a → Index → Bit

attribute [instance] Gadget.indices Gadget.privateIndices Gadget.coins Gadget.positive

def Gadget.check {a : ℕ} (G : Gadget a) (r : Rel a) (x y : G.Index → Bit)
    (p : G.Private → Bit) (z : G.Coin) : Bool :=
  G.verdict z (fun i => (G.query z i).read x y (G.relation r) p)

end Lax956329.UniversalTester
end
