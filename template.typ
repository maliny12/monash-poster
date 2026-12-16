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
#let monash-grey-1     = rgb("#5A5A5A")
#let monash-grey-2 = rgb("#969696")
#let light-grey    = rgb("#e7e7e7")
#let monash-grey-3 = rgb("#E6E6E6") 
#let monash-black  = rgb("#000000") 
#let monash-blueberry = rgb("#121256")
#let heritage-blue = rgb("#ABF5F9")

// Font family
#let font-head = ("Helvetica Neue Condensed", "Roboto Condensed", "Arial Narrow", "Roboto", "Arial")
#let font-body = ("Helvetica Neue", "Roboto", "Arial")

// Card + Shadow ------------------------------------------------
#let px(n) = n * 0.75pt
#let gap = px(50)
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

#let soft-box(body) = block(
  width: 100%,
  fill: monash-blue.lighten(88%),
  inset: px(30),
  above: px(30),
  below: px(30),
  body,
)

#let highlight-box(body) = block(
  width: 100%,
  fill: monash-blue,
  inset: px(30),
  above: px(30),
  below: px(30),
  { set text(fill: white); body },
)

// Split content into cards ----------------------------------------
#let space-func = [ ].func() // check for linebreaks  and whitespaces
#let is-blank(c) = c.func() == space-func or c.func() == parbreak or c.func() == linebreak

// Handle markers from lua filters
// e.g poster: 'row' | 'stack' | 'width' | 'value' ..
#let marker(c) = if c.func(c) == metadata and type(c.value) == dictionary and "poster" in c.value { c.value } else {none}

#let sectionize(body, level: 1) = {
  let children = if body.has("children") { body.children } else { (body,) }
  let items = ()
  let pre = ()
  let in-card = false
  let parts = ()  
  let h1 = false
  // for the lua filter
  let card-width = auto
  let card-stack = false
  let next-width = auto
  let next-stack = false

  let m = marker(c)
  if m != none and m.poster == "width" { next-width = m.value; continue }
  if m != none and m.poster == "stack" { next-stack = true; continue }
  let is-row = m != none and m.poster == "row"


  for c in children {
    // Start a new card when it is a heading with the right level or colbreak
    let is-section = c.func() == heading and c.depth == level
    if is-section or is-row or c.func() == colbreak {
      if in-card {
        // append items to the card currently being built
        items.push((kind: "card", content: parts.join(), highlight: h1,    width: card-width, stack: card-stack))
      } else if pre.filter(x => not is-blank(x)).len() > 0 {
        // keep only non-space items and added as plain items
        items.push((kind: "plain", content: pre.join(), width: auto, stack: true))
      } 
      pre = () //reset the collectors
      parts = ()
      in-card = false
      if is-section {
        in-card = true
        parts = (c,)
        h1 = c.has("label") and str(c.label).starts-with("highlight")
        card-width = next-width
        card-stack = next-stack
        next-width = auto
        next-stack = false
      } else if is-row {
        items.push((kind: "row",))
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

// Poster --------------------------------------------------------
#let monash-poster(
  title: none, 
  kicker:none,
  authors: (),
  logo:none,
  banner:none,
  header-height: px(807),
  feature-image: none,
  feature-height: px(1050),
  feature-badge: none,
  feature-caption: none,
  references: (),
  contact: none,
  cols: 3,
  section-level: 1,
  font-size: px(38),
  doc,
) = {
  set page(
    paper: "a0",
    columns: 1,
    fill: monash-grey-3,
    margin: (x: px(150), top: px(150), bottom: px(300)),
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
        },
      )
    },
  )

  // Spacing and font
  set text(font: font-body, size: font-size, fill: black, lang: "en", region: "au")
  set par(leading: 0.72em, spacing: 0.9em, justify: false) // space between lines
  set block(spacing: px(30))

  // Headings 
  show heading.where(level: 1): set text(font: font-head, weight: "black", size: px(84), fill: monash-blue)
  show heading: set par(leading: 0.15em)
  show heading.where(level: 1): it => block(above: 0pt, below: px(30), upper(it.body))
  show heading.where(level: 2): set text(font: font-head, weight: "bold", size: px(34), fill: monash-blue, tracking: 0.04em)
  show heading.where(level: 2): it => block(above: px(36), below: px(12), upper(it.body))

  // Lists 
  set list(
    marker: move(dy: -0.12em, square(size: px(18), fill: monash-blue)),
    indent: 0pt,
    body-indent: px(24),
    spacing: px(28),
  )
  set enum(indent: 0pt, body-indent: px(20), spacing: px(24))

  //Tables and figures
  set table(
    stroke: (x, y) => (bottom: if y == 0 { px(4) + black } else { px(2) + monash-grey-2 }),
    inset: (x: px(14), y: px(18)),
    align: (x, y) => if x == 0 { left } else { right },
  )
  show table: set text(size: px(34))
  show table.cell.where(y: 0): set text(font: font-head, weight: "bold", size: px(30))
  show figure: set block(breakable: false)
  show figure.caption: it => align(left, text(size: px(28),
   fill: monash-grey-1)[
    #text(fill: black, weight: "bold")[#it.supplement #context it.counter.display(it.numbering).]
    #it.body
  ])

  // Header: full width Monash banner
  pad(x: -px(150), top: -px(150), block(
    width: 100%,
    height: header-height,
    fill: monash-blue,
    clip: true,
    below: gap, {
      if banner != none {
        place(top + left, image(banner, width: 100%, height: 100%, fit: "cover"))
      }

      pad(x: px(150), top: px(120), bottom: px(100), grid(
        columns: (1fr, px(640)),
        column-gutter: px(80),
        {
          set text(fill: white)
          // faculty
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

          if authors.len() > 0{
            let affs = ()
            for a in authors {
              for f in a.at("affiliations", default:  ()){
                if f not in affs {affs.push(f)}
              }
            }
            // List authors and their corresponding affiliations 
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

    // Feature image 
    if feature-image != none {
      shadowed(block(
        width: 100%, // full width
        height: feature-height,
        stroke: px(5) + monash-blue,
        clip: true,
        {
          place(top + left, image(feature-image, width: 100%, height: 100%, fit: "cover"))

          if feature-caption != none {
            place(bottom + left, block(
              width: 100%,
              fill: monash-black,
              inset: (x: px(40), y: px(18)),
              text(size: px(28), fill: white, feature-caption),
            ))
          }
        },
      ))
      v(gap)
    }

    // Columns body
    // split content into sections for the cards
    let items = sectionize(doc, level: section-level)
    // if it's plain text with no heading: returns the content as is
    let draw(it, height: auto) = if it.kind == "plain" {it.content} else {
      // else, draw a card around it
      card(it.content, highlight: it.highlight, height: height)
    }

    let structured = items.any(it => it.kind in ("row", "break") or it.at("stack", default: false) or it.at("width", default: auto) != auto)
    
    if not structured {
      columns(cols, gutter: gap, {
        // default layout: content flow downward and column predefined
        for it in items {
          draw(it)
          v(gap, weak: true)
        }
      })
    } else {
      // rows splited based on ---
      let rows = ()
      let cur = ()
      for it in items {
        if it.kin = "row" {
          rows.push(cur); cur = ()
        } else {
          cur.push(it)
        }  
      }
      rows.push(cur)
      rows = rows.filter(r => r.len() > 0)

      // each card starts a new column unless defiend as .stack
      let to-columns(row) = {
        let use-breaks = rows.any(it => it.kind == "break")
        let out = ()
        let col = ()
        for it in row {
          if it.kind == "break" {
            if col.len() > 0 { 
              out.push(col)
            }
            col = ()
          } else if use-breaks or col.len() == 0 or it.stack {
            // if colbreak was used, a new column will start
            col.push(it)
          } else {
            out.push(col)
            col = (it, )
          }
        }
        if col.len() > 0 {out.push(col)}
        out
      }

      // works out how wide each column should be
      let widths(columns-of-rows, total) = {
        let n = columns-of-rows.len()
        let avail = total - gap * (n -1)
        let ws = columns-of-rows.map(c => {
          let given = c.map(it => it.width).filter(w => w != auto)
          if given.len() > 0 { given.first()} else {auto}
        })

        let size(w) = if type(w) == ratio { avail * (w / 100%)} else {
          w.to-absolute()
        }
        let taken = ws.filter(w => w != auto).map(size).sum(default: 0pt)
        let free = ws.filter(w => w == auto).len()
        let each = if free > 0 { 
          calc.max(avail - taken, 0pt) / free
        } else { 0pt }

        ws.map(w => if w == auto { each } else { size(w) })
      }

      // Based on the width, draw the column
      let draw-column(col, w, h) = {
        let firsts = col.slice(0, col.len() - 1)
        let used = firsts.map(it => height-of(it, w)).sum(default: 0pt) + gap * firsts.len()
        let last-h = calc.max(height-of(col.last(), w), h - used)
        block(width: w, stack(spacing: gap, ..firsts.map(draw), draw(col.last(), height: last-h)))
      }

      context {
        let top = here().position().y
        let space = page.height - bottom-margin - top
        // put everything tgt
        layout(size => {
          let plan = rows.map(r => {
            let cs = to-columns(r)
            let ws = widths(cs, size.width)
            let h = range(cs.len()).map(i => column-height(cs.at(i), ws.at(i))).fold(0pt, calc.max)
            (cs: cs, ws: ws, h: h)
          })
          // find how much space is left at the top and bottom 
          let above = plan.slice(0, plan.len() - 1).map(r => r.h).sum(default: 0pt) + gap * (plan.len() - 1)
          let last = plan.len() - 1
          plan.at(last).h = calc.max(plan.at(last).h, space - above)

          grid(
            columns: (100%,),
            row-gutter: gap,
            ..plan.map(r => grid(
              columns: r.ws,
              column-gutter: gap,
              ..range(r.cs.len()).map(i => draw-column(r.cs.at(i), r.ws.at(i), r.h)),
            )),
          )
        })
      }



      

    }







}



#let brand-color = (:)
#let brand-color-background = (:)
#let brand-logo = (:)

#set page(
  paper: "us-letter",
  margin: (x: 1.25in, y: 1.25in),
  numbering: "1",
  columns: 1,
)

#show: doc => monash-poster(
  title: [Conference Poster Sample],
  kicker: [Department of Econometrics and Business Statistics · Numbat Hackathon 2026],
  authors: (
      ( name: [Maliny Po],
      affiliations: ([Monash University],),
    ),
      ( name: [Elio Campitelli],
      affiliations: ([Monash University],),
    ),
      ( name: [Dianne Cook],
      affiliations: ([Monash University],),
    ),
    ),
  logo: "monash-logo-white.png",
  banner: "angular-layers-blue-banner.jpg",
  feature-image: "images/residual.png",
  feature-height: 530pt,
  references: ([XYZ authors, (Year). Title. #emph[Journal], 000-000],[ABC authors, (Year). Title. #emph[Journal], 000-000],),
  contact: [xyz\@monash.edu],
   font-size: 28pt,
  doc,
)

= Data
<data>
#figure([
#box(image("images/grid.png"))
], caption: figure.caption(
position: bottom, 
[
Examples of residual plots used in the experiment.
]), 
kind: "quarto-float-fig", 
supplement: "Figure", 
)


The residual plots vary in the distribution of the predictor ($x$) and the shape of the polynomial pattern. The residual plots vary in the distribution of the predictor ($x$) and the shape of the polynomial pattern. Each plot is assigned an effect size, estimated as

$ sqrt(n) / sigma $

which measures the visibility of the pattern.

= Methods
<methods>
#figure([
#box(image("images/features.png"))
], caption: figure.caption(
position: bottom, 
[
Different features extracted from the alt-text
]), 
kind: "quarto-float-fig", 
supplement: "Figure", 
)


Each residual plot was given to the LLM in two forms: (v1) the residual plot alone and (v2) the residual plot embedded in a lineup of null plots. We used #strong[plotnarrate] to generate alt-text for each input. We analysed two-word n-grams to identify common phrases and built a feature dictionary to extract nine features, their stated strength, and negations where applicable.

#colbreak()
= Analysis
<analysis>
+ Conducted a paired comparison of features described under the two input types.
+ Fitted a mixed-effects model to assess whether the polynomial pattern was detected.

#[
#set text(size: 22pt)
$ upright("Detection")_(i j) = beta_0 + beta_1 upright("EffectSize")_(i j) + beta_2 upright("InputType")_(i j) + u_j + epsilon.alt_(i j) $

$ upright("where ") u_j tilde.op N\(0\,sigma^2\) $

]
= Results
<results>
#figure([
#box(image("images/vss_strength_comparison.png", width: 59.0%))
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
#box(image("images/poly_detection.png", width: 59.0%))
], caption: figure.caption(
position: bottom, 
[
Predicted detection probabilities from the mixed-effects model: detection \~ effect\_size + input\_type + (1 | image).
]), 
kind: "quarto-float-fig", 
supplement: "Figure", 
)


The mixed-effects model indicates that the LLM detects polynomial patterns more effectively when given both the residual plot and lineup plots. For both input types, detection improves as visual signal strength increases.

#colbreak()
= Main finding
<highlight-main>
Null plots help the LLM assess polynomial signal strength but do not prevent it from describing patterns that are not present.

= Discussion
<discussion>
- The results suggest that null plots provide a comparative context for detecting polynomial patterns.

- The strength analysis does not account for the frequency of each feature-strength category, meaning that the mean effect size for some categories may be based on only a few observations.

- Features were extracted using an n-gram dictionary, which may fail to capture paraphrases or complex negations.

#soft-box[
#strong[Take-home message.] Further work is needed to improve LLMs' ability to automatically describe plot structures.

]
= Future Directions
<future-directions>
- Provide multiple null plots and statistical explanations to help LLMs compare data plots with random patterns.
- Replace the feature dictionary with a text classifier to improve feature extraction.
- Expand the training dataset to include a wider variety of residual plots and other plot types.
