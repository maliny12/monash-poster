
// This is an example typst template (based on the default template that ships
// with Quarto). It defines a typst function named 'article' which provides
// various customization options. This function is called from the 
// 'typst-show.typ' file (which maps Pandoc metadata function arguments)
//
// If you are creating or packaging a custom typst template you will likely
// want to replace this file and 'typst-show.typ' entirely. You can find 
// documentation on creating typst templates and some examples here: 
//   - https://typst.app/docs/tutorial/making-a-template/
//   - https://github.com/typst/templates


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

// Card 
#let px(n) = n * 0.75pt
#let shadow-offset = px(24)

#let shadowed(body, shadow: monash-blueberry) = layout(size => {
  let b = block(width: size.width, body)
  let m = measure(b)
  block(width: size.width, height: m.height, above: 0pt, below: 0pt, breakable: false, {
    // draw two rects, the shadow is moved 24px to the right and down
    place(top + left, dx: shadow-offset,
      rect(width: m.width, height: m.height, fill: shadow))
    place(top + left, b)
  })
})

 