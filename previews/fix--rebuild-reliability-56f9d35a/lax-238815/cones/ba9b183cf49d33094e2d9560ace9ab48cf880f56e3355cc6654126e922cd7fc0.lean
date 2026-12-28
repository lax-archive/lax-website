-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Card
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Set.Card
import Mathlib.Data.Set.Lattice
import Mathlib.Logic.Function.Basic
import Mathlib.SetTheory.Cardinal.Finite

-- Lax238815.Syntax
section
namespace Lax238815.Syntax

/-- The two variables. -/
inductive Var
  | x
  | y
  deriving DecidableEq

/-- A term is a variable or a constant symbol. -/
inductive Term (κ : Type)
  | var (v : Var)
  | const (c : κ)

/-- The distinguished binary symbols: `le i` is the symbol `⪯ᵢ` of a linear
order and `succ i` is the symbol `Sᵢ` of its successor relation. -/
inductive OrdSym
  | le (i : ℕ)
  | succ (i : ℕ)

/-- An atom: an equality, a distinguished symbol applied to two terms, or a
predicate name applied to a list of terms, whose length is its arity. -/
inductive Atom (ν κ : Type)
  | eq (s t : Term κ)
  | ord (o : OrdSym) (s t : Term κ)
  | rel (P : ν) (ts : List (Term κ))

/-- The formulas of the two-variable fragment with counting quantifiers. -/
inductive Formula (ν κ : Type)
  | verum
  | atom (a : Atom ν κ)
  | neg (φ : Formula ν κ)
  | and (φ ψ : Formula ν κ)
  | or (φ ψ : Formula ν κ)
  | ex (v : Var) (φ : Formula ν κ)
  | all (v : Var) (φ : Formula ν κ)
  | exGe (n : ℕ) (v : Var) (φ : Formula ν κ)

variable {ν κ : Type}

/-- The variable `x` as a term. -/
def Term.x : Term κ := .var .x

/-- The variable `y` as a term. -/
def Term.y : Term κ := .var .y

/-- The variables of a term. -/
def Term.vars : Term κ → Set Var
  | .var v => {v}
  | .const _ => ∅

/-- The constants of a term. -/
def Term.consts : Term κ → Set κ
  | .var _ => ∅
  | .const c => {c}

/-- The terms of an atom, in order. -/
def Atom.terms : Atom ν κ → List (Term κ)
  | .eq s t => [s, t]
  | .ord _ s t => [s, t]
  | .rel _ ts => ts

/-- The variables that occur in an atom. -/
def Atom.vars (a : Atom ν κ) : Set Var := {v | ∃ t ∈ a.terms, v ∈ t.vars}

/-- The constants that occur in an atom. -/
def Atom.consts (a : Atom ν κ) : Set κ := {c | ∃ t ∈ a.terms, c ∈ t.consts}

namespace Formula

/-- `φ → ψ`. -/
def imp (φ ψ : Formula ν κ) : Formula ν κ := .or (.neg φ) ψ

/-- The conjunction of a list of formulas; the empty conjunction is `⊤`. -/
def bigAnd : List (Formula ν κ) → Formula ν κ
  | [] => .verum
  | φ :: l => .and φ (bigAnd l)

/-- `s = t`. -/
def eq (s t : Term κ) : Formula ν κ := .atom (.eq s t)

/-- `P(t₁, …, tₙ)`. -/
def rel (P : ν) (ts : List (Term κ)) : Formula ν κ := .atom (.rel P ts)

/-- The atoms that occur in a formula. -/
def atoms : Formula ν κ → Set (Atom ν κ)
  | .verum => ∅
  | .atom a => {a}
  | .neg φ => φ.atoms
  | .and φ ψ => φ.atoms ∪ ψ.atoms
  | .or φ ψ => φ.atoms ∪ ψ.atoms
  | .ex _ φ => φ.atoms
  | .all _ φ => φ.atoms
  | .exGe _ _ φ => φ.atoms

/-- The free variables of a formula. -/
def freeVars : Formula ν κ → Set Var
  | .verum => ∅
  | .atom a => a.vars
  | .neg φ => φ.freeVars
  | .and φ ψ => φ.freeVars ∪ ψ.freeVars
  | .or φ ψ => φ.freeVars ∪ ψ.freeVars
  | .ex v φ => φ.freeVars \ {v}
  | .all v φ => φ.freeVars \ {v}
  | .exGe _ v φ => φ.freeVars \ {v}

/-- A sentence is a formula without free variables. -/
def IsSentence (φ : Formula ν κ) : Prop := φ.freeVars = ∅

/-- A formula without counting quantifiers: a formula of `FO²`. -/
def CountingFree : Formula ν κ → Prop
  | .verum => True
  | .atom _ => True
  | .neg φ => φ.CountingFree
  | .and φ ψ => φ.CountingFree ∧ ψ.CountingFree
  | .or φ ψ => φ.CountingFree ∧ ψ.CountingFree
  | .ex _ φ => φ.CountingFree
  | .all _ φ => φ.CountingFree
  | .exGe _ _ _ => False

/-- A formula without quantifiers. -/
def QuantifierFree : Formula ν κ → Prop
  | .verum => True
  | .atom _ => True
  | .neg φ => φ.QuantifierFree
  | .and φ ψ => φ.QuantifierFree ∧ ψ.QuantifierFree
  | .or φ ψ => φ.QuantifierFree ∧ ψ.QuantifierFree
  | .ex _ _ => False
  | .all _ _ => False
  | .exGe _ _ _ => False

/-- The predicate symbols of a formula: the names that occur in it, each with
the arity it is used with. -/
def preds (φ : Formula ν κ) : Set (ν × ℕ) := {p | ∃ ts, Atom.rel p.1 ts ∈ φ.atoms ∧ ts.length = p.2}

/-- The constant symbols of a formula. -/
def consts (φ : Formula ν κ) : Set κ := {c | ∃ a ∈ φ.atoms, c ∈ a.consts}

/-- The distinguished symbols of a formula. -/
def ordSyms (φ : Formula ν κ) : Set OrdSym := {o | ∃ s t, Atom.ord o s t ∈ φ.atoms}

/-- The formula has no constants, and its predicates have arity `1` or `2`. -/
def UnaryBinary (φ : Formula ν κ) : Prop :=
  φ.consts = ∅ ∧ ∀ p ∈ φ.preds, p.2 = 1 ∨ p.2 = 2

end Formula

/-- `C²[O]`: the sentences of the two-variable fragment with counting
quantifiers whose distinguished symbols are in `O`. -/
def C2 (O : Set OrdSym) : Set (Formula ν κ) := {φ | φ.IsSentence ∧ φ.ordSyms ⊆ O}

/-- `FO²[O]`: the sentences of `C²[O]` without counting quantifiers. -/
def FO2 (O : Set OrdSym) : Set (Formula ν κ) := {φ | φ ∈ C2 O ∧ φ.CountingFree}

end Lax238815.Syntax
end

-- Lax238815.Semantics
section
namespace Lax238815.Semantics

open Lax238815.Syntax

/-- A structure with domain `A`, over predicate names `ν` and constant symbols
`κ`. A predicate name applied to `n` terms is read at arity `n`, so `rel P`
takes the list of its arguments. -/
structure Struct (ν κ A : Type) where
  /-- The interpretation of the predicate names, at every arity. -/
  rel : ν → List A → Prop
  /-- The interpretation of the constant symbols. -/
  const : κ → A
  /-- The interpretation of the distinguished symbols `⪯ᵢ` and `Sᵢ`. -/
  ord : OrdSym → A → A → Prop

variable {ν κ A : Type}

namespace Struct

/-- The value of a term under an assignment. -/
def val (𝔄 : Struct ν κ A) (g : Var → A) : Term κ → A
  | .var v => g v
  | .const c => 𝔄.const c

/-- The truth of an atom under an assignment. -/
def HoldsAtom (𝔄 : Struct ν κ A) (g : Var → A) : Atom ν κ → Prop
  | .eq s t => 𝔄.val g s = 𝔄.val g t
  | .ord o s t => 𝔄.ord o (𝔄.val g s) (𝔄.val g t)
  | .rel P ts => 𝔄.rel P (ts.map (𝔄.val g))

/-- The satisfaction relation: `𝔄.Sat g φ` says that `φ` holds in `𝔄` under
the assignment `g`. -/
def Sat (𝔄 : Struct ν κ A) : (Var → A) → Formula ν κ → Prop
  | _, .verum => True
  | g, .atom a => 𝔄.HoldsAtom g a
  | g, .neg φ => ¬ 𝔄.Sat g φ
  | g, .and φ ψ => 𝔄.Sat g φ ∧ 𝔄.Sat g ψ
  | g, .or φ ψ => 𝔄.Sat g φ ∨ 𝔄.Sat g ψ
  | g, .ex v φ => ∃ a, 𝔄.Sat (Function.update g v a) φ
  | g, .all v φ => ∀ a, 𝔄.Sat (Function.update g v a) φ
  | g, .exGe n v φ =>
      ∃ s : Finset A, s.card = n ∧ ∀ a ∈ s, 𝔄.Sat (Function.update g v a) φ

/-- `𝔄 ⊨ φ`: the formula holds under every assignment. -/
def Models (𝔄 : Struct ν κ A) (φ : Formula ν κ) : Prop := ∀ g : Var → A, 𝔄.Sat g φ

end Struct

end Lax238815.Semantics
end

-- Lax238815.OrderedStructures
section
namespace Lax238815.OrderedStructures

open Lax238815.Syntax Lax238815.Semantics

variable {ν κ A : Type}

/-- A (non-strict) linear order on `A`. -/
structure IsLinOrd (le : A → A → Prop) : Prop where
  /-- Reflexivity. -/
  refl : ∀ a, le a a
  /-- Antisymmetry. -/
  antisymm : ∀ a b, le a b → le b a → a = b
  /-- Transitivity. -/
  trans : ∀ a b c, le a b → le b c → le a c
  /-- Totality. -/
  total : ∀ a b, le a b ∨ le b a

/-- The strict part `≺` of `⪯`. -/
def strict (le : A → A → Prop) (a b : A) : Prop := le a b ∧ ¬ le b a

/-- The successor relation of `⪯`: `b` is strictly above `a`, and no element
lies strictly between them. -/
def succOf (le : A → A → Prop) (a b : A) : Prop :=
  strict le a b ∧ ¬ ∃ c, strict le a c ∧ strict le c b

/-- A structure is ordered, with respect to the set `O` of distinguished
symbols: every `⪯ᵢ ∈ O` is a linear order, and every `Sᵢ ∈ O` is the successor
relation of some linear order on the domain, namely of `⪯ᵢ` if `⪯ᵢ ∈ O`. -/
def Ordered (O : Set OrdSym) (𝔄 : Struct ν κ A) : Prop :=
  (∀ i, OrdSym.le i ∈ O → IsLinOrd (𝔄.ord (.le i))) ∧
  (∀ i, OrdSym.succ i ∈ O → ∃ le : A → A → Prop,
    IsLinOrd le ∧ 𝔄.ord (.succ i) = succOf le ∧
      (OrdSym.le i ∈ O → le = 𝔄.ord (.le i)))

end Lax238815.OrderedStructures
end

-- Lax238815.FaithfulSteps
section
namespace Lax238815.FaithfulSteps

open Lax238815.Syntax Lax238815.Semantics Lax238815.OrderedStructures

variable {ν κ : Type}

/-- `φ` has an ordered model with domain `A`. -/
def ModelOn (O : Set OrdSym) (A : Type) (φ : Formula ν κ) : Prop :=
  ∃ 𝔄 : Struct ν κ A, Ordered O 𝔄 ∧ 𝔄.Models φ

/-- A step is faithful for domains with at least `n` elements: for every
finite `A` with at least `n` elements, the input has an ordered model with
domain `A` (`In A`) if and only if the output of some run `r` has one
(`Out r A`). -/
def FaithfulFrom (n : ℕ) {ι : Type} (In : Type → Prop) (Out : ι → Type → Prop) : Prop :=
  ∀ (A : Type) [Finite A], n ≤ Nat.card A → (In A ↔ ∃ r : ι, Out r A)

/-- A step is faithful: it is faithful for domains with at least two
elements. -/
def Faithful {ι : Type} (In : Type → Prop) (Out : ι → Type → Prop) : Prop :=
  FaithfulFrom 2 In Out

end Lax238815.FaithfulSteps
end

-- Lax238815.QuantifierElimination
section
namespace Lax238815.QuantifierElimination

open Lax238815.Syntax Lax238815.Semantics Lax238815.OrderedStructures

open Lax238815.FaithfulSteps

/-- The names of the predicates of Step 4: the old names, and the name of the
fresh predicate `P_θ` for a formula `θ` over these names. -/
inductive Name (ν κ : Type)
  | old (P : ν)
  | sub (θ : Formula (Name ν κ) κ)

variable {ν κ : Type}

/-- The variable other than `v`. -/
def other : Var → Var
  | .x => .y
  | .y => .x

/-- An atom of the input over the names of Step 4: the old names are kept. -/
def oldAtom : Atom ν κ → Atom (Name ν κ) κ
  | .eq s t => .eq s t
  | .ord o s t => .ord o s t
  | .rel P ts => .rel (.old P) ts

/-- The input over the names of Step 4, with `∀` read as `¬∃¬`. -/
def start : Formula ν κ → Formula (Name ν κ) κ
  | .verum => .verum
  | .atom a => .atom (oldAtom a)
  | .neg φ => .neg (start φ)
  | .and φ ψ => .and (start φ) (start ψ)
  | .or φ ψ => .or (start φ) (start ψ)
  | .ex v φ => .ex v (start φ)
  | .all v φ => .neg (.ex v (.neg (start φ)))
  | .exGe n v φ => .exGe n v (start φ)

/-- The atom `P_θ(u)` for `θ = ∃v η`, where `u` is the variable other than
`v`. -/
def fresh (v : Var) (η : Formula (Name ν κ) κ) : Formula (Name ν κ) κ :=
  Formula.rel (Name.sub (.ex v η)) [Term.var (other v)]

/-- `Replace θ π ψ ψ'`: the formula `ψ'` is `ψ` with one occurrence of the
subformula `θ` replaced by `π`. Occurrences below `∀` and `∃^{≥ n}` are left out:
the formulas obtained from an `FO²`-sentence have no such quantifiers. -/
inductive Replace (θ π : Formula (Name ν κ) κ) :
    Formula (Name ν κ) κ → Formula (Name ν κ) κ → Prop
  | here : Replace θ π θ π
  | neg (ψ ψ' : Formula (Name ν κ) κ) (h : Replace θ π ψ ψ') :
      Replace θ π (.neg ψ) (.neg ψ')
  | andLeft (ψ ψ' ξ : Formula (Name ν κ) κ) (h : Replace θ π ψ ψ') :
      Replace θ π (.and ψ ξ) (.and ψ' ξ)
  | andRight (ψ ψ' ξ : Formula (Name ν κ) κ) (h : Replace θ π ψ ψ') :
      Replace θ π (.and ξ ψ) (.and ξ ψ')
  | orLeft (ψ ψ' ξ : Formula (Name ν κ) κ) (h : Replace θ π ψ ψ') :
      Replace θ π (.or ψ ξ) (.or ψ' ξ)
  | orRight (ψ ψ' ξ : Formula (Name ν κ) κ) (h : Replace θ π ψ ψ') :
      Replace θ π (.or ξ ψ) (.or ξ ψ')
  | ex (w : Var) (ψ ψ' : Formula (Name ν κ) κ) (h : Replace θ π ψ ψ') :
      Replace θ π (.ex w ψ) (.ex w ψ')

/-- `Run ψ φ₀ l`: starting from `ψ`, the replacements of subformulas
`θ = ∃v η` with `η` quantifier-free by `P_θ(u)` end in the quantifier-free
formula `φ₀`, and `l` lists the pairs `v, η` in the order of the
replacements. -/
inductive Run : Formula (Name ν κ) κ → Formula (Name ν κ) κ →
    List (Var × Formula (Name ν κ) κ) → Prop
  | done (ψ : Formula (Name ν κ) κ) (h : ψ.QuantifierFree) : Run ψ ψ []
  | step (ψ ψ' φ₀ : Formula (Name ν κ) κ) (v : Var) (η : Formula (Name ν κ) κ)
      (l : List (Var × Formula (Name ν κ) κ)) (hη : η.QuantifierFree)
      (hrep : Replace (.ex v η) (fresh v η) ψ ψ') (hrun : Run ψ' φ₀ l) :
      Run ψ φ₀ ((v, η) :: l)

end Lax238815.QuantifierElimination
end

-- Lax238815.ScottNormalForm
section
namespace Lax238815.ScottNormalForm

open Lax238815.Syntax Lax238815.Semantics Lax238815.OrderedStructures

variable {ν κ : Type}

/-- The sentence `∀x∀y χ ∧ ⋀ᵢ ∀x∃y (x ≠ y ∧ χᵢ)`. -/
def scott {m : ℕ} (χ : Formula ν κ) (χs : Fin m → Formula ν κ) : Formula ν κ :=
  .and (.all .x (.all .y χ))
    (Formula.bigAnd (List.ofFn fun i =>
      .all .x (.ex .y (.and (.neg (Formula.eq Term.x Term.y)) (χs i)))))

end Lax238815.ScottNormalForm
end

-- Lax238815.Regrouping
section
namespace Lax238815.Regrouping

open Lax238815.Syntax Lax238815.Semantics Lax238815.OrderedStructures

open Lax238815.ScottNormalForm Lax238815.FaithfulSteps Lax238815.QuantifierElimination

variable {ν κ μ : Type}

/-- A term with the two variables swapped. -/
def swapTerm : Term κ → Term κ
  | .var v => .var (other v)
  | .const c => .const c

/-- An atom with the two variables swapped. -/
def swapAtom : Atom μ κ → Atom μ κ
  | .eq s t => .eq (swapTerm s) (swapTerm t)
  | .ord o s t => .ord o (swapTerm s) (swapTerm t)
  | .rel P ts => .rel P (ts.map swapTerm)

/-- A formula with the two variables swapped. -/
def swap : Formula μ κ → Formula μ κ
  | .verum => .verum
  | .atom a => .atom (swapAtom a)
  | .neg φ => .neg (swap φ)
  | .and φ ψ => .and (swap φ) (swap ψ)
  | .or φ ψ => .or (swap φ) (swap ψ)
  | .ex v φ => .ex (other v) (swap φ)
  | .all v φ => .all (other v) (swap φ)
  | .exGe n v φ => .exGe n (other v) (swap φ)

/-- Renaming the variables `u, v` into `x, y`, where `u` is the variable other
than `v`. -/
def rename (v : Var) (ξ : Formula μ κ) : Formula μ κ :=
  match v with
  | .x => swap ξ
  | .y => ξ

/-- A term with `y` replaced by `x`. -/
def diagTerm : Term κ → Term κ
  | .var _ => .var .x
  | .const c => .const c

/-- An atom with `y` replaced by `x`. -/
def diagAtom : Atom μ κ → Atom μ κ
  | .eq s t => .eq (diagTerm s) (diagTerm t)
  | .ord o s t => .ord o (diagTerm s) (diagTerm t)
  | .rel P ts => .rel P (ts.map diagTerm)

/-- `η(x, x)`: a quantifier-free formula `η` with `y` replaced by `x`. A
quantified subformula is left as it is. -/
def diag : Formula μ κ → Formula μ κ
  | .verum => .verum
  | .atom a => .atom (diagAtom a)
  | .neg φ => .neg (diag φ)
  | .and φ ψ => .and (diag φ) (diag ψ)
  | .or φ ψ => .or (diag φ) (diag ψ)
  | .ex v φ => .ex v φ
  | .all v φ => .all v φ
  | .exGe n v φ => .exGe n v φ

/-- `χᵢ := ηᵢ(x, x) ∨ ηᵢ(x, y)`. -/
def distinct (η : Formula μ κ) : Formula μ κ := .or (diag η) η

/-- The universal half `η → P_θ(u)` of a sentence set aside, renamed. -/
def univHalf (p : Var × Formula (Name ν κ) κ) : Formula (Name ν κ) κ :=
  rename p.1 (Formula.imp p.2 (fresh p.1 p.2))

/-- `ηᵢ`: the existential half `P_θ(u) → η` of a sentence set aside,
renamed. -/
def exHalf (p : Var × Formula (Name ν κ) κ) : Formula (Name ν κ) κ :=
  rename p.1 (Formula.imp (fresh p.1 p.2) p.2)

/-- `χ`: the conjunction of `φ₀` and of the universal halves. -/
def chi (φ₀ : Formula (Name ν κ) κ) (l : List (Var × Formula (Name ν κ) κ)) :
    Formula (Name ν κ) κ :=
  Formula.bigAnd (φ₀ :: l.map univHalf)

/-- The existential conjuncts of the result: `χᵢ` for every `ηᵢ`, and then
`⊤`. -/
def chis (l : List (Var × Formula (Name ν κ) κ)) : Fin (l.length + 1) → Formula (Name ν κ) κ :=
  fun i => if h : i.val < l.length then distinct (exHalf (l[i.val]'h)) else .verum

/-- Step 4 is faithful: its input has an ordered model with a given domain of
at least two elements if and only if the result has one. -/
axiom step_four_faithful (O : Set OrdSym)
    (φ : Formula ν κ) (hφ : φ ∈ (FO2 O : Set (Formula ν κ))) (hub : φ.UnaryBinary)
    (φ₀ : Formula (Name ν κ) κ) (l : List (Var × Formula (Name ν κ) κ))
    (hrun : Run (start φ) φ₀ l) :
    Faithful (fun A => ModelOn O A φ)
      (fun (_ : Unit) A => ModelOn O A (scott (chi φ₀ l) (chis l)))

end Lax238815.Regrouping
end
