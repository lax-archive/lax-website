# Lax Website

This repository is the complete, standalone source for the Lax Lean Archive
website. It owns:

- editorial Markdown in `content/`;
- HTML rendering and page templates in `src/sitegen/`;
- browser JavaScript, CSS, vendored Latin Modern fonts, and the vendored
  pdf.js build behind the paper viewer (`assets/site/pdfjs/`, refreshed
  from the pinned `pdfjs-dist` dev dependency by `npm run pdfjs:vendor`) in
  `assets/site/`;
- the command-line build and local preview server;
- tests for rendering, links, graphs, math, source display, and security;
- continuous integration and GitHub Pages deployment workflows.

Archive submissions are data, not website source. The generator reads the
public [`lax-archive/lax-database`](https://github.com/lax-archive/lax-database)
repository and never modifies it.

A manifest with `unlisted: true` keeps its submission, concept, proof, and
paper pages available by direct URL, but omits the record from archive-wide
browse, search, topic, review, comment-activity, proof-obligation, and
machine-readable index surfaces. Those direct pages also ask search engines
not to index them. A manifest with `anonymous: true` remains discoverable but
withholds authorship, citation, and source-repository details.

## Requirements

- Node.js 20 or newer
- npm
- a local checkout of `lax-archive/lax-database`
- for archive graph measurement: pinned Chrome for Testing `150.0.7871.124`,
  or a complete exact-metrics cache. Set `GRAPH_CHROME` to that executable.
  CI provisions it; installing the packaged local renderer does not.

## Local setup

```sh
npm ci
git clone https://github.com/lax-archive/lax-database.git data/lax-db
npm run check
```

Build the complete static website into `_site/`:

```sh
npm run papers:fetch   # once per database change; see "Papers" below
npm run references:fetch
npm run lean:prepare
npm run site:build
```

Quick local builds can skip the papers and compiler reference cache:

```sh
npm run site:build -- --no-papers --no-references
```

Preview it locally and rebuild when database, content, or assets change:

```sh
npm run site:serve
```

The preview is available at <http://localhost:3000/>. Override defaults when
needed:

```sh
npm run site:serve -- --database /path/to/lax-db --out /tmp/lax-site --port 8080
```

Submission, concept, and proof source links target immutable commits on
GitHub, GitLab.com, Codeberg, or Bitbucket Cloud according to the repository
host stored in the Archive database.

## Papers

A submission may carry a LaTeX paper that the archive compiled itself. Its
record names the PDF by digest (`paper.pdf.registryBlob`, a blob of the
submission's capture in the public `ghcr.io` registry); the bytes are not
in `lax-database`. `npm run papers:fetch` downloads every referenced PDF the
local cache lacks into `data/papers/<digest>.pdf` (anonymously, verified
against the digest), and `site:build` then emits `<id>/paper.pdf` beside
`<id>/paper.html` — the page that shows the PDF with a card for every
passage the author marked (a concept, a proof, or a submission), placed
beside the passage by `assets/site/manuscript.js`: each passage is one
flat region per column (the geometry in `manuscript-place.js` and
`manuscript-regions.js`), clipped on partial first and last lines with
rounded corners and padding that leaves a small gap between adjacent
declarations. The passage and its band across the gutter form one seamless
path. A short passage within one line connects directly across empty space,
treating equation labels as whitespace. When other text follows it, a thin
probe leaves its top-right corner and passes
above that text. The probe shares the passage's fill and widens to the
card's full height in the gutter.
Overlapping highlights accumulate color; hovering or pinning expands the
whole band and reserves the open card’s height in the rail. Submission annotations
use lavender.
A card opens while its first line or passage is hovered and stays open when
its first line is clicked outside the links. Moving into an unpinned card's
body folds it closed. A concept card carries the
concept's Lean source with the module docstring elided. The page opens
with the sidebar collapsed for the room. `--papers DIR` moves the cache; a
production build refuses to run with a paper missing from it, and
`--no-papers` builds the page without the viewer instead, for quick local
builds.

A record may additionally carry a derived reflowable rendering of the same
paper (`paper.web`, a ReflowTeX bundle sealed by the archive — see
`paper-web-plan.md` in the `lax` repository). `npm run papers:fetch` also
downloads those bundles into `data/bundles/<digest>.tar` (`--bundles DIR`
moves the cache), and `site:build` then renders `paper.html` as the reflowed
paper — re-typeset as SVG at the reader's width by the vendored viewer
(`assets/site/reflowtex/`, AGPL, the source served unminified), the marked
passages exposed as `#m<n>` anchors the cards attach to
(`assets/site/manuscript-reflow.js`). Shading follows the renderer's marked
glyphs and math, excluding trailing whitespace and display spacing — while
the paper as printed keeps
its own address, `<id>/paper-pdf.html`, emitted beside every cached PDF
whether or not a reflow page stands in front of it. Every link into a
paper (the submission page's button, the "In the paper" lists) targets
`paper.html`: the reflowed text where there is one, the printed paper
otherwise; a page with both surfaces links the other from a switch above
the paper, carrying the `#m<n>` fragment across. On a screen narrower than
the site's mobile breakpoint the reflowed paper drops to one column: no
rail, and a tap on a passage opens its card in the text right under the
passage (the viewer's lax fork keeps a slot after the segment holding a
mark), closed again by its ×, its head, or the passage. The build
content-hashes every served font under the site root's `fonts/`, embeds
the protobuf blocks inline up to a ~2 MiB budget (past it they are emitted
as `<id>/paper-web/*.pb` files the viewer fetches same-origin), and gates
every bundle's recorded schema against the viewer's supported set
(`assets/site/reflowtex/supported-schemas.json`) — a mismatch drops that
page to the printed surface with a build warning, never a broken reflow
page. `--no-papers` suppresses bundles along with PDFs — one flag — so
preview builds keep today's card-list page (a preview's `paper.html`
bytes therefore differ from production's, deterministically per flag set).

## Content

- `content/landing.md` supplies the landing-page introduction.
- `content/contributing.md` generates `/contributing.html`.
- `content/about.md` generates `/about.html`, linked from the header.
  Its `{{concept-proof-flip}}` marker inserts the concept/proof flip card
  from `src/sitegen/pages/proof-flip.ts`, with hover, touch and keyboard controls.
- `content/workshop.md` supplies `/workshop/` meeting materials. The past
  invitation and preregistration form are commented out in the page template.
- Submission, concept, and proof pages come from `record.json` and
  `build-output.json` in `lax-db`.
- Submission concept lists put theorems before lemmas and other statements,
  retaining the existing order within each group and listing definitions separately.
- Submission/concept titles and annotation headings accept inline Markdown and
  TeX. Abstracts, concept/proof descriptions, and annotation sections accept
  the full Markdown grammar. KaTeX-compatible TeX can use `\(...\)` or `$...$`
  inline and `\[...\]` or `$$...$$` for display math.
- In the line-numbered Lean source, `$...$` and `$$...$$` inside comments are
  rendered as inline and display math; dollar text in Lean code and strings is
  left unchanged.
- Lean source links, on concept pages and paper cards, use Lean's resolved
  references from the submission's sealed `.ilean` files. This covers archive
  declarations, structure keys and projections, aliases, private globals and
  constructors, with type and scope information from the validated build.
  Mathlib constants and Lean core/standard-library types such as `Nat` link
  to their exact declarations in the public Mathlib documentation, including
  `abbrev` declarations. Uses of archive abbreviations link to their source
  declarations. The compressed, checksummed index in `assets/mathlib-docs/`
  is a fixed build input, loaded once and never sent to browsers; its refresh
  procedure is documented there. The documentation describes the current
  version, which may differ from the submission's Mathlib pin. Links use
  the compact hover label “mathlib ↗” or “lean ↗”.
  For declarations absent from the index, `references:fetch` verifies the
  defining module at the submission's full Mathlib commit and caches whether
  it exists; a verified module gets a pinned GitHub source link. Missing
  modules remain plain. Local variables and other external libraries stay
  plain. Declaration names at their definition sites offer
  **Download dependency cone** and **Open dependency cone in live-lean**.
  This includes named definitions, statements, instances, constructors and
  structure fields, on concept pages and paper cards. Both actions use the
  same `.lean` file, with the declaration and its recursive archive dependencies
  in source order; Lean and Mathlib remain imports. Structures and mutual
  declarations stay together, with their source notation, instances and scope context.
  Empty namespace placeholders are included only for retained `open` commands
  that can refer to otherwise omitted declarations.
  Definitions produced by custom commands are expanded into ordinary Lean
  declarations, so their elaborators do not need to initialize across file boundaries.
  Explicit Lean and standard-library imports are retained. If a custom
  `deriving` clause cannot run without its import-time registration, a checked
  fallback invokes the original handler directly for the same target types.
  This handles direct `registerDerivingHandler` initializers without replaying
  arbitrary initialization code or changing Lean's global initialization flags.
  Each export is checked against the submission's pinned Lean/Mathlib
  environment. Those pins appear in the file header; live-lean opens it in
  its hosted `mathlib-v4.33.0` project (Lean v4.33.0 with Mathlib). The submission
  may use a different Lean version or Mathlib commit. Without JavaScript,
  clicking a declaration downloads the file directly.
  If a concept or a transitive archive import contains a module initializer,
  the action menu warns that the cone may not reproduce all elaboration
  context, even though it compiles, and names the affected modules. The warning
  also appears in the declaration's accessible description, without a hover
  tooltip.
  This conservative notice uses existing command metadata; it adds no Lean
  validation pass and does not invalidate prepared cones. Unflagged cones are
  not a guarantee of semantic equivalence.
  Proved statements additionally offer **Download complete proof** and
  **Open complete proof in live-lean**. A deterministic, acyclic choice of
  archive proofs discharges every supporting Lax statement recursively.
  The browser assembles one editable Lean file only when a reader chooses
  either action. It follows the recorded proof dependencies in each
  submission’s `proofs.json`, reads the imports of the original Lean files,
  and checks each file against its captured SHA-256. It removes the concept
  axioms and gives the corresponding proved theorems their statement names
  with `alias`. The file ends with `#print axioms` for the requested statement.
  Live Lean opens the same text in `mathlib-v4.33.0`. If the proof is too
  large for a Live Lean link, readers can copy the proof and paste it into
  an empty editor. Opening Live Lean never starts a file download. A separate
  download link saves the file on request.
  For conditional proofs, **Download proof attempt** and **Open proof attempt
  in live-lean** are available on the statement menu and the individual proof
  page. The menu numbers alternative attempts separately. Each file names the
  selected attempt and lists its open assumptions. The browser follows available
  supporting proofs and stops at open premises or cycles, keeping the remaining
  premises as explicit Lean axioms. The final `#print axioms` checks the selected
  theorem itself, including when it assumes its own conclusion.
  The registry blocks browser requests for pull tokens, so `lean:prepare`
  caches the original public Lean sources by digest in `data/lean-code/sources/`
  using bounded registry requests. The static site serves those verified
  bytes in small bundles under each submission’s `sources/` directory.
  Anonymous submissions are excluded. The website never writes proof text
  to the archive database or precomputes complete proof files.
  Lax checks the submitted modules separately. The combined source is
  unverified and may need adjustments for module-specific commands,
  name resolution, tactic limits or different Mathlib versions.
  Imported archive module names link
  to their concept pages; Mathlib import names in the Lean source link to their
  module documentation. Archive namespaces in `open` commands link to their
  owning concept or declaration; standalone submission namespaces such as
  `Lax17` link to the submission page, as do displayed `lax-17` metadata labels
  on other pages. The ID beneath a submission's own title stays plain.
  Namespace navigation uses known, unambiguous destinations within the
  module's archive imports. External `open scoped` names link to their
  documented declaration when one exists (for example `SimpleGraph` or
  `ENNReal`); `BigOperators` and `Classical` link to their defining documentation
  modules. Archive namespace destinations take precedence, and unknown scopes
  stay plain. Declaration uses link to the
  beginning of the declaration's preceding comments (or its attributes and
  modifiers when there are no comments); statements retain their `s-…` anchors
  at the same comment start. Source targets align below the sticky header, with
  enough scroll space for short pages. Hover and keyboard focus use bold
  text. Generated helpers without their own source span link to the nearest
  enclosing declaration, or the module if no enclosing span exists.
- `npm run references:fetch` fills `data/references/<sha256>.ilean` from the
  existing public captures. It uses bounded HTTP ranges, checks each tar
  header and member digest, and verifies the displayed source against the
  capture manifest. It neither extracts tar paths nor compiles submissions.
  It also checks any needed Mathlib source fallbacks, storing the results
  under `data/references/mathlib-sources/`. Builds reverify cached bytes and
  validate Lean's version-5 JSON and UTF-16 ranges. Missing, stale or
  unsupported metadata fails a normal archive build
  with an explanatory error. `--references DIR` moves the cache. Both CI and
  branch deployments fetch it before building.
- Local `lax` callers without sealed captures, and explicit `--no-references`
  builds, retain conservative lexical navigation. That fallback does not
  promise complete coverage: fields, aliases and potentially shadowed names
  need compiler metadata. Normal archive and preview builds use the metadata.
- Lean variables, constants, and numeric literals show compiler-derived types on hover and keyboard
  focus. The “Show types on hover” switch beside the comment toggle remembers
  the reader's preference across pages. Turning it off closes pinned bubbles
  and leaves identifier navigation available.
  Unlinked identifiers with type bubbles use the normal pointer cursor;
  clickable identifiers retain their navigation behavior and pointer cursor.
  Clicking an unlinked identifier or inside its bubble pins the bubble until
  an outside click or Escape. Clicking the same unlinked identifier again
  closes its pinned bubble. Following a bubble link also closes it,
  including same-page jumps. Source links navigate directly as usual.
  The hovered term's own name stays plain inside its bubble; identifiers in
  its type link to known Lax or Mathlib declarations, with the usual
  “mathlib ↗” or “lean ↗” labels for external destinations. Hovering or focusing
  a link inside the type bubble opens a separate destination tooltip below
  the bubble. External source identifiers show
  that label above the identifier, clear of its type bubble.
  Destination labels disappear when the pointer leaves their identifier,
  even while the type bubble remains pinned.
  Short type names introduced by opened namespaces use the
  compiler's source references to find their archive declarations when the
  spelling has an unambiguous destination in the module.
  The type toggle sits on the right of the source controls. Keyboard users
  can pin with Space (or Enter on an unlinked identifier) and press Tab to
  enter the bubble's links.
  Built-in universes (`Type`, `Prop`, and `Sort`) link to Lean's universe
  documentation, since they have no ordinary declaration in the docs index.
  Links without prepared type information retain their compact link labels.
  Archive statement names have no type tooltip, at declarations or uses.
  Explicitly typed names omit redundant tooltips, including grouped bindings
  (`x y : t`) and declarations whose return type follows their parameters
  (`def f (x : Nat) : Nat`). Other occurrences and inferred bindings retain
  their hovers.
  Numerals use their inferred type (for example `Nat`, `Int`, or `Fin n`),
  including hexadecimal, binary, octal, decimal, and scientific notation.
  Explicit numeral annotations such as `(42 : Nat)` omit redundant bubbles.
  Infix notation shows the operator's function type, specialized to the
  operand types. Its resolved declaration links through the same archive
  source and Lean/Mathlib documentation index as ordinary identifiers.
  Multi-character operators form a single link, leaving their operands
  independently clickable.
  In dotted expressions such as `G.Adj`, a genuine receiver variable `G`
  has its own clickable type bubble beside the field's navigation link;
  the field or method also has its own type bubble at uses.
  Lean's reported ranges distinguish receivers from namespace prefixes;
  qualified constants such as `Nat.succ` remain one identifier.
  `npm run lean:prepare` elaborates concept modules and the landing
  examples with their pinned Lean and Mathlib environments, caching UTF-16
  ranges, plain type text and compiler-derived dependency metadata in
  `data/lean-code/`. Checked cone files live in `data/lean-code/cones/` and
  are published as `lax-<id>/cones/<sha256>.lean`. It omits documentation from
  compiler hovers. Source and transitive dependency changes invalidate this
  cache; corrupt entries are rebuilt. Public deployment requires complete
  metadata with `--require-lean-code`; local rendering can proceed without it.
  Cone checking reuses Lean's incremental document state and shares identical
  exports. Only successfully checked files are published; completed files are
  reused if preparation must resume.
  Browsers receive static type text and a small local interaction script,
  with no Lean server, runtime downloads, or CSP changes.
- Type preparation needs `elan` when the pinned toolchains are not installed.
  It reuses matching local `~/.lax/warm` packages when available, otherwise
  downloads pinned Mathlib sources and compiled caches into a temporary
  directory. Two compiler workers run by default (`--jobs 1` through `4`).
  CI prepares environments sequentially and removes temporary compiler
  inputs; subsequent builds with unchanged sources need only the type cache.
- Archive source links are static relative URLs; Mathlib links are restricted
  to the public Lean/Mathlib documentation and pinned `leanprover-community/mathlib4`
  source paths. They preserve syntax colours, source text and line anchors,
  work in branch previews, and
  require no browser scripts, external requests or CSP changes. Each build
  scans each concept once for its declaration inventory and caches resolved
  links; rendering walks highlighted fragments without repeated whole-source
  replacements or scanning every reference on every line.
- Records whose state is still `init` are id reservations, not submissions;
  website builds ignore them completely.
- Manifests with `anonymous: true` keep their mathematical content visible,
  but presentation surfaces replace author identities, source-repository
  links, endorser identities, citations, and references with explicit
  anonymous-review notices.
- A record with a `paper` block additionally gets `<id>/paper.html` (and
  `paper.pdf` when the papers cache holds it); concept and proof pages the
  paper marks link back to their passages.

## Environments and the epoch

A record is built in one *environment* — a Lean toolchain and the mathlib
release it pins, named by the Lean version string (`v4.33.0`) that the
record's `manifest.leanVersion` carries. One of them is the archive's
*epoch*, the environment this year's submissions are recommended to use;
only submissions in the same environment can cite each other. The site's copy
of the epoch is `EPOCH` in `src/config.ts`, edited once a year at the epoch
bump; `generateSite(submissions, outDir, epoch)` takes an override as its
third argument (an epoch id, or an options object carrying `epoch`), which is
how `lax serve` shows the epoch the installed CLI's own environment table
names rather than the pinned renderer's.

Three surfaces follow from it:

- **The off-epoch notice**, beside the draft banner on submission, concept,
  proof, and paper pages of any record outside the epoch: the environment, the
  epoch, and the one consequence — only submissions in that environment can
  cite the work. It uses the draft banner's box in a muted palette and no
  warning mark, because the record is neither wrong nor at risk. Records in
  the epoch get an `epoch` label beside the masthead's `Lean` pin instead.
- **The environment facet**, `data-env` on every listing row and the
  environment folded into the row's `data-tags`, so environments are chips in
  the existing topic strip rather than a second control. The chips appear only
  once the archive holds work in more than one environment. Listings put the
  epoch's submissions first and the other environments newest first, inside
  the existing registered/work-in-progress groups.
- **`index.json` and `environments.json`** at the site root: every rendered
  record with its state, environment, title, `supersedes`/`supersededBy`,
  concepts (id, title, type) and proof ids; and the epoch with a registered
  and draft count per environment. They exist so an agent need not clone
  `lax-database` or scrape the HTML, and `content/contributing.md` links
  both. Like every other output they are deterministic.

The generated HTML is deterministic. Math is rendered at build time with
KaTeX, highlighting with Shiki, all runtime assets are local, and the page
shell applies a strict Content Security Policy.

## Graph drawing

Archive builds prepare concept, submission and proof graphs before writing
each finished page to a staging directory. Pages are rendered and prepared
one at a time; the build does not retain the archive's generated HTML,
projections or measured drawings. PDFs are copied directly from their cache.
The previous site remains in place until the complete staging tree passes
preparation and asset packaging. Excluding a malformed record starts a fresh
staging attempt, so its partial pages cannot survive the retry.

A first-party core assigns ranks and semantic ports, orders layers,
places measured boxes, and searches bounded routing candidates. An independent
validator checks complete quantized geometry and serialized curves. Public
pages contain linked, accessible SVGs that work without JavaScript. The browser
adds inspectors, highlighting, pan/zoom, fullscreen and prepared view switches;
it downloads no graph-layout engine and performs no layout search.

Proof networks are laid out at concept-file level: one concept box and at
most one proof symbol per file, with repeated dependencies combined. The
connections summarize all available proofs, including alternatives. Hovering
or focusing a concept or its proof symbol opens a separate local diagram of
that file's individual statements, proofs and premises. The overview stays
fixed. Local statements have independent numbered nodes, allowing the layout
to order their proofs without artificial cycles through a shared concept box.
Each local drawing searches its own node orders, port orders and routes;
validated swaps reduce remaining crossings and independent components wrap
into compact rows. The diagrams are prepared and validated at build time, and
larger ones are loaded on demand. Popup windows use the available screen space
and display only the local diagram, without descriptions beneath it. Clicking inside pins a
popup; drag its heading or blank diagram space to move it, and click outside or
press Escape to close it. The header and close button stay outside the scrollable
diagram, with scrollbars only when the diagram exceeds the available space.
Two-finger scrolling pans the main graph, and trackpad pinches zoom around the
pointer. Panning stops at the enclosing bounds of the drawing on both axes.
Arrow Down enters popup links. Closing a side card restores keyboard focus
without reopening the popup. Without JavaScript the overview links to the concept pages, which
retain the complete statements and proofs.

The archive measurement host uses the site's bundled fonts and exact SVG ink
bounds, including wrapped lines. Obtain the pinned executable from
[Chrome for Testing](https://googlechromelabs.github.io/chrome-for-testing/)
and point `GRAPH_CHROME` at it. An unexpected browser version, unsupported
glyph, lost edge, invalid attachment or geometry collision stops an archive
build. The previous output is retained while preparation and staged writes run.

```sh
GRAPH_CHROME=/path/to/chrome npm run site:build
GRAPH_CHROME=/path/to/chrome npm run check
```

The default `.lax-graph-cache/` stores exact label metrics, content-addressed
geometry and separate algorithm diagnostics. Cache keys include font and style
signatures, semantic port constraints, the display projection, engine version
and selection profile. Corrupt entries are rebuilt. Cache hits and misses
produce the same published bytes; elapsed times and host information appear
only in an optional build report:

```sh
npm run site:build -- --graph-cache /tmp/lax-graphs \
  --graph-report /tmp/lax-graph-build.json
```

One measurement browser is shared for the build. Label and geometry memory
caches use LRU eviction with default accounted budgets of 8 MiB and 32 MiB;
larger entries are used only for their active page, while the disk caches
remain available to later pages. Library callers can set
`graphs.measurement.memoryCacheBytes` and `graphs.geometryCacheBytes` (zero
disables retention). Accounted bytes conservatively estimate object overhead;
they are not an exact V8 heap measurement. Memory still includes the archive
model and the largest active page, graph or paper bundle.

The CLI streams detailed graph-report rows to disk and retains counters and
identity digests in memory. The report must be outside the site directory.
Library callers requesting `graphReport` receive the full in-memory detail
arrays for compatibility; for large builds use `graphs.reportFile` instead,
or set `graphs.collectDetails: false` for a summary callback. Local previews
prepare pages with exact cached labels statically and use the isolated worker
only on pages whose new labels cannot be measured by the host.

Concept ancestry and descendant controls select at most four precomputed
states. A concept's descendant expansion is included only when it has at most
10 distinct transitive descendants; above that limit the whole expansion is
omitted before measurement and layout. On submission maps the limit applies
separately to each root concept. The roots and their complete ancestry remain
visible, and the map explains any omitted expansion. Larger alternate SVG
payloads are same-origin static files, loaded
only when selected. `--self-contained-graphs` embeds every supported state for
`file:` exports. These exports still use the site's accompanying local assets.

`npm run site:serve` and packaged `generateSite()` callers default to local
mode. If exact cached metrics are unavailable, a separately packaged helper
measures new labels in the user's browser and runs the same core in a worker.
This path requires the local HTTP preview; it does not install a browser,
fetch a layout library, or appear in archive assets. Hosts can explicitly use
`{ graphs: { mode: "archive", measurement: { provider, providerId } } }` to
supply their own exact measurement service. An epoch string remains supported
as `generateSite()`'s third argument for existing `lax serve` callers.

Algorithm methods, fixture provenance, supported work budgets and comparison
commands are in [docs/graph-layout](docs/graph-layout/README.md). The frozen
archive corpus is separate from synthetic diagnostic graphs. Optional Graphviz
and ELK comparison scripts are development tools; neither is a dependency of
the normal build or visitors' assets.

Test-created temporary sites are removed after each suite. Set
`LAX_KEEP_TEST_OUTPUT=1` when deliberately keeping them for debugging.

Historical website-only plans and migration notes from the original monorepo
are preserved under `old-logic/`. They are archival and are never rendered or
deployed.

## Automation and triggers

`.github/workflows/ci.yml` verifies pull requests and pushes, builds against
the real public archive database (fetching papers, reflow bundles and compiler
references through local caches), and uploads the rendered site as an artifact.

`.github/workflows/deploy-pages.yml` builds and deploys GitHub Pages when:

- any branch changes;
- a maintainer starts it manually;
- another system sends the `lax-db-updated` repository dispatch event;
- the hourly fallback notices database changes after a missed dispatch.

The default branch is published at the Pages root. Every other branch is
published independently below `/previews/<branch-slug>/`, with the papers'
PDFs like production, and the shareable preview directory is available at
`/previews/`. Pushing a branch updates only
its preview; deleting the branch removes it. The workflow retains the complete
published tree on the generated `gh-pages` branch so one branch cannot overwrite
another branch's preview. Every deployment (including the hourly fallback)
reconciles previews with live source branches, expires previews after 14 days,
and retains at most the five most recently updated previews. A new push
recreates an expired preview. Cleanup removes only published preview files;
it does not delete source branches, production content, or renderer archives.
A failed or empty remote branch listing stops cleanup rather than deleting
previews from an incomplete snapshot.

After a fast-forward merge, a manual deployment from the merged feature branch
can set `publish_main` to reuse that branch's compiler cache. Immediately before
publishing, the workflow verifies that its commit exactly matches the current
default branch; a mismatch fails without changing the published tree.

To trigger an immediate rebuild from an authorized external workflow:

```sh
gh api --method POST repos/lax-archive/lax-website/dispatches \
  -f event_type=lax-db-updated
```

Each deployed artifact serves the generated commit at `/deployment-version.txt`.
The workflow checks that file on the public domain. If publishing failed after
the commit reached `gh-pages`, the next build retries the same revision.

### When a rebuild goes wrong

One malformed record must not stall every later rebuild. The loader and the
generator treat each record as its own boundary: a record whose files do not
parse, or whose pages cannot be rendered, is left out with its reason named,
and the site is built from the rest. `site:build --build-report FILE` writes
the list of skipped records; the deploy workflow turns it into run
annotations and, for production, an issue titled "Website build skipped
records" (`.github/scripts/rebuild-alert.mjs`). A maintainer reviews and
closes that issue separately.

When a production rebuild fails, GitHub Actions opens "Website rebuild
failed". Each further failure adds a comment linking to the failed attempt.
The next successful production run closes the issue once it verifies the
live Pages revision. Preview builds and cancelled runs leave it open.

The build also writes `404.html` (served by Pages for any missing address —
a deleted record has no page and lands there), `robots.txt` (crawl
everything except `/previews/`, which would otherwise be indexed as a
duplicate of the site per retained branch), and `sitemap.xml` (every page of
every listed record).

## Deployment boundary

The workflow deploys to GitHub Pages. Pointing `laxarchive.org` at that
deployment is a separate DNS decision; this repository deliberately does
not change the live domain or the archive API endpoint.

## Provenance

The initial renderer, assets, tests, and content were extracted from
`lax-archive/lax` at tag `v0.1.17` (`edcb3bb`) so website work can evolve
independently from the CLI and archive server.
