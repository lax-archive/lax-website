-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Finsupp.Defs
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.List.Basic
import Mathlib.Data.List.Count
import Mathlib.Data.NNRat.Lemmas
import Mathlib.Data.NNReal.Basic
import Mathlib.Data.Nat.Bits
import Mathlib.Tactic.DeriveFintype

-- Lax455465.ProductNetwork
section
namespace Lax455465.ProductNetwork
end Lax455465.ProductNetwork
end

-- Lax455465.ConcurrentFlow
section
namespace Lax455465.ConcurrentFlow
end Lax455465.ConcurrentFlow
end

-- Lax455465.RationalEncoding
section
open scoped NNReal NNRat

namespace Lax455465.RationalEncoding

open Lax455465.ProductNetwork Lax455465.ConcurrentFlow

/-- A finite rational flow certificate, with its claimed concurrent value. -/
structure FlowCertificate (n : ℕ) where
  /-- The common fraction of demand claimed by the certificate. -/
  value : ℚ≥0
  /-- Paths and their flow amounts; duplicate records are added together. -/
  paths : List (List (Fin n) × ℚ≥0)

end Lax455465.RationalEncoding
end
