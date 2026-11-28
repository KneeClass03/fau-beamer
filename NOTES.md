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
