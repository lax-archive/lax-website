-- Lax dependency cone
-- Lean: v4.30.0
-- Mathlib: c5ea00351c28e24afc9f0f84379aa41082b1188f

import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.List.FinRange

-- Lax678846.FiniteStructures
section
namespace Lax678846.FiniteStructures
end Lax678846.FiniteStructures
end

-- Lax678846.NondeterministicPolynomialTime
section
namespace Lax678846.NondeterministicPolynomialTime

open Lax678846.FiniteStructures

def encodePair (p : List Bool × List Bool) : List Bool :=
  p.1.flatMap (fun b => [true, b]) ++ false :: p.2

end Lax678846.NondeterministicPolynomialTime
end
