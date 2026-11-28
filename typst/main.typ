#import "fau/lib.typ": fau-version, colors
#import "@preview/touying:0.6.3": *
#import themes.simple: *

#show: simple-theme.with(aspect-ratio: "16-9")

= fau-beamer — Typst port

Scaffold deck: touying 0.6.3 with the local `fau` package (#fau-version).
Compiles with `typst compile typst/main.typ` (Typst 0.13.1).

== Color palette (FAU)

#let p = colors.palette("FAU")
#let swatch(c, name) = [#block(width: 100%, height: 1.6em, fill: c) #text(size: 8pt, name)]
#grid(
  columns: 5,
  column-gutter: 6pt,
  row-gutter: 8pt,
  swatch(p.base-color, "base-color"),
  swatch(p.base-color-a, "base-color-a"),
  swatch(p.base-color-b, "base-color-b"),
  swatch(p.base-color-c, "base-color-c"),
  swatch(p.base-color-d, "base-color-d"),
  swatch(p.base-dark-color, "base-dark-color"),
  swatch(p.base-dark-color-a, "base-dark-color-a"),
  swatch(p.base-dark-color-b, "base-dark-color-b"),
  swatch(p.base-dark-color-c, "base-dark-color-c"),
  swatch(p.base-dark-color-d, "base-dark-color-d"),
)

Institutes: #colors.institutes.keys().join(", ")

Separation line (FAU): #p.separation-line, title font: #p.title-font
