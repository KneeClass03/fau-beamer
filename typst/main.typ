#import "fau/lib.typ": *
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

#title-slide()

= Introduction

== Welcome

This deck demonstrates the slide variants of the `fau` theme: title page,
automatic section pages, outline, title frames, and plain/blank slides.

#outline-slide(on-title: true)

== Second slide

Normal slide with title bar, separation line, and footline.

= Content

== Blocks of content

See the next slides for the frame variants.

#title-frame[
  A frame using the `title-frame` variant (base-color background, no footline).
]

#titleimage-frame[
  A frame using the `titleimage-frame` variant (title art in the background).
]

#plain-slide[
  A `plain-slide`: no header/footer furniture.
]

#blank-slide[
  A `blank-slide`: full-bleed, no furniture, no margins.
]
