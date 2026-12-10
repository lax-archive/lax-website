-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finite.Prod
import Mathlib.Data.Finite.Sum
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Image
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card
import Mathlib.Logic.Equiv.Basic
import Mathlib.SetTheory.Cardinal.Finite

-- Lax956329.PermutationCovers
section
namespace Lax956329
end Lax956329

namespace Lax956329.PermutationCovers
end Lax956329.PermutationCovers

namespace Lax956329.PermutationCovers.IsCover
end Lax956329.PermutationCovers.IsCover

namespace Lax956329.PermutationCovers.Matchings
end Lax956329.PermutationCovers.Matchings

namespace Lax956329.PermutationCovers.graph
end Lax956329.PermutationCovers.graph
end

-- Lax956329.SheetPrefixes
section
namespace Lax956329.SheetPrefixes

/-- Part zero is the prefix. Singleton sheet $i$ has positive part label $i+1$. -/
def part (q i : ℕ) : ℕ := if i < q then 0 else i+1

end Lax956329.SheetPrefixes
end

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

-- Lax956329.Subdivision
section
namespace Lax956329.Subdivision
end Lax956329.Subdivision

namespace Lax956329.Subdivision.forward
end Lax956329.Subdivision.forward
end

-- Lax956329.SupportSequence
section
namespace Lax956329.SupportSequence
end Lax956329.SupportSequence
end

-- Lax956329.CoverPass
section
namespace Lax956329.CoverPass.Presentation
end Lax956329.CoverPass.Presentation

namespace Lax956329.CoverPass

open PermutationCovers SheetPrefixes Instances

def label {V : Type} {r : ℕ} (p : V → ℕ) (x : V × Fin r) : V × ℕ := (x.1,part (p x.1) x.2.val)

end Lax956329.CoverPass
end
