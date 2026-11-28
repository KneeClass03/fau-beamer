#import "@preview/touying:0.6.3": (
  touying-slide,
  touying-slide-wrapper,
  touying-slides,
  config-colors,
  config-common,
  config-methods,
  config-page,
  config-store,
  components,
  utils,
)
#import "colors.typ"
#import "dims.typ"

#let slide(title: auto, config: (:), ..args) = touying-slide-wrapper(self => {
  if title != auto {
    self.store.title = title
  }
  touying-slide(self: self, config: config, ..args)
})

#let slide-title(self) = {
  if self.store.at("title", default: none) != none {
    utils.call-or-display(self, self.store.title)
  } else {
    utils.display-current-heading(
      level: self.slide-level,
      depth: self.slide-level,
      numbered: false,
    )
  }
}

#let logo-box(path, w, h) = {
  if path != none {
    image(path, fit: "contain", width: w, height: h)
  } else {
    box(width: w, height: h)
  }
}

#let logos-row(self) = {
  let d = self.store.dims
  let wm = if self.store.at("frame", default: "normal") == "title" {
    (self.store.wordmark-title, d.wordmark-title)
  } else {
    (self.store.wordmark, d.wordmark)
  }
  box(height: wm.at(1).h, {
    if self.store.at("third-logo", default: none) != none {
      logo-box(self.store.third-logo, wm.at(1).w, wm.at(1).h)
      h(d.title-skip)
    }
    if self.store.at("second-logo", default: none) != none {
      logo-box(self.store.second-logo, wm.at(1).w, wm.at(1).h)
      h(d.title-skip)
    }
    logo-box(wm.at(0), wm.at(1).w, wm.at(1).h)
  })
}

#let normal-header(self) = {
  let d = self.store.dims
  let p = self.store.palette
  block(width: 100%, height: d.header + d.title, inset: 0pt, outset: 0pt, fill: white, {
    block(width: 100%, height: d.header)
    block(width: 100%, height: d.title - d.line-thick, inset: 0pt, {
      grid(
        columns: (1fr, auto),
        column-gutter: d.title-skip,
        block(
          width: 100%,
          height: 100%,
          inset: (bottom: d.title-skip),
          align(left + bottom, text(size: 1.7em, weight: "bold", slide-title(self))),
        ),
        block(
          height: 100%,
          inset: (bottom: d.title-skip),
          align(right + bottom, logos-row(self)),
        ),
      )
    })
    block(width: 100%, height: d.line-thick, fill: p.separation-line)
  })
}

#let title-header(self) = {
  let d = self.store.dims
  let p = self.store.palette
  block(
    width: 100%,
    height: d.header-title + d.title + d.title-line,
    inset: 0pt,
    outset: 0pt,
    fill: p.base-color,
    {
      block(width: 100%, height: d.header-title)
      block(width: 100%, height: d.title + d.title-line - d.line-thick, inset: 0pt, {
        grid(
          columns: (1fr, auto),
          column-gutter: d.title-skip,
          block(
            width: 100%,
            height: 100%,
            inset: (bottom: d.title-title-skip),
            align(left + bottom, logo-box(self.store.wordmark-left, d.wordmark-left.w, d.wordmark-left.h)),
          ),
          block(
            height: 100%,
            inset: (bottom: d.title-title-skip),
            align(right + bottom, logos-row(self)),
          ),
        )
      })
      block(width: 100%, height: d.line-thick, fill: p.separation-line)
    },
  )
}

#let header(self) = {
  if self.store.at("frame", default: "normal") == "title" {
    title-header(self)
  } else {
    normal-header(self)
  }
}

#let info-val(self, key, fallback: none) = {
  let v = self.info.at(key, default: fallback)
  if v == none or v == auto {
    none
  } else {
    v
  }
}

#let date-content(self) = {
  let dt = info-val(self, "date")
  if dt == none {
    none
  } else if type(dt) == datetime {
    dt.display(self.at("datetime-format", default: "[day] [month repr:long] [year]"))
  } else {
    dt
  }
}

#let foot-left(self) = {
  let parts = ()
  for key in ("institution", "author") {
    let v = info-val(self, key)
    if v != none {
      parts.push(v)
    }
  }
  let st = info-val(self, "short-title")
  if st == none {
    st = info-val(self, "title")
  }
  if st != none {
    parts.push(st)
  }
  parts.join(h(1em))
}

#let foot-right(self) = {
  let num = context utils.slide-counter.display()
  let total = if self.store.at("total-foot", default: false) {
    context " / " + utils.last-slide-number
  } else {
    []
  }
  let dt = date-content(self)
  if dt != none {
    [#dt #h(2em) #num#total]
  } else {
    [#num#total]
  }
}

#let footer(self) = {
  if self.store.at("frame", default: "normal") == "title" {
    return none
  }
  let d = self.store.dims
  let p = self.store.palette
  block(width: 100%, height: d.foot, inset: 0pt, outset: 0pt, {
    block(width: 100%, height: d.line-thin, fill: p.separation-line)
    block(
      width: 100%,
      height: d.foot - d.line-thin,
      inset: (top: d.foot-line-skip, left: 0pt, right: 0pt, bottom: 0pt),
      text(size: .58em, components.left-and-right(foot-left(self), foot-right(self))),
    )
  })
}

#let fau-theme(
  institute: "FAU",
  aspect-ratio: "16-9",
  scale: 1.0,
  total-foot: false,
  wordmark: none,
  wordmark-title: none,
  wordmark-left: none,
  second-logo: none,
  third-logo: none,
  ..args,
  body,
) = {
  let p = colors.palette(institute)
  let d = dims.dims(aspect-ratio: aspect-ratio, scale: scale)
  show: touying-slides.with(
    config-page(
      ..dims.page-args(aspect-ratio: aspect-ratio, scale: scale),
      margin: dims.margins(d),
      header: header,
      footer: footer,
    ),
    config-common(
      slide-level: 2,
      slide-fn: slide,
      zero-margin-header: false,
      zero-margin-footer: false,
    ),
    config-methods(
      init: (self: none, body) => {
        set text(size: 25pt * scale)
        show link: set text(fill: p.base-color)
        show cite: set text(fill: p.base-color)
        show heading.where(level: 1): set text(1.4em)
        body
      },
      alert: utils.alert-with-primary-color,
    ),
    config-colors(
      primary: p.base-color,
      primary-dark: p.base-dark-color,
      neutral-darkest: black,
      neutral-lightest: white,
    ),
    config-store(
      palette: p,
      dims: d,
      total-foot: total-foot,
      wordmark: wordmark,
      wordmark-title: wordmark-title,
      wordmark-left: wordmark-left,
      second-logo: second-logo,
      third-logo: third-logo,
      frame: "normal",
    ),
    ..args,
  )
  body
}
