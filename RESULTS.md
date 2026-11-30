# RESULTS.md — milestone tracking

Results of executing `PLAN.md`, one section per milestone.

## M1 — Steps 0–2 (scaffold, toolchain, colors): done

- **Step 0** (commit `a9c98fd`): `typst/` scaffold created — `typst/typst.toml`
  (package `fau` 0.1.0, entrypoint `fau/lib.typ`), `typst/fau/lib.typ`,
  `typst/main.typ`, plus a `.gitignore` entry for `typst/*.pdf`.
  `typst compile typst/main.typ` produces a PDF. Import style: relative imports
  (see NOTES.md).
- **Step 1** (commit `d340e3d`): toolchain verified in the sandbox — Typst 0.13.1
  (official musl binary) compiles a minimal deck with `@preview/touying:0.6.3`.
  `typst/main.typ` is now a minimal touying deck (simple-theme, 16:9). CI workflow
  `.github/workflows/typst.yml` added: installs pinned Typst 0.13.1 and compiles
  `typst/main.typ` on push/PR touching `typst/**`.
- **Step 2** (commit `7ca2cc3`): `typst/fau/colors.typ` ports `styles/fau-colors.sty`
  and `styles/beamercolorthemefau.sty`: six institute palettes (FAU, Med, Nat, Phil,
  RW, Tech), shades A–D (62.5/37.5/25/12.5 % mixes with white), separation-line rule
  (FAU: base!62.5, all others: base-dark), title-font (white, black for Phil),
  exposed as `institutes`, `palette(institute)`, `element-colors(p)`. A palette
  swatch slide was added to `typst/main.typ`; the deck compiles cleanly.
- **Verification** (`typst query` against `colors.typ`): institute keys =
  FAU, Med, Nat, Phil, RW, Tech; FAU base = rgb(0,47,108); FAU base-a = rgb(96,125,163)
  (= base!62.5); FAU separation-line = base!62.5; Phil title-font = black;
  RW separation-line = rgb(151,27,47); Nat block-title = white on rgb(34,136,72).
  All values match the LaTeX definitions.
- Branch `typst-port` at `a5f8ab9`; draft PR #1
  (https://github.com/KneeClass03/fau-beamer/pull/1) is updated by the pushes.

## M2 — Steps 3–4 (geometry, theme skeleton): done

- **Step 3** (commit `2aedale`): `typst/fau/dims.typ` ports the geometry from
  `beamerthemefau.sty` / `beamerouterthemefau.sty` — `papers` (16:9 = 338.7×190.5mm,
  4:3 = 254×190.5mm), `base-dims` per aspect ratio (sidebar-left, header, title,
  line widths, foot, wordmark sizes, right margin), `dims(aspect-ratio, scale)`
  with length scaling for the `scale` option, `page-args()`, `margins()`.
  Verified via `typst query`: 16:9 paper = 960.09×540pt, sidebar-left = 40.82pt
  (14.4mm), title = 93.54pt (33mm), scale 1.5 on 4:3 sidebar = 45.92pt (16.2mm).
- **Step 4** (commit `016cbc7`): `typst/fau/theme.typ` implements `fau-theme` on
  touying 0.6.3 (`touying-slides.with(config-page/config-common/config-methods/
  config-colors/config-store)`): page size + margins from `dims.typ` (left margin =
  sidebar), header = headline strip + frame title bar (title left, logo space
  right, thick separation line), footer = thin line + institute·author·title left,
  date + `n / total` right (`total-foot` option), per-slide `frame: "title"`
  variant hooks (title-frame header/footer) ready for M3. Options: `institute`,
  `aspect-ratio`, `scale`, `total-foot`, `wordmark`, `wordmark-title`,
  `wordmark-left`, `second-logo`, `third-logo`; `config-info` passes through via
  `..args`. `typst/main.typ` now uses `fau-theme` (FAU, 16:9) with a palette slide.
- **Verification**: `typst compile typst/main.typ` clean; PNG renders inspected —
  title bar with slide title, thick blue separation line, thin blue line above
  footline, footer with info + page numbers, swatch grid all present, no overlaps.
  Footer logic probe: `foot-left` = "FAU · Tim Roith · The Title"; `foot-right`
  shows date + slide counter, with " / total" when `total-foot: true`.
- Known deferrals (see NOTES.md): PDF logos not embeddable on Typst 0.13.1, so logo
  slots are reserved empty for now; real assets land in Step 7.
- **Examples** (added after M2 for inspection):
  `typst/examples/` now contains minimal working examples for the ported features —
  `minimal.typ` (furniture + `total-foot` + explicit `#slide(title:)`),
  `palette.typ` (all six institute palettes), `institute-rw.typ`, `aspect-43.typ`,
  `scale.typ`, plus an `examples/README.md`. All compile via
  `typst compile --root typst ...`; CI compiles them too. Verified page sizes from
  the PDFs: 16:9 = 338.7×190.5mm, 4:3 = 254×190.5mm, `scale: 1.2` = 406.4×228.6mm;
  PNG renders inspected (title bar, separation lines, footline `n / total`, RW
  red furniture, palette swatches all correct).
- **Bug fix** (commit `4286b3b`): frametitle was clipped at the slide top (~2% of
  glyph height) and the separation line sat too high. Root cause and fix recorded
  in NOTES.md (non-breakable full-height header/footer blocks + `header-ascent:
  0pt` + touying's `zero-margin-header` cell). Re-verified by pixel-scanning
  renders of all examples: title fully visible at ~23–33mm, thick line at
  36–38mm, nothing clipped at y=0; all decks still compile.

## M3 — Step 5 (slide variants): done

- **Step 5** (commits `61a2a13`, `e9efd33`): `typst/fau/theme.typ` now provides
  `title-slide()`, automatic section pages (`new-section-slide-fn`), `outline-slide()`,
  `title-frame`, `titleimage-frame`, `plain-slide`, `blank-slide`; exported from
  `fau/lib.typ`. `main.typ` and the new `typst/examples/slides.typ` exercise all of
  them. Institute title art (JPGs) copied to `typst/fau/art/`; `title-art` option
  defaults to `art/<Institute>Title.jpg`.
- Slide mechanics: title/section/titleimage frames use `frame: "title"` in the store
  (base-color page fill, title-header variant, no footline); the title slide adds the
  title art as a page `background`. Section pages show the section title big in
  title-font color. `outline-slide` renders a beamer-style ToC: numbered sections,
  current section bold in the base/title color, all others shaded; no dot leaders or
  page numbers.
- **Verification**: all decks compile (`main.typ` + 6 examples); OCR + pixel scans of
  the rendered pages confirm: title page (blue, white title block, title art at the
  bottom), section pages (blue, big white title), outline slide (numbered entries,
  current bright, others shaded), title/titleimage frames, plain/blank slides.
- Deviations from the LaTeX behavior are recorded in NOTES.md (section pages show the
  section title instead of a `[currentsection]` ToC because `query()`/`outline()`
  inside touying's auto-generated section slides only sees later headings).
- **Bug fixes** (after pixel/OCR review of the `slides.typ` render): footline text now
  renders on normal slides (`FAU · author · short-title` left, `date  n / total`
  right), both separation lines reach the right page edge, `title-frame`/
  `titleimage-frame` text is white on the base color, the title art is bottom-aligned
  at 145.5mm height (top 45mm stays solid base color, like LaTeX `[titleimage]`), and
  the empty `== Another slide` heading yields a page again (10 pages total). Details
  in NOTES.md.

## M4 — Steps 6–7 (content elements, art): done

- **Step 6** (commit `75676bd`): content elements ported —
  `typst/fau/fonts.typ` (sans font chain + em size ladder tiny…Huge from
  `beamerfontthemefau.sty`, base 25pt × `scale`), `typst/fau/symbols.typ` (math
  helpers from `styles/symbols.sty`: `norm`, `R`, `argmin`, `ran`, …),
  `typst/fau/elements.typ` (`fau-block(title)[body]` with base-dark title bar and
  light body, empty title allowed; `fau-list-markers` = `•` / `○`). `theme.typ`
  wires them in: `set text(font: …, size: 25pt * scale)`, `set list(marker: …)`,
  link/cite/alert colored in the base color, frametitle = LARGE bold, title-slide
  title = huge bold. Arimo variable TTFs (Arial/Helvetica-metric) added under
  `typst/fonts/`; CI and examples compile with `--font-path typst/fonts`.
  New `typst/examples/content.typ` exercises all of it.
- **Step 7** (commit `893f85a`): the 20 wordmark/Kennung PDFs from `template-art/`
  converted once to SVG (pymupdf; Typst 0.13.1 cannot embed PDF pages as images)
  into `typst/fau/art/`; `wordmark` / `wordmark-title` / `wordmark-left` `auto`
  defaults now resolve to `FAUWortmarkeBlau.svg` / `FAUWortmarkeWhite.svg` /
  `<Inst>KennungWhite.svg`, and `title-art: auto` stays `art/<Inst>Title.jpg`.
- **Verification**: all 8 decks (`main.typ` + 7 examples) compile with exit 0.
  PNG renders inspected: `content.typ` shows blocks (dark title bar + light body,
  two-column grid, empty-title block), list markers `•` level 1 / `○` level 2 /
  `1.` enumerate, `#pause` hiding the second item on the first exported page,
  `#alert` + links in base color, math symbols ($norm(x)$, $x in R$, $X -> Y$),
  a figure with caption, and a `touying-equation` numbered (1) with `@eq:emc2`
  resolving to "Equation 1". `main.typ` normal slide: Arimo sans, blue Kennung
  wordmark right in the header, blue separation line, footline with all fields +
  `n / total`; `title-frame` dark with white wordmark; `titleimage-frame` with the
  title JPG at the bottom. Speaker notes use touying's built-in `#speaker-note`.
- Deviations/details in NOTES.md (list markers follow `itemize item`/`subitem` =
  bullet/circ, not the `[triangle]` items template; step 6+7 commits were pushed
  together because the step-6 theme defaults already reference the step-7 SVGs).
- Branch `typst-port` at `893f85a` (+ docs commit); draft PR #1 updated by the push.

## M5 — Steps 8–10 (demo deck, verification, docs/CI): done

- **Step 8** (commit `1d36957`): demo deck mirroring `main.tex` — `typst/main.typ`
  (title slide, Introduction with frame subtitle, outline in a title frame,
  `title-frame`/`titleimage-frame`) includes `typst/sections/01-intro-landscape.typ`
  (port of `sections/01_Intro_Landscape.tex`: example slide, blocks incl.
  3-column grid + empty title, long title, top/bottom alignment, lists,
  `item-by-item` + `#pause` overlays incl. pause inside a block, subsections,
  figure+caption, color-scheme swatches, frame-dimension/plain/blank demos,
  labeled equations with `@eq:` refs + Gauss block, citing + references slide).
  `typst/bibliography.bib` added; citations render as `[1]`/`[2]`, references
  slide via Hayagriva `bibliography(..., style: "ieee", title: none)`.
  Theme additions: `slide(subtitle:)` (rendered under the frametitle),
  `slide(align:)` for `[t]`/`[b]`; frametitle cell spans headline+title bar so
  two-line titles are not clipped; `fau-block` restructured (see NOTES.md) so
  overlays work inside blocks.
- **Step 9** (commit `76b6253`): per-institute example decks
  `typst/examples/institute-{fau,med,nat,phil,rw,tech}.typ`; all six compile
  (4 pages each). Pixel-verified: title-slide background and separation-line
  colors match the LaTeX palette values exactly for all six institutes.
  No TeX toolchain in the sandbox, so per PLAN.md the README screenshots/color
  table were used as the visual reference.
- **Step 10** (commit `81fbe7e`): README gained a "Typst (touying) port" section
  (quick start, build command, option table, parity checklist LaTeX→Typst with
  status, follow-ups). CI (`.github/workflows/typst.yml`) compiles
  `typst/main.typ` + all `typst/examples/*.typ` incl. the six institute decks on
  push/PR. Draft PR #1 body updated with summary/verification/follow-ups.
- **Verification**: `main.typ` (34 pages) + all 13 examples compile with exit 0;
  rendered pages inspected — title slide on one page with art, subtitle in
  header, outline on base color, blocks/lists/overlays/equations/citations/
  references/figures all render correctly; no LaTeX file modified, PLAN.md
  untouched.
- Branch `typst-port` at `81fbe7e` (+ docs commit); draft PR #1
  (https://github.com/KneeClass03/fau-beamer/pull/1) updated.
- Follow-ups (not v1, listed in the README parity checklist): mid-deck
  `\switchinstitute`, poster theme, `AdjustTheme`, 4:3 visual check, PPTX/HTML
  export, custom CSL for biblatex-alphabetic-style citations.
