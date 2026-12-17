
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

// Icon
#let icon-svgs = (
  mail: "<rect x='2.5' y='5' width='19' height='14' rx='2'/><polyline points='3,7 12,13 21,7'/>",
  globe: "<circle cx='12' cy='12' r='9.5'/><ellipse cx='12' cy='12' rx='4' ry='9.5'/><line x1='2.5' y1='12' x2='21.5' y2='12'/>",
  lightbulb: "<path d='M8.5 15.5 C6.5 14 5.5 12 5.5 10 A6.5 6.5 0 0 1 18.5 10 C18.5 12 17.5 14 15.5 15.5 V17.5 H8.5 Z'/><line x1='9.5' y1='21' x2='14.5' y2='21'/>",
  info: "<circle cx='12' cy='12' r='9.5'/><line x1='12' y1='11' x2='12' y2='17'/><line x1='12' y1='7.5' x2='12' y2='7.6'/>",
  alert: "<path d='M12 3 L22 20 H2 Z'/><line x1='12' y1='9.5' x2='12' y2='14'/><line x1='12' y1='17' x2='12' y2='17.1'/>",
)

#let icon(name, fill: monash-blue, size: 1em) = {
  let shapes = icon-svgs.at(name, default: none)
  if shapes == none { return }
  let svg = "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + fill.to-hex() + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>" + shapes + "</svg>"
  box(baseline: 0.15em, image(bytes(svg), format: "svg", height: size))
}

// Card + Shadow ------------------------------------------------
#let px(n) = n * 0.75pt
#let gap = px(50)
#let shadow-offset = px(24)
#let bottom-margin = px(300)

#let shadowed(body, shadow: monash-grey-1, height: auto, radius: 0pt) = layout(size => {
  let w = size.width - shadow-offset
  let b = block(width: w, height: if height == auto { auto } else { height - shadow-offset }, body)
  let m = measure(b)
  block(width: size.width, height: m.height + shadow-offset, above: 0pt, below: 0pt, breakable: false, {
    // draw two rects, the shadow is moved 24px to the right and down
    place(top + left, dx: shadow-offset, dy: shadow-offset,
      rect(width: m.width, height: m.height, fill: shadow, radius: radius))
    place(top + left, b)
  })
})

#let card(body, highlight: false, height: auto, radius: 0pt) = shadowed(
  height: height,
  radius: radius,
  block( width : 100%,
  radius: radius,
  height: if height == auto { auto } else { 100% },
  stroke: if highlight {none} else {px(5) + monash-blue}, 
  fill: if highlight {monash-blue} else { white },
  inset: px(60),

  if highlight {
    set text(fill: white, font: font-head, weight: "bold", size: px(58))
    set par(leading: 0.3em)
    set list(marker: move(dy: 0.24em, square(size: 0.4em, fill: white)))
    show heading.where(level: 1): set text(fill: white, size: px(34), weight: "bold", tracking: 0.04em)
    show heading: set text(fill: white)
    body     
  } else {
    body
    },

  ),
)

#let boxed(body, fill: white, ink: black, icon-name: none) = block(
  width: 100%,
  fill: fill,
  inset: px(30),
  above: px(30),
  below: px(30),
  {
    set text(fill: ink)
    if icon-name == none { body } else {
      grid(
        columns: (auto, 1fr),
        column-gutter: px(24),
        move(dy: -(1.4em - 0.7em) / 2, icon(icon-name, fill: ink, size: 1.4em)),
        body,
      )
    }
  },
)


#let soft-box(icon: none, body) = boxed(body, fill: monash-blue.lighten(88%), ink: black, icon-name: icon)
#let highlight-box(icon: none, body) = boxed(body, fill: monash-blue, ink: white, icon-name: icon)

// Split content into cards ----------------------------------------
#let space-func = [ ].func() // check for linebreaks  and whitespaces
#let is-blank(c) = c.func() == space-func or c.func() == parbreak or c.func() == linebreak

// Handle markers from lua filters
// e.g poster: 'row' | 'stack' | 'width' | 'value' ..
#let marker(c) = if c.func() == metadata and type(c.value) == dictionary and "poster" in c.value { c.value } else {none}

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

  for c in children {
    // Start a new card when it is a heading with the right level or colbreak
    let m = marker(c)
    if m != none and m.poster == "width" { next-width = m.value; continue }
    if m != none and m.poster == "stack" { next-stack = true; continue }
    let is-row = m != none and m.poster == "row"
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
    items.push((kind: "card", content: parts.join(), highlight: h1, width: card-width, stack: card-stack))
  } else if pre.filter(x => not is-blank(x)).len() > 0 {
    items.push((kind: "plain", content: pre.join(), width: auto, stack: true))
  }
  items
}

// Poster --------------------------------------------------------
#let poster(
  title: none, 
  kicker:none,
  authors: (),
  logo:none,
  banner:none,
  header-height: px(700),
  feature-image: none,
  feature-height: px(1050),
  feature-caption: none,
  references: (),
  contact: none,
  cols: 3,
  title-size: px(120),
  card-gap: auto,
  section-level: 1,
  font-size: px(38),
  card-radius: 20, 
  doc,
) = {
  set page(
    paper: "a0",
    columns: 1,
    fill: monash-grey-3,
    margin: (x: px(150), top: px(150), bottom: bottom-margin),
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
          if contact != none {
            lbl[Contact]
            linebreak()
            let lines = if type(contact) == array { contact } else { ((icon: "mail", text: contact),) }
            for c in lines {
              if c.icon != "" and c.icon != none { icon(c.icon, fill: monash-blue, size: 1.1em); h(0.4em) }
              c.text
              linebreak()
            }
          }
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
  show heading.where(level: 1): it => block(above: 0pt, below: px(60), upper(it.body))
  show heading.where(level: 2): set text(font: font-head, weight: "bold", size: px(34), fill: monash-blue, tracking: 0.04em)
  show heading.where(level: 2): it => block(above: px(36), below: px(24), upper(it.body))

  // Lists 
  set list(
    marker: move(dy: 0.24em, square(size: 0.4em, fill: monash-blue)),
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

      if logo != none {
        place(top + right, dx: -px(100), image(logo, height: 100%))
      }

      context { 
        // room for title: logo width + 100px inset + 80px gap - 150px content margin
        let logo-room = if logo != none {
            measure(image(logo, height: header-height)).width + px(100) + px(80) - px(150)
          } else { 0pt }

        pad(x: px(150), top: px(120), bottom: px(90), grid(
          columns: (1fr, calc.max(logo-room, 0pt)),
          column-gutter: px(80),
          {
            set text(fill: white)
            // faculty
            if kicker != none {
              text(font: font-head, weight: "bold", size: px(40), tracking: 0.04em, fill: heritage-blue, upper(kicker))
              v(px(30))
            }

            if title != none {
              let size = if type(title-size) in (int, float) { px(title-size) } else { title-size }
              block(below: px(30), {
                set par(leading: 0.12em)
                text(font: font-head, weight: "black", size: size, upper(title))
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
              let numbered = affs.len() > 1
              let names = authors.map(a => {
                let idx = a.at("affiliations", default: ()).map(f => str(affs.position(x => x == f) + 1))
                [#a.name#if numbered and idx.len() > 0 { super(typographic: false, size: 0.8em, idx.join(",")) }]
              }).join(", ")

              let aff-line = if numbered {
                affs.enumerate().map(((i, f)) => [#super(typographic: false, size: 0.8em, str(i + 1))#f]).join(h(1em))
              } else {
                affs.first()
              }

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
          if logo == none {
            align(right + top, rect(
              width: px(640), height: px(220),
              fill: white.transparentize(88%),
              stroke: (paint: heritage-blue, thickness: px(3), dash: "dashed"),
              align(center + horizon, text(size: px(32), fill: white)[Monash logo (reverse)]),
            ))
          },
        ))                          
      }}                           
    ))   

    let radius = if type(card-radius) in (int, float) { px(card-radius) } else { card-radius }

    // Feature image 
    if feature-image != none {
      shadowed(radius:radius, block(
        radius: radius, 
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

    let gap = if card-gap == auto { gap } else if type(card-gap) in (int, float) { px(card-gap) } else { card-gap }


    // Columns body
    // split content into sections for the cards
    let items = sectionize(doc, level: section-level)
    // if it's plain text with no heading: returns the content as is
    let draw(it, height: auto) = if it.kind == "plain" {it.content} else {
      // else, draw a card around it
      card(it.content, highlight: it.highlight, height: height, radius: radius)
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
        if it.kind == "row" {
          rows.push(cur); cur = ()
        } else {
          cur.push(it)
        }  
      }
      rows.push(cur)
      rows = rows.filter(r => r.len() > 0)

      // each card starts a new column unless defiend as .stack
      let to-columns(row) = {
        let use-breaks = row.any(it => it.kind == "break")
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

      let height-of(it, w) = measure(block(width: w, draw(it))).height
      let column-height(col, w) = col.map(it => height-of(it, w)).sum(default: 0pt) + gap * (col.len() - 1)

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



