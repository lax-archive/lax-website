-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card

-- Lax228581.TwinWidth
section
namespace Lax228581
end Lax228581

namespace Lax228581.TwinWidth
end Lax228581.TwinWidth

namespace Lax228581.TwinWidth.PartitionSequence
end Lax228581.TwinWidth.PartitionSequence
end

-- Lax434930.PolynomialTime
section
namespace Lax434930
end Lax434930

namespace Lax434930.PolynomialTime
end Lax434930.PolynomialTime
end

-- Lax429075.CNF
section
namespace Lax429075
end Lax429075

namespace Lax429075.CNF
end Lax429075.CNF

namespace Lax429075.CNF.Literal
end Lax429075.CNF.Literal
end

-- Lax429075.Encoding
section
namespace Lax429075.Encoding
end Lax429075.Encoding

namespace Lax429075.Encoding.decodeCNF
end Lax429075.Encoding.decodeCNF

namespace Lax429075.Encoding.encodeList
end Lax429075.Encoding.encodeList

namespace Lax429075.Encoding.parseList
end Lax429075.Encoding.parseList

namespace Lax429075.Encoding.parseLiteral
end Lax429075.Encoding.parseLiteral

namespace Lax429075.Encoding.parseNat
end Lax429075.Encoding.parseNat
end

-- Lax434930.Certificates
section
namespace Lax434930.Certificates
end Lax434930.Certificates

namespace Lax434930.Certificates.pair
end Lax434930.Certificates.pair

namespace Lax434930.Certificates.unpair
end Lax434930.Certificates.unpair
end

-- Lax434930.NondeterministicPolynomialTime
section
namespace Lax434930.NondeterministicPolynomialTime
end Lax434930.NondeterministicPolynomialTime
end

-- Lax956329.Instances
section
namespace Lax956329
end Lax956329

namespace Lax956329.Instances
end Lax956329.Instances

namespace Lax956329.Instances.Graph
end Lax956329.Instances.Graph

namespace Lax956329.Instances.Instance
end Lax956329.Instances.Instance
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
