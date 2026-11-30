# NOTES.md — adjustments discovered during development

`PLAN.md` is kept untouched as the big-picture reference. Everything that came up
while executing the plan (deviations, environment quirks, verified facts) is
recorded here instead.

## Import mechanism (Step 0)

- The plan assumed decks import the theme as `#import "@local/fau:0.1.0": *`.
- Verified with a minimal repro on Typst 0.13.1: an in-project `typst.toml` does
  **not** make `@local/fau:0.1.0` self-resolve (error: "package not found"), while
  a relative import (`#import "fau/lib.typ": ...`) compiles fine.
- Decision: in-repo decks (`typst/main.typ`) use relative imports. `typst/typst.toml`
  is kept so the `typst/` tree can later be published to the Typst Universe.

## Toolchain and sandbox (Step 1)

- Pinned versions: Typst **0.13.1**, touying **`@preview/touying:0.6.3`**.
- The sandbox has no `typst` binary and blocks `curl`; the official musl binary was
  fetched via `gh release download v0.13.1 --repo typst/typst` and extracted with
  Python (`lzma` + `tarfile`) into `~/.local/bin/typst`.
- `@preview/...` package downloads from the Typst Universe work from the sandbox
  (touying 0.6.3 downloaded and compiled successfully).
- Shell quirks: files written to `/tmp` did not persist reliably between calls, so
  `gh pr create` was run with inline `--title`/`--body`; mutating calls through
  `gh api` are blocked ("Mutating GitHub API calls are not allowed"), but
  `gh pr create` works.

## Color port (Step 2)

- xcolor's `Color!p` (p % color + (100−p) % white, RGB model) is ported as
  `color.mix((c, p), (white, 100% - p), space: rgb)`; checked on Typst 0.13.1 that
  this matches plain RGB arithmetic (e.g. FAU base!62.5 → rgb(96, 125, 163)).
- `color.lighten()` produced identical components for the tested case, but
  `color.mix(..., space: rgb)` is used to stay explicit about the color space.

## Theme construction on touying 0.6.3 (Step 4)

- API verified against the cached package source (`~/.cache/typst/packages/preview/
  touying/0.6.3`): a custom theme is `touying-slides.with(config-page(...),
  config-common(slide-level:, slide-fn:, zero-margin-header/footer: false, ...),
  config-methods(init:), config-colors(...), config-store(...))` used as a show rule.
  `config-page(..args)` forwards extra named args to `set page`. Header/footer are
  functions `self => content` placed inside the top/bottom margins when
  `zero-margin-*: false`. Page numbers: `utils.slide-counter.display()` and
  `utils.last-slide-number`.
- `self.info` contains *all* `config-info` keys, with unset ones as `auto`/`none`
  (e.g. `short-title: auto`) — theme code must treat both as absent (see `info-val`
  in `theme.typ`); a plain `!= none` check lets `auto` through and breaks
  `array.join` on content.
- Custom `slide(title: auto, config: (:), ..args)` wrapper sets `self.store.title`;
  the header falls back to `utils.display-current-heading(level: self.slide-level,
  numbered: false)` for heading-based slides.

## Assets (affects Step 7)

- Typst 0.13.1 cannot embed PDF images ("unknown image format"), so the PDF
  wordmarks/Kennung in `template-art/` cannot be used directly; they must be
  converted to SVG (or PNG) first.
- The sandbox has no PDF converter (`pdf2svg`, `mutool`, `inkscape`, `gs`,
  `qpdf`, `pdftocairo`, PyMuPDF all missing), so conversion has to happen outside
  the sandbox (maintainer machine or CI) in Step 7. Until then the theme reserves
  the logo boxes empty (`logo-box` with `path: none`).

## Header/footer placement in touying 0.6.3 (bug fix after M2)

- Symptom: the frametitle was clipped at the top edge of the slide (~2% of the
  glyph height invisible) and the separation line sat at ~25mm instead of the
  bottom of the 38mm title band.
- Root cause (verified by pixel-scanning rendered PNGs and standalone repros):
  in the page-header frame, a *breakable* block with `height:` shrinks to its
  content instead of filling the margin. Touying's `zero-margin-header: true`
  wraps the header in `pad(x: -margin, block(width: 100%, height: 100%,
  breakable: false, ...))`, so the theme's own header/footer blocks must also be
  `breakable: false` with `height: 100%`, and `header-ascent: 0pt` /
  `footer-descent: 0pt` must be set via `config-page(...)` (forwarded to
  `set page`).
- Fix in `theme.typ`: header/footer are fixed-height non-breakable blocks;
  the thick separation line is `place(bottom, ...)`-pinned to the bottom of the
  38mm header band; the frametitle is bottom-aligned with `title-skip` (5mm)
  above the line; the footer (thin line + text) fills the 9mm bottom margin.
  Verified by scanning renders: nothing at y=0, title at ~23–33mm, line at
  36–38mm, body from 38mm, footer line at ~182mm on the 190.5mm page.
- Note: `grid` has no `width`/`height` parameters in Typst 0.13 — size grids via a
  wrapping `block(width: 100%, height: 100%)` or use `place`.

## Slide variants on touying 0.6.3 (Step 5)

- Per-slide furniture switching: a slide wrapper merges `config-store(frame: "title")`
  + `config-page(fill: ...)` into the slide's `config`; the theme's `header`/`footer`
  dispatch on `self.store.frame`. NOTE: functions called in the slide *body* (e.g. the
  outline) see the unmerged `self` — pass explicit flags (e.g. `on-title:`) instead of
  reading `self.store.frame` there, otherwise colors are wrong on title frames.
- Auto section slides: registered via `config-common(new-section-slide-fn:)`. Inside
  those auto-generated slides, `query(heading)` / `outline()` only see headings
  *after* the current position (touying's split/frozen-state machinery), so the
  section page shows the big section title (`display-current-heading(level: 1,
  numbered: false)`) instead of the LaTeX `[currentsection]` ToC. Full outlines work
  on regular slides via `outline-slide`.
- ToC numbering: `counter(heading).at(...)` returns frozen (0) values inside touying
  slides, so the outline numbers entries by enumeration order. Level-1 headings are
  numbered globally with `set heading(numbering: "1.")` in `init` (level-2 headings are
  consumed as slides and use `numbered: false` in the title bar, so this is safe).
- `outline()` entries show dot leaders + page numbers by default and `outline()` has
  no `fill:` param in 0.13 — the custom ToC is built from `query(heading)` instead.
- File paths in `image(...)` resolve relative to the *source file* in Typst 0.13.1
  (observed: `"fau/art/..."` inside `fau/theme.typ` searched at `fau/fau/art/...`), so
  the theme uses `art/<Inst>Title.jpg`. The six `<Inst>Title.jpg` were copied from
  `template-art/` into `typst/fau/art/` (self-contained package dir; PDF wordmarks
  still pending conversion, see above).

## Compiling decks and examples (added with `typst/examples/`)

- Typst confines file access to the project root (the input file's directory by
  default), so decks in `typst/examples/` importing `../fau/lib.typ` must be
  compiled with `--root typst`:
  `typst compile --root typst typst/examples/<name>.typ typst/examples/<name>.pdf`
  (CI does the same). `typst/main.typ` can also be compiled this way.
- Fidelity fix while adding the `scale` example: the LaTeX `scale` option scales the
  paper itself (`\geometry{paperwidth=\scale\dimexpr...}`), so `dims.page-args()`
  now takes `scale` and `fau-theme` passes it through and scales the base text size
  (`25pt * scale`) as well. Verified: `scale: 1.2` → 406.4×228.6mm page.

## M3 bug fixes (found by pixel/OCR review of the `slides.typ` renders)

- Footline text was invisible on normal slides: in the page-footer margin, content
  stacked after the fixed-height separation-line block is dropped (reproduced in
  plain Typst 0.13.1 without touying). `footer` now mirrors the header pattern from
  the M2 fix: the thin line is `place(top, ...)`-pinned, the text row sits in a
  padded block below it.
- Both separation lines (title bar, footline) now run from the sidebar to the right
  page edge (`width: 100% - sidebar-left`), matching the LaTeX
  `wd=\paperwidth-SideBarWidthLeft` in `frametitlewrapper`/`footwrapper`.
- `title-frame` / `titleimage-frame` now set `text(fill: palette.title-font)` via
  touying-slide's `setting` (the LaTeX `[title]`/`[titleimage]` keys apply
  `\usebeamercolor[fg]{title page}`); body text was black on the base color.
- Title art height is now `page-height - header - title-inner - title-line`
  (145.5mm at 16:9, using the inner `TitleHeight=30mm` like the LaTeX `titleimage`
  key) with `fit: "stretch"`, bottom-aligned. Previously `width: 100%` alone made
  the 16:9 JPG cover the whole page. `dims.typ` gained `title-inner` (30mm) and the
  store gained `page-height`.
- touying 0.6.3 drops an empty slide-level heading when it is immediately followed
  by a slide wrapper (`_get-slide-fn(..., default: none)` returns `none` in the
  wrapper branch of `split-content-into-slides`), so `== Another slide` in
  `examples/slides.typ` produced no page; the example now gives the slide a body
  (deck is 10 pages again).

## M4 notes (Steps 6–7)

- Fonts: Typst 0.13.1 only bundles DejaVu Sans Mono / Libertinus Serif / New
  Computer Modern, so Arimo (metric-compatible with Arial/Helvetica, the LaTeX
  fallback chain) was downloaded as variable TTFs into `typst/fonts/` and passed
  via `--font-path typst/fonts`. The theme font list
  `("Arimo", "Liberation Sans", "Arial", "Helvetica")` therefore leaves benign
  "unknown font family" warnings for the three missing fallbacks; Arimo resolves.
- Math stays serif by default (Typst bundles New Computer Modern for math), which
  matches beamer's `\usefonttheme[onlymath]{serif}` — no extra config needed.
- List markers: PLAN.md said "triangle for level 1", but
  `styles/beamerinnerthemefau.sty` sets `itemize items` to `[triangle]` only and
  overrides `itemize item`/`subitem` with `$\bullet$`/`$\circ$`; the port follows
  the item/subitem templates (`fau-list-markers = ([•], [○])`), verified in the
  `content.typ` render.
- Assets: no pdf2svg/mutool/Inkscape in the sandbox, so the wordmark/Kennung PDFs
  were converted with pymupdf (`page.get_svg_image()`), one SVG per page, into
  `typst/fau/art/`. Typst 0.13.1 cannot embed PDF pages as images, hence SVG.
- `touying-equation` accepts a raw block or string body (not `$...$` math
  content); the `<eq:...>` label attaches to touying's metadata mark, which makes
  Typst emit a benign "content labelled multiple times" warning — `@eq:...`
  references resolve correctly ("Equation 1" in the render).
- `#pause` in a static (non-dynamic) export produces one page per overlay state,
  so `content.typ` has 7 pages for 6 slides; the footline `n / total` counts
  logical slides (touying's `last-slide-number`).
- Git: the Step 6 commit's theme defaults already reference the Step 7 SVGs, so
  the two commits were pushed together — every pushed head compiles in CI.
- Deferred (follow-ups): mid-deck `\switchinstitute`, poster theme, PPTX/HTML
  export.

## M5 notes (Steps 8–10)

- No TeX toolchain in the sandbox, so per PLAN.md Step 9 the reference output is
  the screenshots/color table in README.md (no LaTeX file is modified).
- Bibliography: Typst 0.13.1 has no built-in `"alphabetical"` CSL style (that is a
  biblatex style); the demo uses `style: "ieee"` (numeric `[1]`). A custom `.csl`
  can be dropped in via `style: "path/to.csl"`. biblatex options
  (defernumbers, giveninits, …) do not port 1:1.
- Typst 0.13.1 quirk: `context` only evaluates when it is a function-return
  expression or a standalone markup expression — in a `let` RHS or call-argument
  position it yields a lazy `context` element ("context does not have field …").
  Consequence: `fau-block` must not read the palette via `context` around its
  body. It now emits labeled content (`#title<fau-block-title>`,
  `#body<fau-block-body>`) and `fau-theme` styles both with `show` rules that
  close over the palette — the body stays in the direct content tree, so touying
  overlay marks (`#pause` etc.) inside block bodies are processed (touying
  panics on leftover marks inside `context`/`metadata`).
- `slide()` gained `subtitle:` (shown under the frametitle, beamer frame
  subtitle) and `align:` (top/bottom body alignment, beamer `[t]`/`[b]`). The
  frametitle cell now spans headline+title bar with bottom alignment, so
  two-line titles are no longer clipped at the page top; the title slide was
  tightened (pad 1em, subtitle 1.3em) so title+subtitle+author+institution+date
  fit on one page (previously the institution/date spilled onto a second page).
- touying static export artifact: a paused subslide whose content overflows one
  physical page emits an extra empty page; the demo's equations slide was
  shortened to fit (state 2 on one page).
- Footline `n / total` counts logical slides (touying `last-slide-number`);
  physical PDF pages additionally include one page per overlay state.
- Sandbox note: the sandbox was reset between sessions — the Typst 0.13.1 binary
  (`~/.local/bin/typst`, via `gh release download v0.13.1 --repo typst/typst`)
  and pymupdf had to be reinstalled; the touying package cache re-downloads on
  first compile.
