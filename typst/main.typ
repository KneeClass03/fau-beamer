#import "fau/lib.typ": fau-theme, slide, colors
#import "@preview/touying:0.6.3": config-info

#show: fau-theme.with(
  config-info(
    title: [The NEW fau-beamer Template],
    subtitle: [Typst/touying port of fau-beamer],
    author: [Tim Roith],
    institution: [FAU],
    date: datetime.today().display("[day] [month repr:long] [year]"),
  ),
  institute: "FAU",
  aspect-ratio: "16-9",
  total-foot: true,
)

= Introduction

== First slide

Hello from the `fau` theme: sidebar margin, title bar with separation line, and
footline with info and page numbers.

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
