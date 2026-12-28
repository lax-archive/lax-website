-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Group.Defs
import Mathlib.Computability.DFA
import Mathlib.Computability.Language
import Mathlib.Computability.Partrec
import Mathlib.Computability.Primrec.List
import Mathlib.Data.Finite.Defs
import Mathlib.Data.Set.Basic
import Mathlib.Data.Set.Defs
import Mathlib.Order.Fin.Basic

-- Lax696206.Systems
section
namespace Lax696206.Systems

/-- A system of equations over the variables `Y`. -/
structure System (Y : Type) where
  /-- The unit variable `e`. -/
  unit : Y
  /-- The equations: the triple `(a, b, c)` is the equation `ab = c`. -/
  eqs : Set (Y × Y × Y)
  /-- The marked variable `t`. -/
  marked : Y

end Lax696206.Systems
end

-- Lax696206.Solutions
section
namespace Lax696206.Solutions
end Lax696206.Solutions
end

-- Lax696206.SolvabilityProblem
section
namespace Lax696206.SolvabilityProblem

open Lax696206.Systems

/-- A coded system over the variables `0, …, n`. -/
structure SystemCode where
  /-- The largest variable `n`. -/
  maxVar : ℕ
  /-- The unit variable. -/
  unit : ℕ
  /-- The equations: the triple `(a, b, c)` is the equation `ab = c`. -/
  eqs : List (ℕ × ℕ × ℕ)
  /-- The marked variable. -/
  marked : ℕ

/-- A coded system is the tuple of its four components. -/
def systemCodeEquiv : SystemCode ≃ ℕ × ℕ × List (ℕ × ℕ × ℕ) × ℕ where
  toFun c := (c.maxVar, c.unit, c.eqs, c.marked)
  invFun x := ⟨x.1, x.2.1, x.2.2.1, x.2.2.2⟩
  left_inv := fun _ => rfl
  right_inv := fun _ => rfl

instance : Primcodable SystemCode := Primcodable.ofEquiv _ systemCodeEquiv

/-- The system over the variables `0, …, n` described by a code. -/
def SystemCode.toSystem (c : SystemCode) : System (Fin (c.maxVar + 1)) where
  unit := Fin.clamp c.unit c.maxVar
  eqs := {e | ∃ a b d, (a, b, d) ∈ c.eqs ∧
    e = (Fin.clamp a c.maxVar, Fin.clamp b c.maxVar, Fin.clamp d c.maxVar)}
  marked := Fin.clamp c.marked c.maxVar

end Lax696206.SolvabilityProblem
end

-- Lax696206.DTDs
section
namespace Lax696206.DTDs

/-- A DTD over the alphabet `α`. -/
structure DTD (α : Type) where
  /-- The root label `r`. -/
  root : α
  /-- The content model `𝗋_a` of each label `a`. -/
  content : α → Language α
  /-- Every content model is regular. -/
  regular : ∀ a, (content a).IsRegular

end Lax696206.DTDs
end

-- Lax696206.StreamableDTDs
section
namespace Lax696206.StreamableDTDs
end Lax696206.StreamableDTDs
end

-- Lax696206.StreamabilityProblem
section
namespace Lax696206.StreamabilityProblem

open Lax696206.DTDs

/-- A coded finite automaton: a transition table and a list of accepting states. -/
structure AutomatonCode where
  /-- The transition table: row `q` lists the states `q · 0, q · 1, …`. -/
  table : List (List ℕ)
  /-- The accepting states. -/
  accepting : List ℕ

/-- A coded automaton is the pair of its two lists. -/
def automatonCodeEquiv : AutomatonCode ≃ List (List ℕ) × List ℕ where
  toFun c := (c.table, c.accepting)
  invFun x := ⟨x.1, x.2⟩
  left_inv := fun _ => rfl
  right_inv := fun _ => rfl

instance : Primcodable AutomatonCode := Primcodable.ofEquiv _ automatonCodeEquiv

/-- The automaton over the letters `0, …, n - 1` described by a code. With `k` rows in the
table, its states are `0, …, k`. The entry for the state `q` and the letter `a`, or `k` if it
is missing, is cut off at `k` (`Fin.clamp x k` is the minimum of `x` and `k`). -/
def AutomatonCode.toDFA (c : AutomatonCode) (n : ℕ) : DFA (Fin n) (Fin (c.table.length + 1)) where
  step q a := Fin.clamp ((c.table.getD q []).getD a c.table.length) c.table.length
  start := 0
  accept := {q | (q : ℕ) ∈ c.accepting}

/-- A coded DTD over the labels `0, …, m`, with root label `0`. -/
structure DTDCode where
  /-- A coded automaton for the content model of the root label `0`. -/
  rootRule : AutomatonCode
  /-- Coded automata for the content models of the labels `1, …, m`. -/
  rules : List AutomatonCode

/-- A coded DTD is the pair of its root rule and the list of its other rules. -/
def dtdCodeEquiv : DTDCode ≃ AutomatonCode × List AutomatonCode where
  toFun c := (c.rootRule, c.rules)
  invFun x := ⟨x.1, x.2⟩
  left_inv := fun _ => rfl
  right_inv := fun _ => rfl

instance : Primcodable DTDCode := Primcodable.ofEquiv _ dtdCodeEquiv

/-- The DTD described by a code: its labels are `0, …, m`, its root label is `0`, and the
content model of a label is the language of its coded automaton. -/
def DTDCode.toDTD (c : DTDCode) : DTD (Fin (c.rules.length + 1)) where
  root := 0
  content a := (((c.rootRule :: c.rules).get a).toDFA (c.rules.length + 1)).accepts
  regular _ := ⟨_, inferInstance, _, rfl⟩

end Lax696206.StreamabilityProblem
end

-- Lax696206.SlotLabels
section
namespace Lax696206.SlotLabels

/-- The three ports. -/
inductive Port : Type where
  /-- The port `A`. -/
  | A : Port
  /-- The port `B`. -/
  | B : Port
  /-- The port `C`. -/
  | C : Port

/-- The slot labels over the variables `Y`. -/
inductive Slot (Y : Type) : Type where
  /-- The start label `S`. -/
  | S : Slot Y
  /-- A port, as a slot label. -/
  | port (p : Port) : Slot Y
  /-- The role copy `L_y` of the variable `y` as a left factor. -/
  | L (y : Y) : Slot Y
  /-- The role copy `R_y` of the variable `y` as a right factor. -/
  | R (y : Y) : Slot Y
  /-- The role copy `O_y` of the variable `y` as an output. -/
  | O (y : Y) : Slot Y

end Lax696206.SlotLabels
end

-- Lax696206.RootLists
section
namespace Lax696206.RootLists

open Lax696206.Systems Lax696206.SlotLabels

open Port Slot

variable {Y : Type}

/-- The wanted root list `W = S A L_t`. -/
def listW (I : System Y) : List (Slot Y) :=
  [S, port A, L I.marked]

end Lax696206.RootLists
end

-- Lax696206.WiringEquations
section
namespace Lax696206.WiringEquations

open Lax696206.Systems

variable {Y : Type}

/-- The set `𝓡†`: the equations of the system and the wiring equations `ye = y` and `ey = y` of
every variable `y`. -/
def eqsPlus (I : System Y) : Set (Y × Y × Y) :=
  I.eqs ∪ {q | ∃ y, q = (y, I.unit, y) ∨ q = (I.unit, y, y)}

end Lax696206.WiringEquations
end

-- Lax696206.Gadgets
section
namespace Lax696206.Gadgets

open Lax696206.Systems Lax696206.WiringEquations

variable {Y : Type}

/-- The gadgets of the system `I`. -/
inductive Gadget (I : System Y) : Type where
  /-- The equation gadget of an equation `ab = c` of `𝓡†`. -/
  | eqn (a b c : Y) (h : (a, b, c) ∈ eqsPlus I) : Gadget I
  /-- The calibration gadget `d₀`. -/
  | cal : Gadget I

end Lax696206.Gadgets
end

-- Lax696206.SixLists
section
namespace Lax696206.SixLists

open Lax696206.Systems Lax696206.SlotLabels Lax696206.Gadgets

open Port Slot

variable {Y : Type}

/-- The six lists `Mul(a, b, c)` of an equation `ab = c`. -/
def sixLists (a b c : Y) : Language (Slot Y) :=
  {[port A, L a], [port B, L a], [port B, R b], [port C, R b], [port A, O c], [port C, O c]}

/-- The lists that a gadget permits: `Mul(a, b, c)` for the equation gadget of `ab = c`, and
`S Mul(e, e, e)` for the calibration gadget. -/
def lists {I : System Y} : Gadget I → Language (Slot Y)
  | Gadget.eqn a b c _ => sixLists a b c
  | Gadget.cal => ({[S]} : Language (Slot Y)) * sixLists I.unit I.unit I.unit

end Lax696206.SixLists
end

-- Lax696206.SystemDTD
section
namespace Lax696206.SystemDTD

open Lax696206.Systems Lax696206.DTDs Lax696206.SlotLabels Lax696206.Gadgets Lax696206.SixLists
  Lax696206.RootLists

variable {Y : Type}

/-- The alphabet `Σ = V ∪ D ∪ {r}` of the DTD of the system `I`. -/
inductive Label (I : System Y) : Type where
  /-- The root label `r`. -/
  | root : Label I
  /-- A slot label. -/
  | slot (v : Slot Y) : Label I
  /-- A gadget. -/
  | gadget (d : Gadget I) : Label I

/-- The content models of the DTD of the system `I`: `D*` for a slot label, the lists of the
gadget for a gadget, and the single list `W` for the root label. -/
def rules (I : System Y) : Label I → Language (Label I)
  | Label.slot _ => {w | ∀ x ∈ w, ∃ d, x = Label.gadget d}
  | Label.gadget d => {w | ∃ Z ∈ lists d, w = Z.map Label.slot}
  | Label.root => {(listW I).map Label.slot}

end Lax696206.SystemDTD
end

-- Lax696206.MainEquivalence
section
namespace Lax696206.MainEquivalence

open Lax696206.Systems Lax696206.Solutions Lax696206.SolvabilityProblem Lax696206.DTDs
  Lax696206.StreamableDTDs Lax696206.StreamabilityProblem Lax696206.SystemDTD

/-- The DTD of a system can be constructed effectively: a computable function sends the code
of every system to a code of its DTD, up to a renaming of the labels. -/
axiom exists_computable_code_of_dtd :
    ∃ f : SystemCode → DTDCode, Computable f ∧ ∀ c : SystemCode,
      ∃ ρ : Label c.toSystem ≃ Fin ((f c).rules.length + 1),
        (f c).toDTD.root = ρ Label.root ∧
        ∀ a, (f c).toDTD.content (ρ a) = Language.map ρ (rules c.toSystem a)

end Lax696206.MainEquivalence
end
