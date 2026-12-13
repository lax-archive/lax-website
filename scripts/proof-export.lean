-- The host prepends proof-unpack.lean and proof-codec.lean to this exporter.
open Lean
set_option maxRecDepth 1000000
set_option maxHeartbeats 0

namespace LaxProofExport

structure Encoding where
  copied : NameSet := {}
  names : Array Json := #[]
  nameIds : NameMap Nat := {}
  levels : Array Json := #[]
  levelIds : Std.HashMap Level Nat := {}
  exprs : ByteArray := {}
  exprIds : ExprMap Nat := {}

abbrev EncodeM := StateT Encoding IO
private def row (tag : String) (args : Array Json := #[]) : Json := .arr (#[toJson tag] ++ args)

partial def encodeName (n : Name) : EncodeM Nat := do
  if n == .anonymous then return 0
  if let some id := (← get).nameIds.find? n then return id
  let value ← match n with
    | .str p s => pure <| row "s" #[toJson (← encodeName p), toJson s]
    | .num p i => pure <| row "n" #[toJson (← encodeName p), toJson i]
    | .anonymous => throw <| IO.userError "unexpected anonymous name"
  let id := (← get).names.size + 1
  modify fun s => { s with names := s.names.push value, nameIds := s.nameIds.insert n id }
  return id

-- Several modules may use the same private user-facing name. In a single
-- file Lean normalizes those names and reports a collision. Preserve their
-- full identity under a non-private prefix, including constructor/recursor
-- names and projection types. Imported Lean/Mathlib names remain unchanged.
def encodeConstant (n : Name) : EncodeM Nat := do
  encodeName (if isPrivateName n && (← get).copied.contains n then `LaxProofExport.Helpers ++ n else n)

partial def encodeLevel (l : Level) : EncodeM Nat := do
  if let some id := (← get).levelIds[l]? then return id
  let value ← match l with
    | .zero => pure <| row "z"
    | .succ a => pure <| row "s" #[toJson (← encodeLevel a)]
    | .max a b => pure <| row "m" #[toJson (← encodeLevel a), toJson (← encodeLevel b)]
    | .imax a b => pure <| row "i" #[toJson (← encodeLevel a), toJson (← encodeLevel b)]
    | .param n => pure <| row "p" #[toJson (← encodeName n)]
    | .mvar _ => throw <| IO.userError "unresolved universe in proof"
  let id := (← get).levels.size
  modify fun s => { s with levels := s.levels.push value, levelIds := s.levelIds.insert l id }
  return id

private def encodeBinder : BinderInfo → Nat
  | .default => 0
  | .implicit => 1
  | .strictImplicit => 2
  | .instImplicit => 3

-- Unsigned LEB128. Most references are to expressions just emitted.
private def putNat (bytes : ByteArray) (n : Nat) : ByteArray := Id.run do
  let mut out := bytes
  let mut v := n
  while v >= 128 do
    out := out.push (v.toUInt8 ||| 128)
    v := v >>> 7
  return out.push v.toUInt8

private def putString (bytes : ByteArray) (s : String) : ByteArray :=
  putNat bytes s.utf8ByteSize ++ s.toUTF8

partial def encodeExpr (e : Expr) : EncodeM Nat := do
  if let some id := (← get).exprIds.get? e then return id
  if let .mdata _ b := e then return ← encodeExpr b
  -- Record children before their parent. Tags 0–8 cover non-applications.
  -- Applications (the common case) store two backwards offsets.
  let put : Nat → ByteArray → ByteArray ← match e with
    | .app f a => do
      let i ← encodeExpr f
      let j ← encodeExpr a
      pure fun (id : Nat) bytes => putNat (putNat bytes (id - i + 8)) (id - j)
    | .bvar i => pure fun _ bytes => putNat (bytes.push 0) i
    | .sort l => do
      let i ← encodeLevel l
      pure fun _ bytes => putNat (bytes.push 1) i
    | .const n ls => do
      let i ← encodeConstant n
      let us ← ls.mapM encodeLevel
      pure fun _ bytes => us.foldl putNat (putNat (putNat (bytes.push 2) i) us.length)
    | .lam n t b bi | .forallE n t b bi => do
      let name ← encodeName n
      let i ← encodeExpr t
      let j ← encodeExpr b
      let tag : UInt8 := if e.isLambda then 3 else 4
      pure fun id bytes => putNat (putNat (putNat (putNat (bytes.push tag) name) (id - i)) (id - j)) (encodeBinder bi)
    | .letE n t v b d => do
      let name ← encodeName n
      let i ← encodeExpr t
      let j ← encodeExpr v
      let k ← encodeExpr b
      pure fun id bytes => (putNat (putNat (putNat (putNat (bytes.push 5) name) (id - i)) (id - j)) (id - k)).push (if d then 1 else 0)
    | .lit (.natVal n) => pure fun _ bytes => putNat (bytes.push 6) n
    | .lit (.strVal s) => pure fun _ bytes => putString (bytes.push 7) s
    | .proj n i b => do
      let name ← encodeConstant n
      let j ← encodeExpr b
      pure fun id bytes => putNat (putNat (putNat (bytes.push 8) name) i) (id - j)
    | _ => throw <| IO.userError "unresolved variable in proof"
  let id := (← get).exprIds.size
  modify fun s => { s with exprs := put id s.exprs, exprIds := s.exprIds.insert e id }
  return id

def encodeDecl (d : Declaration) : EncodeM Json := do
  match d with
  | .inductDecl ls np types false =>
    let params ← ls.mapM encodeName
    let types ← types.mapM fun t => do
      let name ← encodeConstant t.name
      let type ← encodeExpr t.type
      let ctors ← t.ctors.mapM fun c => do pure <| Json.arr #[toJson (← encodeConstant c.name), toJson (← encodeExpr c.type)]
      pure <| Json.arr #[toJson name, toJson type, toJson ctors]
    return row "i" #[toJson params, toJson np, toJson types]
  | .defnDecl v =>
    let base := #[toJson (← encodeConstant v.name), toJson (← v.levelParams.mapM encodeName), toJson (← encodeExpr v.type), toJson (← encodeExpr v.value)]
    let hint := match v.hints with
      | .abbrev => #[toJson "a"]
      | .opaque => #[toJson "o"]
      | .regular n => #[toJson "r", toJson n.toNat]
    return row "d" (base ++ hint)
  | .thmDecl v => return row "t" #[toJson (← encodeConstant v.name), toJson (← v.levelParams.mapM encodeName), toJson (← encodeExpr v.type), toJson (← encodeExpr v.value)]
  | .opaqueDecl v => return row "o" #[toJson (← encodeConstant v.name), toJson (← v.levelParams.mapM encodeName), toJson (← encodeExpr v.type), toJson (← encodeExpr v.value)]
  | _ => throw <| IO.userError "unsupported proof declaration"

structure Closure where
  done : NameSet := {}
  active : NameSet := {}
  declarations : Array Declaration := #[]
  externalModules : NameSet := {}

structure Context where
  source : Environment
  archive : Std.HashSet Nat
  witnesses : NameMap Name

abbrev CollectM := StateT Closure IO

-- Unlike Expr.getUsedConstants, this includes the type named by a projection.
partial def dependencies (e : Expr) : StateM (ExprSet × NameSet) Unit := do
  if (← get).1.contains e then return
  modify fun (seen, ns) => (seen.insert e, ns)
  match e with
  | .const n _ => modify fun (seen, ns) => (seen, ns.insert n)
  | .proj n _ b =>
    modify fun (seen, ns) => (seen, ns.insert n)
    dependencies b
  | .app f a => dependencies f; dependencies a
  | .lam _ t b _ | .forallE _ t b _ => dependencies t; dependencies b
  | .letE _ t v b _ => dependencies t; dependencies v; dependencies b
  | .mdata _ b => dependencies b
  | _ => pure ()

mutual
partial def collectExpr (ctx : Context) (e : Expr) : CollectM Unit := do
  let ns := ((dependencies e).run ({}, {})).2.2.toArray.qsort Name.lt
  for n in ns do collect ctx n

partial def collect (ctx : Context) (n : Name) : CollectM Unit := do
  if n == ``sorryAx then throw <| IO.userError "proof contains sorry"
  if (← get).done.contains n then return
  let some info := ctx.source.find? n | throw <| IO.userError s!"missing proof dependency {n}"
  let some moduleIndex := ctx.source.getModuleIdxFor? n | return
  if !ctx.archive.contains moduleIndex then
    modify fun s => { s with externalModules := s.externalModules.insert ctx.source.header.modules[moduleIndex]!.module }
    return
  if (← get).active.contains n then throw <| IO.userError s!"cyclic proof dependency {n}"
  match info with
  | .inductInfo v => collectInductive ctx v
  | .ctorInfo v => collect ctx v.induct
  | .recInfo v =>
    let some parent := v.all.head? | throw <| IO.userError s!"missing recursor parent {n}"
    collect ctx parent
  | _ =>
    modify fun s => { s with active := s.active.insert n }
    let d ← match info with
      | .axiomInfo v => do
        let some witness := ctx.witnesses.find? n | throw <| IO.userError s!"unproved archive axiom {n}"
        let some (.thmInfo proof) := ctx.source.find? witness | throw <| IO.userError s!"missing theorem {witness}"
        if proof.levelParams.length != v.levelParams.length then throw <| IO.userError s!"universe mismatch for {n}"
        let ls := v.levelParams.map Level.param
        let pt := proof.type.instantiateLevelParams proof.levelParams ls
        match Kernel.isDefEq ctx.source {} pt v.type with
        | .ok true => pure ()
        | _ => throw <| IO.userError s!"proof type mismatch for {n}"
        let value := proof.value.instantiateLevelParams proof.levelParams ls
        pure <| Declaration.thmDecl { name := n, levelParams := v.levelParams, type := v.type, value }
      | .defnInfo v =>
        if v.safety != .safe then throw <| IO.userError s!"unsafe proof dependency {n}"
        else pure <| Declaration.defnDecl v
      | .thmInfo v => pure <| Declaration.thmDecl v
      | .opaqueInfo v =>
        if v.isUnsafe then throw <| IO.userError s!"unsafe proof dependency {n}"
        else pure <| Declaration.opaqueDecl v
      | _ => throw <| IO.userError s!"unsupported proof dependency {n}"
    match d with
    | .thmDecl v => collectExpr ctx v.type; collectExpr ctx v.value
    | .defnDecl v => collectExpr ctx v.type; collectExpr ctx v.value
    | .opaqueDecl v => collectExpr ctx v.type; collectExpr ctx v.value
    | _ => pure ()
    modify fun s => { s with active := s.active.erase n, done := s.done.insert n, declarations := s.declarations.push d }

partial def collectInductive (ctx : Context) (root : InductiveVal) : CollectM Unit := do
  if root.isUnsafe then throw <| IO.userError s!"unsafe inductive {root.name}"
  let infos ← root.all.mapM fun n => do
    let some (.inductInfo v) := ctx.source.find? n | throw <| IO.userError s!"missing inductive {n}"
    pure v
  -- Kernel-generated constructors/recursors are produced by inductDecl. Mark
  -- the whole mutual family before following recursive constructor types.
  for v in infos do
    for n in v.name :: (v.name.appendCore `rec) :: v.ctors do
      modify fun s => { s with done := s.done.insert n }
  if let some n := root.all.head? then
    for i in [:root.numNested] do
      modify fun s => { s with done := s.done.insert ((n.appendCore `rec).appendIndexAfter (i + 1)) }
  let types ← infos.mapM fun v => do
    collectExpr ctx v.type
    let ctors ← v.ctors.mapM fun n => do
      let some (.ctorInfo c) := ctx.source.find? n | throw <| IO.userError s!"missing constructor {n}"
      collectExpr ctx c.type
      pure ({ name := c.name, type := c.type } : Constructor)
    pure ({ name := v.name, type := v.type, ctors } : InductiveType)
  modify fun s => { s with declarations := s.declarations.push (.inductDecl root.levelParams root.numParams types false) }
end

structure Witness where
  statement : Array String
  proof : Array String
  deriving FromJson

structure Request where
  roots : Array (Array String)
  modules : Array (Array String)
  archiveModules : Array (Array String)
  witnesses : Array Witness
  output : String
  deriving FromJson

structure Packed where
  file : String
  original : String
  bytes : Nat
  deriving FromJson

structure CheckRequest extends Packed where
  roots : Array (Array String)
  baseModules : Array (Array String)
  deriving FromJson

def readJson (file : String) : IO Json := do
  match Json.parse (← IO.FS.readFile file) with
  | .ok j => pure j
  | .error e => throw <| IO.userError e

def nameFromParts (parts : Array String) : Name := parts.foldl Name.str .anonymous

def exportProof (request : Request) (source : Environment) (archive : Std.HashSet Nat) : IO Unit := do
  let witnesses := request.witnesses.foldl (fun ns w => ns.insert (nameFromParts w.statement) (nameFromParts w.proof)) ({} : NameMap Name)
  let ctx := { source, archive, witnesses : Context }
  let (_, closure) ← (request.roots.forM fun root => collect ctx (nameFromParts root)).run {}
  let (decls, encoding) ← (closure.declarations.mapM encodeDecl).run { copied := closure.done }
  let header := Json.arr #[.arr encoding.names, .arr encoding.levels, .arr decls]
  -- This is a staging file, not a published export. A separate process checks
  -- it from Lean/Mathlib alone, avoiding two large imported environments here.
  IO.FS.writeBinFile request.output (putString {} header.compress ++ encoding.exprs)
  let imports := (closure.externalModules.insert `Lean).toArray.qsort Name.lt
  IO.FS.writeFile (request.output ++ ".imports.json") (toJson (imports.map Name.toString)).compress

def checkProof (request : CheckRequest) (base : Environment) : IO Unit := do
  let restored ← IO.ofExcept <| unpack (← IO.FS.readFile request.file) request.bytes
  unless restored == (← IO.FS.readBinFile request.original) do
    throw <| IO.userError "compressed proof round trip failed"
  let declarations ← IO.ofExcept <| decode restored
  let opts := maxRecDepth.set (maxHeartbeats.set {} 0) (USize.size - 1)
  let mut checked := base.toKernelEnv
  for declaration in declarations do
    match checked.addDecl opts declaration with
    | .ok env => checked := env
    | .error _ => throw <| IO.userError s!"kernel rejected {declaration.getNames}"
  for parts in request.roots do
    let root := nameFromParts parts
    unless (checked.find? root).any (fun info => match info with | .thmInfo _ => true | _ => false) do
      throw <| IO.userError s!"export did not prove {root}"
  IO.FS.writeFile (request.original ++ ".checked") "checked\n"

unsafe def checkBatch (file : String) : IO Unit := do
  let requests : Array CheckRequest ← IO.ofExcept <| fromJson? (← readJson file)
  let some first := requests[0]? | return
  initSearchPath (← findSysroot)
  -- A generated Mathlib helper can occur in more than one module. Its
  -- recorded owner depends on import order. Check the file's actual imports.
  let imports := first.baseModules
  unless requests.all (·.baseModules == imports) do
    throw <| IO.userError "mixed proof check environments"
  let modules := imports.map nameFromParts
  let base ← importModules (modules.map fun m => { module := m }) {} (loadExts := false)
  for request in requests do
    try checkProof request base
    catch error => throw <| IO.userError s!"{request.original}: {error}"

unsafe def exportBatch (file : String) : IO Unit := do
  let requests : Array Request ← IO.ofExcept <| fromJson? (← readJson file)
  initSearchPath (← findSysroot)
  let modules := (requests.foldl (fun ns r => r.modules.foldl (fun ns m => ns.insert (nameFromParts m)) ns) ({} : NameSet)).toArray.qsort Name.lt
  -- Never execute captured initializers or load captured native libraries.
  let source ← importModules (modules.map fun m => { module := m }) {} (trustLevel := 1024) (loadExts := false)
  let archiveModules := requests.foldl (fun ns r => r.archiveModules.foldl (fun ns m => ns.insert (nameFromParts m)) ns) ({} : NameSet)
  let mut archive : Std.HashSet Nat := {}
  for i in [:source.header.modules.size] do
    if archiveModules.contains source.header.modules[i]!.module then archive := archive.insert i
  for request in requests do
    try exportProof request source archive
    catch error => throw <| IO.userError s!"{request.output}: {error}"

end LaxProofExport

unsafe def main (args : List String) : IO UInt32 := do
  match args with
  | ["--check-proofs", request] => LaxProofExport.checkBatch request
  | ["--verify-packed", request] =>
    let files : Array LaxProofExport.Packed ← IO.ofExcept <| fromJson? (← LaxProofExport.readJson request)
    for file in files do
      let restored ← IO.ofExcept <| LaxProofExport.unpack (← IO.FS.readFile file.file) file.bytes
      unless restored == (← IO.FS.readBinFile file.original) do
        throw <| IO.userError s!"compressed proof round trip failed: {file.original}"
  | ["--imports", request] =>
    let paths : Array String ← IO.ofExcept <| fromJson? (← LaxProofExport.readJson request)
    IO.print "["
    for i in [:paths.size] do
      let file := paths[i]!
      -- Keep regions alive until this short-lived scanner exits: names in the
      -- printed JSON may still share storage with the compacted module data.
      let (data, _) ← readModuleData file
      let result := Json.arr #[toJson file, toJson (data.imports.map (·.module.toString))]
      IO.print ((if i == 0 then "" else ",") ++ result.compress)
    IO.println "]"
  | [request] => LaxProofExport.exportBatch request
  | _ => throw <| IO.userError "usage: proof-export <request.json> | --imports <paths.json>"
  return 0
