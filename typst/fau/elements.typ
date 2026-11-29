#import "colors.typ"
#import "fonts.typ"

#let fau-palette = state("fau-palette", colors.palette("FAU"))

#let fau-block(title, body) = context {
  let p = fau-palette.get()
  [
    #block(
      width: 100%,
      fill: p.base-dark-color,
      inset: 5pt,
      text(fill: p.title-font, weight: "bold", size: fonts.sizes.large, title),
    )
    #block(width: 100%, fill: p.base-color-d, inset: 5pt, body)
  ]
}

#let fau-list-markers = ([•], [○])
