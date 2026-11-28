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

## M2 — Steps 3–4 (geometry, theme skeleton): pending

## M3 — Step 5 (slide variants): pending

## M4 — Steps 6–7 (content elements, art): pending

## M5 — Steps 8–10 (demo deck, verification, docs/CI): pending
