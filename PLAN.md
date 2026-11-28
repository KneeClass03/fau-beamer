# Porting `fau-beamer` to Typst (touying) — Plan

Goal: re-implement the LaTeX beamer template in `styles/` as a Typst presentation
theme built on [touying](https://typst.app/universe/package/touying/), keeping the
LaTeX sources untouched and adding a parallel `typst/` tree in this repository.

Source-of-truth mapping (LaTeX → Typst):

| LaTeX source | Typst counterpart (planned) |
| --- | --- |
| `styles/fau-colors.sty`, `styles/beamercolorthemefau.sty` | `typst/fau/colors.typ` |
| `styles/beamerthemefau.sty` (options, dimensions, geometry) | `typst/fau/options.typ`, `typst/fau/dims.typ` |
| `styles/beamerouterthemefau.sty` (headline, sidebar, frametitle, footline) | `typst/fau/theme.typ` (header/footer/sidebar components) |
| `styles/beamerinnerthemefau.sty` (title/section pages, blocks, ToC, lists) | `typst/fau/slides.typ` |
| `styles/beamerfontthemefau.sty` | `typst/fau/fonts.typ` |
| `styles/symbols.sty` | `typst/fau/symbols.typ` |
| `template-art/` | `typst/fau/art/` (converted assets, see Step 7) |
| `main.tex`, `sections/` | `typst/main.typ`, `typst/sections/` |

## Step 0 — Scope, decisions, and repo layout

- Port target: slides only. The poster variant (`main-poster.tex`,
  `styles/beamerposterthemefau.sty`) is out of scope for v1.
- Framework: touying (`@preview/touying`), pinned to the 0.6.x line for the port
  (0.8.x requires Typst 0.15; revisit after v1). Requires Typst ≥ 0.12 for
  PDF-image support; pin the Typst CLI version in CI.
- The LaTeX tree stays untouched; all new code lives under `typst/`.
- `typst/fau/` is a Typst package tree (`typst/typst.toml`, name `fau`), so the
  `typst/` project can later be published to the Typst Universe; inside the repo,
  decks import it relatively (`#import "fau/lib.typ": ...`) — verified with Typst
  0.13.1 that `@local/fau:0.1.0` does not self-resolve in-project, while relative
  imports work. The demo deck `typst/main.typ` mirrors `main.tex`.
- Build/verify loop: `typst compile typst/main.typ` and `typst watch` during
  development; CI compiles all example decks on push (Step 10).

## Step 1 — Scaffold the project and verify the toolchain

- Create `typst/` with `typst.toml`, `fau/lib.typ` exporting `fau-theme`, and a
  minimal `typst/main.typ`.
- Verify `typst --version` ≥ 0.12 in the dev sandbox and CI image. Verified in the
  sandbox: Typst 0.13.1 (official musl binary) compiles a minimal touying deck with
  `@preview/touying:0.6.3` (package download from the Typst Universe works).
- Smoke test: a minimal touying deck (`#show: simple-theme.with(...)`) compiles to PDF.
- Add `.github/workflows/typst.yml` that compiles `typst/main.typ` plus one deck
  per institute on every push/PR.

## Step 2 — Port the color system (`fau-colors.sty`, `beamercolorthemefau.sty`)

- Port the six institute palettes verbatim (RGB): FAU `0,47,108` / `4,30,66`;
  Med `0,163,224` / `0,97,160`; Nat `67,176,42` / `34,136,72`;
  Phil `255,184,28` / `232,119,34`; RW `200,16,46` / `151,27,47`;
  Tech `119,159,181` / `65,116,141`.
- Shades A–D = mix with white at 62.5 / 37.5 / 25 / 12.5 % (`color.mix`); expose
  `base-color`, `base-dark-color`, `base-color-a` … `base-dark-color-d` via
  `config-store` and map to touying `config-colors(primary:, primary-dark:)`.
- `SeparationLineColor`: `base!62.5` for FAU, base-dark for all other institutes;
  `TitleFont`: white, black for Phil.
- Element colors as theme keys (not hard-coded): block title bg = base-dark,
  block body bg = base-color-d, structure/ToC fg = base-color, headline bg = white.
  Implemented as `colors.typ` (`institutes`, `palette(institute)`, `element-colors(p)`);
  values verified against `fau-colors.sty` via `typst query` (e.g. FAU base =
  rgb(0,47,108), base-a = 62.5% mix = rgb(96,125,163), RW separation = rw-dark-red,
  Phil title-font = black).

## Step 3 — Port geometry and dimensions (`beamerthemefau.sty`, `beamerouterthemefau.sty`)

- Page sizes: 16:9 = 338.7mm × 190.5mm, 4:3 = 254mm × 190.5mm (720pt × 540pt,
  per `beamerthemefau.sty` geometry; the README's 238.1mm height is outdated).
  `aspect-ratio: "16-9" | "4-3"` option → `config-page(paper: ...)`.
- `dims` dictionary per aspect ratio, ported from the option blocks in
  `beamerthemefau.sty`: sidebar-left 14.4mm (10.8mm at 4:3), header 5mm,
  title bar 33mm, thick line 2mm, thin line 0.5mm, foot 9mm, foot-line skip 3mm,
  right margin 3.5mm, wordmark 34×17mm, title wordmark 50.2×25.4mm,
  left Kennung logo 74×12mm.
- Reserve the furniture with `config-page(margin: ...)` (left = sidebar width,
  top = header + title bar, bottom = foot, right = 3.5mm) so the body area
  matches the beamer `\FrameHeight`.
- `scale` option: size all dims relative to one base text size (em-based) or wrap
  in a scaling layout; verify against a LaTeX render with `scale=1.2`.

## Step 4 — Theme skeleton: sidebar, headline, frametitle, footline (`beamerouterthemefau.sty`)

- Build a custom touying theme following the official "build your own theme"
  guide: `config-info(title/subtitle/author/date/institution)`, `config-store`
  for dims/logos/colors, `config-page(header:, footer:, margin:)`,
  `config-common(slide-level: 2)`.
- Sidebar: full-height left strip; empty/white by default
  (`\setbeamertemplate{sidebar left}{}`), filled base-color on title frames
  (`sidebar title`).
- Headline: 5mm strip at the very top (fg base-color on white).
- Frame title bar: slide title left (LARGE bold), logos right (FAU wordmark +
  optional `second-logo` / `third-logo`), thick 2mm separation line underneath
  in the separation-line color.
- Footline: thin 0.5mm line; left = short institute · author · title; right =
  date + frame number, with `/ total` when the `InsertTotalFoot` option is set;
  footline font = scriptsize.
- Title-frame variant of the title bar: white Kennung logo left, white wordmark
  right, whole bar on base-color (`frametitle title`).

## Step 5 — Slide types (`beamerinnerthemefau.sty`)

- Normal slide: `#slide` / level-2 heading; title taken from the heading.
- Title slide `#title-slide()`: base-color background with the institute title
  art image at the bottom (the `[titleimage]` look); title / subtitle / author /
  institute / date layout ported from the beamer `title page` template.
- Section slides: automatic slides at each level-1 heading via
  `config-common(new-section-slide-fn:)`, styled like `[title]` frames
  (base-color bg, white text, Kennung logo, footline off) — replaces
  `\AtBeginSection`.
- Outline slides: custom outline slide with numbered sections and subsections;
  current section highlighted in base-color, all others shaded (port of
  `section in toc shaded`); white-text variant for use inside title frames.
- Manual `[title]` and `[titleimage]` slides: one-off slide wrappers that switch
  page fill + furniture variant for a single slide.
- Plain/blank slides: furniture-free slide with full-bleed content area
  (ports `[plain]` and the custom `[blank]`).

## Step 6 — Content elements

- Blocks: `fau-block(title)[...]` with title bar (base-dark bg, title-font fg,
  bold, large) and body (base-color-d bg, ~5pt inset); must support an empty title.
- Lists: `set list(marker: ...)` — triangle for level 1, bullet / hollow circle
  for level 2 (port of `itemize items [triangle]`); equal font size on all levels.
- Overlays: touying `#pause` / `#uncover` / `#only` map beamer `\pause` and
  `<+(1)->`; speaker notes via `#speaker-note` (pdfpc replacement).
- Columns/minipages → Typst `grid`; figures with captions via `figure` + `image`;
  labeled equations via Typst math labels and `@eq:...` references.
- Alerted text in base-color (`config-methods(alert: ...)`); links and citations
  colored base-color (`show link: set text(fill: ...)`, `show cite: ...`).
- Fonts (`beamerfontthemefau.sty`): sans text approximating Helvetica at 0.92
  scale (`"Helvetica", "Liberation Sans", "Arial"` fallback chain; document the
  required fonts in the README); size ladder tiny…VERYHuge driven by the
  `font-size` option (base 11pt) and `scale`; title = huge bold, frametitle =
  LARGE bold, footline = scriptsize, ToC subsections = Large; math in serif
  (port of `\usefonttheme[onlymath]{serif}` via a serif math font, verified visually).

## Step 7 — Template art and institute assets (`template-art/`)

- Copy the JPGs (`<Inst>Title.jpg`) into `typst/fau/art/` as-is.
- Convert the PDF wordmarks and Kennung files (`FAUWortmarkeBlau/White.pdf`,
  `<Inst>Kennung[White].pdf`) to SVG once (e.g. `pdf2svg`, `mutool draw -F svg`,
  or Inkscape) for lossless vector embedding; keep the PDFs as fallback (Typst
  ≥ 0.12 can embed PDF pages as images).
- `institute` option: dictionary selecting base/dark colors, `<Inst>KennungWhite`
  (title frames), `<Inst>Title.jpg` (title page art), and the wordmark paths.
- `second-logo` / `third-logo` options for extra logos in the title bar.
- `\switchinstitute{...}` mid-deck: v1 supports the initial institute only;
  mid-deck switching via store mutation is a follow-up (the LaTeX demo uses it).

## Step 8 — Demo deck (`main.tex`, `sections/*.tex` → `typst/main.typ`, `typst/sections/`)

- Mirror `main.tex`: title page, intro slide, outline in a title frame,
  `[title]` / `[titleimage]` demo slides, then the section demos (blocks incl.
  multi-column blocks, lists, overlays, figure, labeled equations, citations,
  references slide, top/bottom alignment, plain/blank frames).
- Bibliography: reuse the existing `bibliography.bib` via Hayagriva
  (`bibliography(..., style: "alphabetical")`); footnote-style citations.
  Note: biblatex-specific options (defernumbers, giveninits, …) do not port 1:1.
- Port `styles/symbols.sty` commands (`\norm`, `\R`, `\N`, `\argmin`, …) as
  `symbols.typ` helpers on top of Typst math.

## Step 9 — Verification and parity checklist

- Build reference PDFs from the LaTeX template where a TeX toolchain is
  available; otherwise use the screenshots in `README.md`.
- Side-by-side visual comparison per slide type (title page, normal frame,
  section page, outline, blocks, footline) and per institute — compile one deck
  per institute (FAU, Med, Nat, Phil, RW, Tech).
- Maintain a checklist (README or this file): beamer feature → LaTeX source
  reference → Typst implementation → status.
- Acceptance for v1: all six institutes compile; title / normal / section /
  outline slides visually match the LaTeX output; footline shows page and total;
  overlays work; no LaTeX file is modified.

## Step 10 — Docs, CI, and delivery

- README: new "Typst (touying) port" section with a quick-start snippet and an
  option table (`institute`, `aspect-ratio`, `scale`, `font-size`, logos,
  total-foot equivalent) plus required fonts/assets.
- CI: `.github/workflows/typst.yml` installs Typst and compiles `typst/main.typ`
  and the per-institute variants on every push/PR.
- Deliver on the `typst-port` branch via a draft PR; merge after visual review.
- Follow-ups (explicitly not v1): poster theme (`beamerposterthemefau.sty`),
  `AdjustTheme` escape hatch, 4:3 verification, mid-deck institute switching,
  PPTX/HTML export via touying-exporter.

## Milestones

- **M1** (Steps 0–2): scaffold + colors + dims — theme compiles with the correct palette.
- **M2** (Steps 3–4): layout — sidebar/headline/frametitle/footline match; a normal frame is visually on par.
- **M3** (Step 5): slide variants — title, section, outline, title-image, blank.
- **M4** (Steps 6–7): content elements + template art.
- **M5** (Steps 8–10): demo deck, parity checklist, README + CI, PR review.
