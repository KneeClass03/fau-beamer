#import "../fau/lib.typ": fau-theme
#import "@preview/touying:0.6.3": config-info

#show: fau-theme.with(
  config-info(
    title: [RW institute theme],
    short-title: [RW],
    author: [fau-beamer],
    institution: [Rechts- und Wirtschaftswissenschaftliche Fakultät],
  ),
  institute: "RW",
)

= RW

== Red furniture

With `institute: "RW"` the accents use RW red (RGB 200,16,46) and the separation
line uses dark red (RGB 151,27,47).

Links are colored too: #link("https://www.fau.de")[fau.de].
