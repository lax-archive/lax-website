-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Card
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Set.Card
import Mathlib.Data.Set.Insert
import Mathlib.Data.Set.Lattice
import Mathlib.Logic.Function.Basic

-- Lax238815.Machines
section
namespace Lax238815.Machines
end Lax238815.Machines
end

-- Lax238815.PolynomialTime
section
namespace Lax238815.PolynomialTime
end Lax238815.PolynomialTime
end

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

namespace Formula

/-- `φ → ψ`. -/
def imp (φ ψ : Formula ν κ) : Formula ν κ := .or (.neg φ) ψ

/-- `φ ↔ ψ`. -/
def iff (φ ψ : Formula ν κ) : Formula ν κ := .and (imp φ ψ) (imp ψ φ)

/-- The conjunction of a list of formulas; the empty conjunction is `⊤`. -/
def bigAnd : List (Formula ν κ) → Formula ν κ
  | [] => .verum
  | φ :: l => .and φ (bigAnd l)

/-- The disjunction of a list of formulas; the empty disjunction is `¬⊤`. -/
def bigOr : List (Formula ν κ) → Formula ν κ
  | [] => .neg .verum
  | φ :: l => .or φ (bigOr l)

/-- `P(t₁, …, tₙ)`. -/
def rel (P : ν) (ts : List (Term κ)) : Formula ν κ := .atom (.rel P ts)

end Formula

end Lax238815.Syntax
end

-- Lax238815.SentenceCodes
section
namespace Lax238815.SentenceCodes
end Lax238815.SentenceCodes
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

-- Lax238815.ConfigurationTree
section
namespace Lax238815.ConfigurationTree

open Lax238815.Syntax Lax238815.Semantics

/-- The predicate names: `Dᵢ`, `Cᵢ`, `L` and `↓⁺` of `σ_enc`, and the names
`aux p` of further unary predicates. -/
inductive Name (α : Type)
  | D (i : ℕ)
  | C (i : ℕ)
  | L
  | desc
  | aux (p : α)

/-- A cell `w·w'` of the `N`-configuration tree: `|w| < 2^N` and `|w'| = N`. -/
structure Cell (N : ℕ) where
  /-- The word `w`: the configuration of the cell. -/
  w : List Bool
  /-- The word `w'`: the position of the cell, in binary. -/
  w' : List Bool
  /-- `|w| < 2^N`. -/
  hw : w.length < 2 ^ N
  /-- `|w'| = N`. -/
  hw' : w'.length = N

/-- The number written by a word in binary, most significant bit first. -/
def binValue (l : List Bool) : ℕ := l.foldl (fun n b => 2 * n + b.toNat) 0

/-- The `i`-th of the `N` bits of `n`, numbered from `0`, most significant
first. -/
def msbBit (N i n : ℕ) : Bool := n.testBit (N - 1 - i)

namespace Cell

variable {N : ℕ}

/-- The depth of the cell `w·w'`: the length of `w`. -/
def depth (c : Cell N) : ℕ := c.w.length

/-- The position of the cell `w·w'`: the number written `w'` in binary. -/
def position (c : Cell N) : ℕ := binValue c.w'

end Cell

/-- The `N`-configuration tree. -/
def configTree (N : ℕ) : Struct (Name Empty) Empty (Cell N) where
  rel
    | .D i, [c] => i < N ∧ msbBit N i c.depth = true
    | .C i, [c] => i < N ∧ msbBit N i c.position = true
    | .L, [c] => c.w.getLast? = some false
    | .desc, [c, c'] =>
        (c.w <+: c'.w ∧ c.w ≠ c'.w) ∨ (c.w = c'.w ∧ List.Lex (· < ·) c.w' c'.w')
    | _, _ => False
  const := fun e => nomatch e
  ord := fun _ _ _ => False

/-- The expansion of a `σ_enc`-structure by the unary predicates `P`. -/
def expandBy {α B : Type} (𝔅 : Struct (Name Empty) Empty B) (P : α → B → Prop) :
    Struct (Name α) Empty B where
  rel
    | .D i, ts => 𝔅.rel (.D i) ts
    | .C i, ts => 𝔅.rel (.C i) ts
    | .L, ts => 𝔅.rel .L ts
    | .desc, ts => 𝔅.rel .desc ts
    | .aux p, [b] => P p b
    | .aux _, _ => False
  const := 𝔅.const
  ord := 𝔅.ord

end Lax238815.ConfigurationTree
end

-- Lax238815.TreeFormula
section
namespace Lax238815.TreeFormula

open Lax238815.Syntax Lax238815.ConfigurationTree

/-- The formulas over the predicate names of `σ_enc`, for all `N`, and further
names; they have no constants. The type fixes no arities, and distinguished
symbols may occur: where the signature matters, it is a hypothesis. -/
abbrev Fm (α : Type) : Type := Formula (Name α) Empty

variable {α : Type}

/-- The atom `P(t)` for a unary predicate `P`. -/
def unary (P : Name α) (t : Term Empty) : Fm α := Formula.rel P [t]

/-- The atom `s ↓⁺ t`. -/
def desc (s t : Term Empty) : Fm α := Formula.rel .desc [s, t]

/-- The literal `Bᵢ(t)` if `b` is `1`, and `¬Bᵢ(t)` if `b` is `0`. -/
def bitLit (B : ℕ → Name α) (i : ℕ) (b : Bool) (t : Term Empty) : Fm α :=
  if b then unary (B i) t else .neg (unary (B i) t)

/-- `B(t) = ℓ`, for `ℓ < 2^N` and the number `B(t)` encoded at `t` by the bits
`B₀, …, B_{N-1}`: the conjunction of `Bᵢ(t)` for the bits `1` of `ℓ` and of
`¬Bᵢ(t)` for its bits `0`. -/
def valEq (N : ℕ) (B : ℕ → Name α) (ℓ : ℕ) (t : Term Empty) : Fm α :=
  Formula.bigAnd ((List.range N).map fun i => bitLit B i (msbBit N i ℓ) t)

/-- `B(s) = B(t)`. -/
def valSame (N : ℕ) (B : ℕ → Name α) (s t : Term Empty) : Fm α :=
  Formula.bigAnd ((List.range N).map fun i => Formula.iff (unary (B i) s) (unary (B i) t))

/-- `B(t) = B(s) + 1`. -/
def valSucc (N : ℕ) (B : ℕ → Name α) (s t : Term Empty) : Fm α :=
  Formula.bigOr ((List.range N).map fun i =>
    .and
      (.and
        (.and (.neg (unary (B i) s)) (unary (B i) t))
        (Formula.bigAnd (((List.range N).filter fun j => i < j).map fun j =>
          .and (unary (B j) s) (.neg (unary (B j) t)))))
      (Formula.bigAnd ((List.range i).map fun j =>
        Formula.iff (unary (B j) s) (unary (B j) t))))

/-- The first conjunct of `φ_tree`: the first cell of the root configuration
exists. -/
def phiRoot (N : ℕ) : Fm α :=
  .ex .x (.and (.and (valEq N .D 0 Term.x) (valEq N .C 0 Term.x)) (.neg (unary .L Term.x)))

/-- The second conjunct of `φ_tree`: every cell but the last of its
configuration has a next cell. -/
def phiNext (N : ℕ) : Fm α :=
  .all .x (Formula.imp (.neg (valEq N .C (2 ^ N - 1) Term.x))
    (.ex .y
      (.and
        (.and
          (.and (desc Term.x Term.y) (valSame N .D Term.y Term.x))
          (valSucc N .C Term.x Term.y))
        (Formula.iff (unary .L Term.x) (unary .L Term.y)))))

/-- `∃y (x ↓⁺ y ∧ D(y) = D(x) + 1 ∧ C(y) = 0 ∧ μ(y))`. -/
def phiChild (N : ℕ) (μ : Fm α) : Fm α :=
  .ex .y
    (.and
      (.and
        (.and (desc Term.x Term.y) (valSucc N .D Term.x Term.y))
        (valEq N .C 0 Term.y))
      μ)

/-- The third conjunct of `φ_tree`: below the last cell of every configuration
of depth less than `2^N - 1` lie the first cells of a left and of a right
child. -/
def phiChildren (N : ℕ) : Fm α :=
  .all .x (Formula.imp
    (.and (valEq N .C (2 ^ N - 1) Term.x) (.neg (valEq N .D (2 ^ N - 1) Term.x)))
    (.and (phiChild N (unary .L Term.y)) (phiChild N (.neg (unary .L Term.y)))))

/-- The sentence `φ_tree`. -/
def phiTree (N : ℕ) : Fm α :=
  .and (.and (phiRoot N) (phiNext N)) (phiChildren N)

end Lax238815.TreeFormula
end

-- Lax238815.Runs
section
namespace Lax238815.Runs

open Lax238815.Syntax Lax238815.Semantics Lax238815.ConfigurationTree

open Lax238815.TreeFormula Lax238815.Machines

open Lax238815.SentenceCodes Lax238815.PolynomialTime

/-- (ii): some expansion of the `N`-configuration tree by `σ_aux` satisfies
`φ_tree ∧ θ`. -/
def TreeExpansion {α : Type} (N : ℕ) (θ : Fm α) : Prop :=
  ∃ P : α → Cell N → Prop, (expandBy (configTree N) P).Models (.and (phiTree N) θ)

end Lax238815.Runs
end
