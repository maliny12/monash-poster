// Simple numbering for non-book documents
#let equation-numbering = "(1)"
#let callout-numbering = "1"
#let subfloat-numbering(n-super, subfloat-idx) = {
  numbering("1a", n-super, subfloat-idx)
}

// Theorem configuration for theorion
// Simple numbering for non-book documents (no heading inheritance)
#let theorem-inherited-levels = 0

// Theorem numbering format (can be overridden by extensions for appendix support)
// This function returns the numbering pattern to use
#let theorem-numbering(loc) = "1.1"

// Default theorem render function
#let theorem-render(prefix: none, title: "", full-title: auto, body) = {
  if full-title != "" and full-title != auto and full-title != none {
    strong[#full-title.]
    h(0.5em)
  }
  body
}
// Some definitions presupposed by pandoc's typst output.
#let content-to-string(content) = {
  if content.has("text") {
    content.text
  } else if content.has("children") {
    content.children.map(content-to-string).join("")
  } else if content.has("body") {
    content-to-string(content.body)
  } else if content == [ ] {
    " "
  }
}

#let horizontalrule = line(start: (25%,0%), end: (75%,0%))

#let endnote(num, contents) = [
  #stack(dir: ltr, spacing: 3pt, super[#num], contents)
]

#show terms.item: it => block(breakable: false)[
  #text(weight: "bold")[#it.term]
  #block(inset: (left: 1.5em, top: -0.4em))[#it.description]
]

// Some quarto-specific definitions.

#show raw.where(block: true): set block(
    fill: luma(230),
    width: 100%,
    inset: 8pt,
    radius: 2pt
  )

#let block_with_new_content(old_block, new_content) = {
  let fields = old_block.fields()
  let _ = fields.remove("body")
  if fields.at("below", default: none) != none {
    // TODO: this is a hack because below is a "synthesized element"
    // according to the experts in the typst discord...
    fields.below = fields.below.abs
  }
  block.with(..fields)(new_content)
}

#let empty(v) = {
  if type(v) == str {
    // two dollar signs here because we're technically inside
    // a Pandoc template :grimace:
    v.matches(regex("^\\s*$")).at(0, default: none) != none
  } else if type(v) == content {
    if v.at("text", default: none) != none {
      return empty(v.text)
    }
    for child in v.at("children", default: ()) {
      if not empty(child) {
        return false
      }
    }
    return true
  }

}

// Subfloats
// This is a technique that we adapted from https://github.com/tingerrr/subpar/
#let quartosubfloatcounter = counter("quartosubfloatcounter")

#let quarto_super(
  kind: str,
  caption: none,
  label: none,
  supplement: str,
  position: none,
  subcapnumbering: "(a)",
  body,
) = {
  context {
    let figcounter = counter(figure.where(kind: kind))
    let n-super = figcounter.get().first() + 1
    set figure.caption(position: position)
    [#figure(
      kind: kind,
      supplement: supplement,
      caption: caption,
      {
        show figure.where(kind: kind): set figure(numbering: _ => {
          let subfloat-idx = quartosubfloatcounter.get().first() + 1
          subfloat-numbering(n-super, subfloat-idx)
        })
        show figure.where(kind: kind): set figure.caption(position: position)

        show figure: it => {
          let num = numbering(subcapnumbering, n-super, quartosubfloatcounter.get().first() + 1)
          show figure.caption: it => block({
            num.slice(2) // I don't understand why the numbering contains output that it really shouldn't, but this fixes it shrug?
            [ ]
            it.body
          })

          quartosubfloatcounter.step()
          it
          counter(figure.where(kind: it.kind)).update(n => n - 1)
        }

        quartosubfloatcounter.update(0)
        body
      }
    )#label]
  }
}

// callout rendering
// this is a figure show rule because callouts are crossreferenceable
#show figure: it => {
  if type(it.kind) != str {
    return it
  }
  let kind_match = it.kind.matches(regex("^quarto-callout-(.*)")).at(0, default: none)
  if kind_match == none {
    return it
  }
  let kind = kind_match.captures.at(0, default: "other")
  kind = upper(kind.first()) + kind.slice(1)
  // now we pull apart the callout and reassemble it with the crossref name and counter

  // when we cleanup pandoc's emitted code to avoid spaces this will have to change
  let old_callout = it.body.children.at(1).body.children.at(1)
  let old_title_block = old_callout.body.children.at(0)
  let children = old_title_block.body.body.children
  let old_title = if children.len() == 1 {
    children.at(0)  // no icon: title at index 0
  } else {
    children.at(1)  // with icon: title at index 1
  }

  // TODO use custom separator if available
  // Use the figure's counter display which handles chapter-based numbering
  // (when numbering is a function that includes the heading counter)
  let callout_num = it.counter.display(it.numbering)
  let new_title = if empty(old_title) {
    [#kind #callout_num]
  } else {
    [#kind #callout_num: #old_title]
  }

  let new_title_block = block_with_new_content(
    old_title_block,
    block_with_new_content(
      old_title_block.body,
      if children.len() == 1 {
        new_title  // no icon: just the title
      } else {
        children.at(0) + new_title  // with icon: preserve icon block + new title
      }))

  align(left, block_with_new_content(old_callout,
    block(below: 0pt, new_title_block) +
    old_callout.body.children.at(1)))
}

// 2023-10-09: #fa-icon("fa-info") is not working, so we'll eval "#fa-info()" instead
#let callout(body: [], title: "Callout", background_color: rgb("#dddddd"), icon: none, icon_color: black, body_background_color: white) = {
  block(
    breakable: false, 
    fill: background_color, 
    stroke: (paint: icon_color, thickness: 0.5pt, cap: "round"), 
    width: 100%, 
    radius: 2pt,
    block(
      inset: 1pt,
      width: 100%, 
      below: 0pt, 
      block(
        fill: background_color,
        width: 100%,
        inset: 8pt)[#if icon != none [#text(icon_color, weight: 900)[#icon] ]#title]) +
      if(body != []){
        block(
          inset: 1pt, 
          width: 100%, 
          block(fill: body_background_color, width: 100%, inset: 8pt, body))
      }
    )
}




// Colour palette 
#let monash-blue   = rgb("#1969AA")
#let monash-orange = rgb("#C14b14")
#let dark-grey     = rgb("#646464")
#let light-grey    = rgb("#e7e7e7")
#let monash-grey-3 = rgb("#E6E6E6") 
#let monash-black  = rgb("#000000") 
#let monash-blueberry = rgb("#121256")

// Font family
#let font-head = ("Helvetica Neue Condensed", "Roboto Condensed", "Arial Narrow", "Roboto", "Arial")
#let font-body = ("Helvetica Neue", "Roboto", "Arial")

// Card + Shadow ------------------------------------------------
#let px(n) = n * 0.75pt
#let shadow-offset = px(24)

#let shadowed(body, shadow: monash-blueberry) = layout(size => {
  let w = size.width - shadow-offset
  let b = block(width: w, body)
  let m = measure(b)
  block(width: size.width, height: m.height + shadow-offset, above: 0pt, below: 0pt, breakable: false, {
    // draw two rects, the shadow is moved 24px to the right and down
    place(top + left, dx: shadow-offset, dy: shadow-offset,
      rect(width: m.width, height: m.height, fill: shadow))
    place(top + left, b)
  })
})

#let card(body, highlight: false) = shadowed(
  block( width : 100%,
  stroke: if highlight {none} else {px(5) + monash-blue}, 
  fill: if highlight {monash-blue} else { white },
  inset: px(60),

  if highlight {
    set text(fill: white, font: font-head, weight: "bold", size: px(58))
    set par(leading: 0.3em)
    set list(marker: move(dy: -0.12em, square(size: px(18), fill: white)))
    show heading.where(level: 1): set text(fill: white, size: px(34), weight: "bold", tracking: 0.04em)
    show heading: set text(fill: white)
    body     
  } else {
    body
    },

  ),
)

// Split content into cards ----------------------------------------
#let space-func = [ ].func() // check for linebreaks  and whitespaces
#let is-blank(c) = c.func() == space-func or c.func() == parbreak or c.func() == linebreak

#let sectionize(body, level: 1) = {
  let children = if body.has("children") { body.children } else { (body,) }
  let items = ()
  let pre = ()
  let in-card = false
  let parts = ()  
  let h1 = false

  for c in children {
    // Start a new card when it is a heading with the right level or colbreak
    let is-section = c.func() == heading and c.depth == level

    if is-section or c.func() == colbreak {
      if in-card {
        // append items to the card currently being built
        items.push((kind: "card", content: parts.join(), highlight: h1))
      } else if pre.filter(x => not is-blank(x)).len() > 0 {
        // keep only non-space items and added as plain items
        items.push((kind: "plain", content: pre.join()))
      } 
      pre = () //reset the collectors
      parts = ()
      in-card = false
      if is-section {
        in-card = true
        parts = (c,)
        h1 = c.has("label") and str(c.label).starts-with("highlight")
      } else {
        items.push((kind: "break",))
      }
      
    } else if in-card {
      parts.push(c)
    } else {
      pre.push(c)
    }
  }
  // end of the card when new section comes along
  if in-card {
    items.push((kind: "card", content: parts.join(), highlight: h1))
  } else if pre.filter(x => not is-blank(x)).len() > 0 {
    items.push((kind: "plain", content: pre.join()))
  }
  items
}

// Poster

#let article(
  title: none,
  kicker: none,                 // small line above the title
  authors: (),                  // ((name: [..], affiliations: ([..], ..)), ..)
  logo: none,                   // path to the reverse (white) Monash logo
  banner: none,                 // path to the title-band backdrop image
  header-height: px(807),
  feature-image: none,          // path to the full-width feature figure
  feature-height: px(1050),
  feature-left: none,           // (label: [..], value: [..])
  feature-right: none,          // (label: [..], value: [..])
  feature-badge: none,          // (value: [..], label: [..])
  feature-caption: none,
  references: (),               // ([..], [..])
  contact: none,
  cricos: [CRICOS Provider: Monash University 00008C],
  cols: 3,
  section-level: 1,
  doc,
) = {
  // ----- page -----
  set page(
    paper: "a0",
    fill: grey3,
    margin: (x: px(150), top: px(150), bottom: px(400)),
    footer-descent: px(110),
    footer: {
      set text(size: px(28), fill: black)
      set par(leading: 0.5em)
      line(length: 100%, stroke: px(6) + monash-blue)
      v(px(24))
      let lbl(t) = text(font: font-head, weight: "bold", size: px(30), fill: monash-blue, upper(t))
      grid(
        columns: (2fr, 1fr),
        column-gutter: gap,
        if references.len() > 0 {
          lbl[References]
          linebreak()
          references.enumerate().map(((i, r)) => [#(i + 1). #r]).join(h(1.5em))
        },
        {
          if contact != none { lbl[Contact]; linebreak(); contact; linebreak() }
          if cricos != none { text(fill: grey1, cricos) }
        },
      )
    },
  )

  // ----- type -----
  set text(font: font-body, size: px(38), fill: black, lang: "en", region: "au")
  set par(leading: 0.72em, spacing: 0.9em, justify: false)
  set block(spacing: px(30))

  show heading.where(level: 1): set text(font: font-head, weight: "black", size: px(84), fill: monash-blue)
  show heading.where(level: 1): it => block(above: 0pt, below: px(30), upper(it.body))
  show heading.where(level: 2): set text(font: font-head, weight: "bold", size: px(34), fill: monash-blue, tracking: 0.04em)
  show heading.where(level: 2): it => block(above: px(36), below: px(12), upper(it.body))

  set list(
    marker: move(dy: -0.12em, square(size: px(18), fill: monash-blue)),
    indent: 0pt,
    body-indent: px(24),
    spacing: px(28),
  )
  set enum(indent: 0pt, body-indent: px(20), spacing: px(24))

  set table(
    stroke: (x, y) => (bottom: if y == 0 { px(4) + black } else { px(2) + grey2 }),
    inset: (x: px(14), y: px(18)),
    align: (x, y) => if x == 0 { left } else { right },
  )
  show table: set text(size: px(34))
  show table.cell.where(y: 0): set text(font: font-head, weight: "bold", size: px(30))

  show figure: set block(breakable: false)
  show figure.caption: it => align(left, text(size: px(28), fill: grey1)[
    #text(fill: black, weight: "bold")[#it.supplement #context it.counter.display(it.numbering).]
    #it.body
  ])

  // ----- title band (full bleed, banner behind) -----
  pad(x: -px(150), top: -px(150), block(
    width: 100%,
    height: header-height,
    fill: monash-blue,
    clip: true,
    below: gap,
    {
      if banner != none {
        place(top + left, image(banner, width: 100%, height: 100%, fit: "cover"))
      }
      pad(x: px(150), top: px(120), bottom: px(100), grid(
        columns: (1fr, px(640)),
        column-gutter: px(80),
        {
          set text(fill: white)
          if kicker != none {
            text(font: font-head, weight: "bold", size: px(40), tracking: 0.04em, fill: heritage-blue, upper(kicker))
            v(px(30))
          }
          if title != none {
            block(below: px(30), {
              set par(leading: 0.12em)
              text(font: font-head, weight: "black", size: px(164), upper(title))
            })
          }
          if authors.len() > 0 {
            let affs = ()
            for a in authors {
              for f in a.at("affiliations", default: ()) {
                if f not in affs { affs.push(f) }
              }
            }
            let names = authors.map(a => {
              let idx = a.at("affiliations", default: ()).map(f => str(affs.position(x => x == f) + 1))
              [#a.name#if idx.len() > 0 { super(idx.join(",")) }]
            }).join(", ")
            let aff-line = affs.enumerate().map(((i, f)) => [#super(str(i + 1))#f]).join(h(1em))
            let lbl(t) = text(font: font-head, weight: "bold", size: px(36), tracking: 0.04em, fill: heritage-blue, upper(t))
            set text(size: px(40))
            set par(leading: 0.5em)
            grid(
              columns: (1fr, 1fr),
              column-gutter: px(80),
              [#lbl[Authors] \ #names],
              if affs.len() > 0 { [#lbl[Affiliations] \ #aff-line] },
            )
          }
        },
        align(right + top, if logo != none {
          image(logo, height: px(220), fit: "contain")
        } else {
          rect(
            width: px(640), height: px(220),
            fill: white.transparentize(88%),
            stroke: (paint: heritage-blue, thickness: px(3), dash: "dashed"),
            align(center + horizon, text(size: px(32), fill: white)[Monash logo (reverse)]),
          )
        }),
      ))
    },
  ))

  // ----- full-width feature figure -----
  if feature-image != none {
    shadowed(block(
      width: 100%,
      height: feature-height,
      stroke: px(5) + monash-blue,
      clip: true,
      {
        place(top + left, image(feature-image, width: 100%, height: 100%, fit: "cover"))
        if feature-left != none {
          place(top + left, dx: px(150), dy: px(100), stat-card(feature-left, black))
        }
        if feature-right != none {
          place(top + right, dx: -px(150), dy: px(100), stat-card(feature-right, monash-blue))
        }
        if feature-badge != none {
          place(top + center, dy: px(455), {
            place(top + left, dx: px(16), dy: px(16), circle(radius: px(210), fill: blueberry))
            circle(
              radius: px(210),
              fill: monash-blue,
              stroke: px(12) + white,
              inset: 0pt,
              align(center + horizon, {
                set text(font: font-head, fill: white)
                set par(leading: 0.2em)
                text(size: px(130), weight: "black", feature-badge.value)
                linebreak()
                text(size: px(36), weight: "bold", tracking: 0.04em, upper(feature-badge.label))
              }),
            )
          })
        }
        if feature-caption != none {
          place(bottom + left, block(
            width: 100%,
            fill: black,
            inset: (x: px(40), y: px(18)),
            text(size: px(28), fill: white, feature-caption),
          ))
        }
      },
    ))
    v(gap)
  }

  // ----- body: cards in columns -----
  columns(cols, gutter: gap, {
    for it in sectionize(doc, level: section-level) {
      if it.kind == "break" {
        colbreak()
      } else if it.kind == "plain" {
        it.content
        v(gap, weak: true)
      } else {
        card(it.content, highlight: it.highlight)
        v(gap, weak: true)
      }
    }
  })
}


#set text(font: ("Arial", "Liberation Sans"))
#let brand-color = (:)
#let brand-color-background = (:)
#let brand-logo = (:)

#set page(
  paper: "us-letter",
  margin: (x: 1.25in, y: 1.25in),
  numbering: "1",
  columns: 1,
)


// Typst custom formats typically consist of a 'typst-template.typ' (which is
// the source code for a typst template) and a 'typst-show.typ' which calls the
// template's function (forwarding Pandoc metadata values as required)
//
// This is an example 'typst-show.typ' file (based on the default template  
// that ships with Quarto). It calls the typst function named 'article' which 
// is defined in the 'typst-template.typ' file. 
//
// If you are creating or packaging a custom typst template you will likely
// want to replace this file and 'typst-template.typ' entirely. You can find
// documentation on creating typst templates here and some examples here:
//   - https://typst.app/docs/tutorial/making-a-template/
//   - https://github.com/typst/templates
#show: doc => article(
  title: [Conference Poster Sample],
  authors: (
    ( name: [Maliny Po],
      affiliation: [Department of Econometrics and Business Statistics, Monash University],
      email: [] ),
    ( name: [Elio Campble],
      affiliation: [Monash University],
      email: [] ),
    ),
  pagenumbering: "1",
  toc_title: [Table of contents],
  toc_depth: 3,
  cols: 1,
  doc,
)

#let __box(b, height, fit: false) = {
  let s = b.style
  let bw = s.border-width
  let stroke = if bw == 0pt { none } else { bw + s.border-color }
  let cells = ()
  if b.title != none {
    cells.push(grid.cell(fill: s.title-background, inset: s.title-padding)[
      #set text(fill: s.title-color, size: s.title-font-size, weight: s.title-weight)
      #b.title
    ])
  }
  cells.push(grid.cell(inset: s.padding, align: s.align)[
    #set text(fill: s.color, size: s.font-size)
    #b.body
  ])
  let rows = if fit { () } else if b.title == none { (1fr,) } else { (auto, 1fr) }
  block(width: 100%, height: height, fill: s.background, stroke: stroke,
        radius: s.border-radius, clip: true, breakable: false, inset: 0pt,
        grid(columns: (1fr,), rows: rows, ..cells))
}

// widths: none (free), ratio (share of available), or absolute length
#let __widths(children, total, g) = {
  let n = children.len()
  let avail = total - g * (n - 1)
  let taken = 0pt
  let free = 0
  for c in children {
    if c.width == none { free += 1 }
    else if type(c.width) == ratio { taken += avail * (c.width / 100%) }
    else { taken += c.width.to-absolute() }
  }
  let each = if free > 0 { calc.max(avail - taken, 0pt) / free } else { 0pt }
  children.map(c => if c.width == none { each } else if type(c.width) == ratio { avail * (c.width / 100%) } else { c.width.to-absolute() })
}

// vertical shares: given ratio, otherwise equal split of the remainder
#let __shares(children) = {
  let spec = children.map(c => c.share).filter(r => r != none).sum(default: 0.0)
  let free = children.filter(c => c.share == none).len()
  let rest = if free > 0 { calc.max(1.0 - spec, 0.0) / free } else { 0.0 }
  children.map(c => if c.share == none { rest } else { c.share })
}

// height a node needs at width w so that every box fits its share
#let __need(n, w) = {
  if n.kind == "box" {
    measure(box(width: w, __box(n, auto, fit: true))).height
  } else if n.kind == "h" {
    let ws = __widths(n.children, w, n.gutter.to-absolute())
    range(n.children.len()).map(i => __need(n.children.at(i), ws.at(i))).fold(0pt, calc.max)
  } else {
    let g = n.gutter.to-absolute()
    let sh = __shares(n.children)
    let gaps = g * (n.children.len() - 1)
    let m = range(n.children.len()).map(i => if sh.at(i) > 0 { __need(n.children.at(i), w) / sh.at(i) } else { 0pt }).fold(0pt, calc.max)
    m + gaps
  }
}

#let __render(n, w, h) = {
  if n.kind == "box" {
    __box(n, h)
  } else if n.kind == "h" {
    let g = n.gutter.to-absolute()
    let ws = __widths(n.children, w, g)
    grid(columns: ws, column-gutter: g,
      ..range(n.children.len()).map(i => __render(n.children.at(i), ws.at(i), h)))
  } else {
    let g = n.gutter.to-absolute()
    let sh = __shares(n.children)
    let gaps = g * (n.children.len() - 1)
    stack(dir: ttb, spacing: g,
      ..range(n.children.len()).map(i => __render(n.children.at(i), w, sh.at(i) * (h - gaps))))
  }
}

#let __layout(root, height: auto) = layout(size => context {
  let w = size.width
  let h = if height == auto { __need(root, w) } else if type(height) == ratio { size.height * (height / 100%) } else { height.to-absolute() }
  __render(root, w, h)
})
#__layout(
(kind: "h", width: none, share: none, gutter: 0.5cm, children: (
(kind: "box", width: 100%, share: none, style: (padding: 0.8em, border-color: monash-blue, border-radius: 5pt, color: monash-black, font-size: 1em, title-background: monash-blue, border-width: 0pt, background: white, title-color: white, title-font-size: 1.3em, title-padding: 0.5em, align: top + left, title-weight: "bold"), title: none, body: [
#box(image("images/residual.png"))

]),
)),
height: auto)
#__layout(
(kind: "h", width: none, share: none, gutter: 0.5cm, children: (
(kind: "box", width: none, share: none, style: (padding: 0.8em, border-color: monash-blue, border-radius: 5pt, color: monash-black, font-size: 1em, title-background: monash-blue, border-width: 3pt, background: white, title-color: white, title-font-size: 1.3em, title-padding: 0.5em, align: top + left, title-weight: "bold"), title: [
Data
], body: [
#figure([
#box(image("images/grid.png", width: 100.0%))
], caption: figure.caption(
position: bottom, 
[
Examples of residual plots used in the experiment.
]), 
kind: "quarto-float-fig", 
supplement: "Figure", 
)


The residual plots vary in the distribution of the predictor ($x$) and the shape of the polynomial pattern. Each plot is assigned an effect size, estimated as $sqrt(n) / sigma$, which measures the visibility of the pattern.

]),
(kind: "box", width: none, share: none, style: (padding: 0.8em, border-color: monash-blue, border-radius: 5pt, color: monash-black, font-size: 1em, title-background: monash-blue, border-width: 3pt, background: white, title-color: white, title-font-size: 1.3em, title-padding: 0.5em, align: top + left, title-weight: "bold"), title: [
Methods
], body: [
#figure([
#box(image("images/features.png", width: 100.0%))
], caption: figure.caption(
position: bottom, 
[
Different features extracted from the alt-text
]), 
kind: "quarto-float-fig", 
supplement: "Figure", 
)


Each residual plot was given to the LLM in two forms: (v1) the residual plot alone and (v2) the residual plot embedded in a lineup of null plots. We used #strong[plotnarrate] to generate alt-text for each input. We analysed two-word n-grams to identify common phrases and built a feature dictionary to extract nine features, their stated strength, and negations where applicable.

]),
)),
height: auto)
#__layout(
(kind: "h", width: none, share: none, gutter: 0.5cm, children: (
(kind: "box", width: none, share: none, style: (padding: 0.8em, border-color: monash-blue, border-radius: 5pt, color: monash-black, font-size: 1em, title-background: monash-blue, border-width: 3pt, background: white, title-color: white, title-font-size: 1.3em, title-padding: 0.5em, align: top + left, title-weight: "bold"), title: [
Analysis
], body: [
+ Conducted a paired comparison of features described under the two input types.
+ Fitted a mixed-effects model to assess whether the polynomial pattern was detected.

#[
#set text(size: 9pt)
$ upright("Detection")_(i j) = beta_0 + beta_1 upright("EffectSize")_(i j) + beta_2 upright("InputType")_(i j) + u_j + epsilon.alt_(i j) $

$ upright("where ") u_j tilde.op N\(0\,sigma^2\) $

]
== Results
<results>
#figure([
#box(image("images/vss_strength_comparison.png"))
], caption: figure.caption(
position: bottom, 
[
Visual signal strength by feature and input type.
]), 
kind: "quarto-float-fig", 
supplement: "Figure", 
)


With residual plots alone, the LLM identifies polynomial patterns only at strong signal levels. With both residual and lineup plots, it identifies patterns across weak, moderate, and strong signal levels. For other features, the stated strength shows little relationship with effect size. The LLM sometimes describes randomness despite large effect sizes or reports heteroscedasticity when it is absent, suggesting that it identifies patterns that are not present.

#figure([
#box(image("images/poly_detection.png"))
], caption: figure.caption(
position: bottom, 
[
Predicted detection probabilities from the mixed-effects model: detection \~ effect\_size + input\_type + (1 | image).
]), 
kind: "quarto-float-fig", 
supplement: "Figure", 
)


]),
)),
height: auto)
#__layout(
(kind: "h", width: none, share: none, gutter: 0.5cm, children: (
(kind: "box", width: none, share: none, style: (padding: 0.8em, border-color: monash-blue, border-radius: 5pt, color: monash-black, font-size: 1em, title-background: monash-blue, border-width: 3pt, background: white, title-color: white, title-font-size: 1.3em, title-padding: 0.5em, align: top + left, title-weight: "bold"), title: none, body: [
The mixed-effects model indicates that the LLM detects polynomial patterns more effectively when given both the residual plot and lineup plots. For both input types, detection improves as visual signal strength increases.

#block[
#strong[Main finding:] Null plots help the LLM assess polynomial signal strength but do not prevent it from describing patterns that are not present.

]
]),
(kind: "box", width: none, share: none, style: (padding: 0.8em, border-color: monash-blue, border-radius: 5pt, color: monash-black, font-size: 1em, title-background: monash-blue, border-width: 3pt, background: white, title-color: white, title-font-size: 1.3em, title-padding: 0.5em, align: top + left, title-weight: "bold"), title: [
Discussion
], body: [
- The results suggest that null plots provide a comparative context for detecting polynomial patterns.

- The strength analysis does not account for the frequency of each feature-strength category, meaning that the mean effect size for some categories may be based on only a few observations.

- Features were extracted using an n-gram dictionary, which may fail to capture paraphrases or complex negations.

#block[
#strong[Take-home message.] Further work is needed to improve LLMs' ability to automatically describe plot structures.

]
]),
(kind: "box", width: none, share: none, style: (padding: 0.8em, border-color: monash-blue, border-radius: 5pt, color: monash-black, font-size: 1em, title-background: monash-blue, border-width: 3pt, background: white, title-color: white, title-font-size: 1.3em, title-padding: 0.5em, align: top + left, title-weight: "bold"), title: [
Future Directions
], body: [
- Provide multiple null plots and statistical explanations to help LLMs compare data plots with random patterns.
- Replace the feature dictionary with a text classifier to improve feature extraction.
- Expand the training dataset to include a wider variety of residual plots and other plot types.

]),
)),
height: auto)



