![FAU_1-ANIMATION](https://user-images.githubusercontent.com/44805883/169285233-f2065c06-0dcc-49a3-9afe-242e1f2e6e05.gif)

# :film_projector: fau-beamer

A LaTeX beamer and poster template according to the 2021 [style guide](https://www.intern.fau.de/kommunikation-und-marke/corporate-design/) of [Friedrich-Alexander-Universität Erlangen-Nürnberg](https://www.fau.de/).

The given template allows you to create LaTeX presentations and posters with the [beamer class](https://ctan.org/pkg/beamer?lang=en) in the corporate style of FAU.

## :gear: Usage and Most Important Options

To use this template you can either clone this repository or download the code. The example document should provide a basic introduction how to set up a document with this template. We are only going over the most important steps here.

Typically you would start your LaTeX document with

```LaTeX
\documentclass[<optional arguments>]{beamer}
\usepackage[<optional arguments>]{styles/beamerthemefau}
```

where the first line loads the beamer class and the second line employs the template. In the following we will explain some of the optional arguments you can pass to ```beamerthemefau```.

## :rocket: Typst (touying) port

A port of this template to [Typst](https://typst.app/) using the
[touying](https://typst.app/universe/package/touying) presentation package lives
in [`typst/`](typst/) (package `fau`, entrypoint `typst/fau/lib.typ`). It is
developed on the `typst-port` branch (see the draft PR).

Quick start:

```typst
#import "fau/lib.typ": *
#import "@preview/touying:0.6.3": config-info

#show: fau-theme.with(
  config-info(
    title: [My Talk],
    short-title: [My Talk],
    subtitle: [A subtitle],
    author: [Jane Doe],
    institution: [Friedrich-Alexander-Universität Erlangen-Nürnberg],
    date: datetime.today(),
  ),
  institute: "FAU",
  aspect-ratio: "16-9",
  total-foot: true,
)

#title-slide()

= Section

== Slide

Hello #alert[world]!
```

Build from the repository root (Typst ≥ 0.13):

```sh
typst compile --root typst --font-path typst/fonts typst/main.typ main.pdf
```

(`--font-path typst/fonts` makes the bundled Arimo font available; the theme
font chain is `("Arimo", "Liberation Sans", "Arial", "Helvetica")`.)

### Options of `fau-theme`

| Option | LaTeX equivalent | Meaning |
| --- | --- | --- |
| `institute: "FAU"` | `institute=FAU` | one of FAU, Med, Nat, Phil, RW, Tech — selects palette, `<Inst>KennungWhite`, `<Inst>Title.jpg` |
| `aspect-ratio: "16-9"` | `aspectratio=169` / `43` | `"16-9"` (338.7×190.5mm) or `"4-3"` (254×190.5mm) |
| `scale: 1.0` | `scale=1.` | scales paper, margins and base font |
| `total-foot: true` | `InsertTotalFoot` | footline shows `n / total` |
| `wordmark` / `wordmark-title` / `wordmark-left` | `WordMark` etc. | logo paths in the title bar / title frames (`auto` = bundled SVGs) |
| `second-logo` / `third-logo` | `SecondLogo` / `ThirdLogo` | extra logos in the title bar |
| `title-art: auto` | `<Inst>Title.jpg` | title-image background (`auto` = bundled `art/<Inst>Title.jpg`) |

Slide variants: `title-slide()`, automatic section pages, `outline-slide(on-title:)`,
`title-frame`, `titleimage-frame`, `plain-slide`, `blank-slide`, and
`slide(title:, subtitle:, align:)` for explicit slides (incl. top/bottom
alignment). Content elements: `fau-block(title)[body]`, itemize/enumerate
markers, overlays (`#pause`, `#uncover`, `#item-by-item`), `#alert`, colored
links/citations, `figure`, labeled equations (`@eq:...`, `touying-equation`),
`#speaker-note`, Hayagriva `bibliography`, and the math helpers from
`styles/symbols.sty` in `fau/symbols.typ` (`norm`, `R`, `argmin`, …).

Minimal working examples for all features are in [`typst/examples/`](typst/examples/)
(compiled in CI); the full demo deck mirroring `main.tex` is `typst/main.typ`
+ `typst/sections/`.

### Parity checklist (LaTeX → Typst)

| Beamer feature | LaTeX source | Typst port | Status |
| --- | --- | --- | --- |
| Institute palettes + shades A–D | `fau-colors.sty`, `beamercolorthemefau.sty` | `fau/colors.typ` | done, values verified against the table below |
| Page geometry, sidebar, scale | `beamerthemefau.sty`, `beamerouterthemefau.sty` | `fau/dims.typ` | done, page sizes verified (16:9/4:3/scale) |
| Headline/frametitle/footline | `beamerouterthemefau.sty` | `fau/theme.typ` | done, render-checked |
| Title/section/outline/`[title]`/`[titleimage]`/`plain`/`blank` frames | `main.tex`, section templates | `title-slide()` … `blank-slide` | done, render-checked |
| Fonts (Helvetica-like sans, size ladder) | `beamerfontthemefau.sty` | `fau/fonts.typ` + `typst/fonts/Arimo*.ttf` | done (Arimo as Arial-metric stand-in) |
| Blocks | `beamerinnerthemefau.sty` | `fau-block` | done, incl. overlays inside blocks |
| Itemize/enumerate markers | `itemize item`/`subitem` (`$\bullet$`/`$\circ$`) | `set list(marker: …)` | done |
| Overlays `\pause`, `<+(1)->` | beamer overlays | `#pause`, `#uncover`, `#only`, `#item-by-item` | done |
| Alerted text, link/cite colors | `\alert`, hyperref colors | `alert`, `show link`/`show cite` | done |
| Columns/minipages, figures | `columns`, `figure` | `grid`, `figure` | done |
| Labeled equations | `equation`/`align` + `\label` | `set math.equation(numbering:)` + `@eq:…` | done |
| Bibliography (biblatex) | `bibliography.bib` | Hayagriva `bibliography("bibliography.bib", style: "ieee")` | done — deviation: no bundled CSL equivalent of biblatex `alphabetic`; drop in a custom `.csl` via `style:` if needed |
| Math symbols | `styles/symbols.sty` | `fau/symbols.typ` | done |
| Wordmarks/Kennungen/title art | `template-art/*.pdf`, `*.jpg` | `typst/fau/art/*.svg` (converted), `*.jpg` | done |
| Per-institute theming | `institute=…` | `institute: "…"` | done, all six decks compiled + pixel-verified |
| `InsertTotalFoot` | option | `total-foot: true` | done |
| `\switchinstitute` mid-deck | `\switchinstitute{…}` | — | **follow-up** (per-institute decks instead) |
| Poster theme | `beamerposterthemefau.sty` | — | follow-up |
| `AdjustTheme` escape hatch | `AdjustTheme` | — | follow-up |
| 4:3 output | `aspectratio=43` | `aspect-ratio: "4-3"` | compiles; visual check pending |
| PPTX/HTML export | — | touying-exporter | follow-up |

## :fleur_de_lis: Choosing The Institute

The option ```institute``` specifies which institute template should be used. For example

```LaTeX
\usepackage[institute=FAU]{styles/beamerthemefau}
```

can be used to use the generic FAU style. The following style are available

* ```[institute=FAU]```: Generic style for FAU,

* ```[institute=Med]```: style for Medizinische Fakultät,

* ```[institute=Nat]```: style for Naturwissenschaftliche Fakultät,

* ```[institute=Phil]```: style for Philosophische Fakultät und Fachbereich Theologie,

* ```[institute=RW]```: style for Rechts- und Wirtschaftswissenschaftliche Fakultät,

* ```[institute=Tech]```: style for Technische Fakultät

This option influences

1. the color scheme,

2. the left word mark for the title page

see the sections on [colors](##Colors) and [logos](##Logos). The default option is ```[institute=FAU]```.

## 🖼️ Frames

The following image displays the appearance of a normal frame employing the fau theme.

<img width="560" alt="image" src="https://user-images.githubusercontent.com/44805883/218480751-8da708ab-cd31-459a-922e-bedec704093d.png">

Next to standard frame option of the ```beamer``` class, this theme 
additionally provides the following option.

- ```begin{frame}[title] ... \end{frame}```: This option changes the appearance of the frame to a title theme. It will change the background color the font size, the font color and the headline, as displayed below. This can be useful when you want to employ an outline in the same style as the overview at the begin of each section: 
    ```
    \begin{frame}[title]{-}
    \tableofcontents
    \end{frame}
    ```
<img width="560" alt="image" src="https://user-images.githubusercontent.com/44805883/218480308-7ba438b1-e749-4672-a890-d2bc9b4a6028.png">

- ```begin{frame}[titleimage] ... \end{frame}```: This option yields the same behavior as the option above, where additionally the title art is placed in the background, as displayed below. This can be, e.g., employed for the title page.
    ```
    \begin{frame}[t,titleimage]{-}
    \titlepage%
    \end{frame}
    ```
<img width="560" alt="image" src="https://user-images.githubusercontent.com/44805883/218480600-d4a643c6-cd2e-4066-8567-27debff4f2b9.png">
   
 
- ```begin{truplainframe}...\end{trueplainframe}```: This option yields a frame, where the sidebar, headline and footer are completely turned off. This will be implemented as a normal frame option in future versions.


## :paintbrush: Colors

The template employs the color scheme as specified by the FAU style guide. Each institute has two colors a base color and a dark base color. These colors are available via the commands ```\BaseColor``` and ```\BaseDarkColor```

| Institute | ```\BaseColor``` | RGB | ```\BaseDarkColor``` | RGB |
| --------- | ---------------- | --- | ----------------- | --- |
| FAU       | <img src="https://user-images.githubusercontent.com/44805883/169272361-71da6b14-2b6d-454c-ae73-f581dd75640b.png" width="100" height="100"> | 0,47,108 | <img src="https://user-images.githubusercontent.com/44805883/169272896-3e2e90bf-5465-4f9a-afc4-4c0f952a7ce3.png" width="100" height="100"> | 4,30,66 |
| Med       | <img src="https://user-images.githubusercontent.com/44805883/169273738-b598bb45-5538-4b3b-b5ff-b120019e71d6.png" width="100" height="100"> | 0, 163, 224 | <img src="https://user-images.githubusercontent.com/44805883/169273182-326a694e-0511-4e3c-a8d3-523b5b5a72aa.png" width="100" height="100"> | 0, 97, 160 |
| Nat       | <img src="https://user-images.githubusercontent.com/44805883/169273312-2f7d0130-1dd4-44e5-a920-497cbc8a4374.png" width="100" height="100"> | 67, 176, 42 | <img src="https://user-images.githubusercontent.com/44805883/169273381-0f8fcaed-54b1-4fb4-9c60-4b47af35af25.png" width="100" height="100"> | 34, 136, 72 |
| Phil      | <img src="https://user-images.githubusercontent.com/44805883/169273473-6008ad50-2d7f-4ada-b01f-39325940c8bd.png" width="100" height="100"> | 255, 184, 28 | <img src="https://user-images.githubusercontent.com/44805883/169273551-f059d603-75c9-49ed-91cc-610fd83a4a58.png" width="100" height="100"> | 232, 119, 34 |
| RW        | <img src="https://user-images.githubusercontent.com/44805883/169273830-aeec45b8-16f6-436e-8e3c-99b87da42d3a.png" width="100" height="100"> | 200, 16, 46 | <img src="https://user-images.githubusercontent.com/44805883/169273919-371bcf69-9e5d-4070-8e1f-ba1939979f51.png" width="100" height="100"> | 151,27,47 |
| Tech      | <img src="https://user-images.githubusercontent.com/44805883/169273976-d9cd9890-883f-4a1a-9994-b6eae1333492.png" width="100" height="100"> | 119, 159, 181 | <img src="https://user-images.githubusercontent.com/44805883/169274039-0e0f4f96-8f2d-4191-96cd-641332769acb.png" width="100" height="100"> | 65, 116, 141 |


## :copyright: Logos

The following files

* ```FAUWortmarkeBlau.pdf```
* ```FAUWortmarkeWhite.pdf```

are the same for every institute and are therefore placed directly in the ```/template-art``` folder. The files for each institute are now placed in the subfolder ```/<Institute>```, where you find


* ```<Institute>Kennung.pdf```
* ```<Institute>KennungWhite.pdf```
* ```<Institute>Title.jpg```

You can add additional logos to the title of the frames via the options

* ```SecondLogo=<path/to/image>```
* ```ThirdLogo=<path/to/image>```

## :wrench: Misc

You can use the option ```[scale=<value>]``` to scale the canvas size. 
By default the canvas dimensions are

* 338.7 mm x 238.1 mm for 16:9
* 254 mm x 190.5 mm for 4:3

## :paperclip: Questions or Remarks
If you have questions about specific features or found an error you can either write an email to the author (see below) or raise an issue here.

## :beer: Credit
This template was designed by [Tim Roith](https://timroith.github.io/) using the given style from the FAU corporate style guide 2021.

