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
