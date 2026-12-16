# Monash Poster for Quarto Documents

This extension renders a Quarto document as an A0, Monash-branded poster using Typst and Lua. It features a white Monash M logo, a feature image, and cards (generated from level 1 headings) to visually separate content.

[![](images/snapshot.jpg)](https://github.com/maliny12/monash-poster/blob/main/template.pdf)

## Quick Start

1. Place the extension folder in your project's `_extensions/` directory.
2. Create your poster using a QMD file and set the format to `monash-poster-typst`.

```yaml
---
title: "A very important research"
kicker: "Department of Econometrics and Business Statistics · Numbat Hackathon 2026"
format: monash-poster-typst
authors:
  - name: Jane Doe
    affiliations: ["Department of Econometrics and Business Statistics, Monash University"]
  - name: John Citizen
    affiliations: ["Department of Econometrics and Business Statistics, Monash University", "CSIRO"]
logo: monash-m.png
contact: jane.doe@monash.edu
---
```

```markdown
# Background

Why the question matters.

# Methods

What we did.

# Key findings {#highlight-findings}

- The one result people should remember
```

3. Render the poster:

```bash
quarto render poster.qmd
```

## Poster Options

You can customise the poster by specifying the following options in the YAML header.

| Option | Default | Description |
| --- | --- | --- |
| `title` | none | Poster title. |
| `kicker` | none | Small line above the title, reserved for the faculty or conference name. |
| `authors` | none | List of authors, each with a `name` and an optional `affiliations` list. Affiliations are numbered in order of first appearance and displayed as superscripts. |
| `logo` | none | Image displayed on the right side of the header, scaled to the full header height. |
| `banner` | none | Background image for the header. |
| `header-height` | `700px` | Height of the blue header band. |
| `feature-image` | none | Full-width image displayed below the header in a framed card with a shadow. |
| `feature-height` | `1050px` | Height of the feature image card. |
| `feature-caption` | none | Text displayed on a black strip along the bottom of the feature image. |
| `references` | none | List of references, numbered in the left column of the footer. |
| `contact` | none | List of `icon`/`text` pairs for displaying contact information. |
| `cols` | `3` | Number of columns in the default flowing layout. |
| `card-gap` | `50px` | Gap between cards, columns, and rows. Numeric values are interpreted as pixels. |
| `section-level` | `1` | Heading level that starts a new card. |
| `font-size` | `38px` | Body text size. |
| `card-radius` | `20` | Corner radius of cards and the feature image. Numeric values are interpreted as pixels. |

## Cards

Every level 1 heading starts a new card. Each card contains all content up to the next level 1 heading, a row break (`---`), or a column break (`colbreak()`). Content before the first heading, or between a row break and the next heading, is displayed without a card.

### Highlight Cards

You can create a highlight card by providing an ID that starts with `highlight`. The card will have a solid blue background with bold white text to draw the reader's attention.

```markdown
# Main findings {#highlight-findings}
```

[![](images/highlight-card.jpg)](https://github.com/maliny12/monash-poster/blob/main/template.pdf)

### Soft Boxes

You can also highlight specific content within a card using a soft box. This adds a light blue background to the content without creating a new card.

```markdown
::: {.soft-box icon="lightbulb"}
**Take-home message.** Further work is needed to improve LLMs' ability to automatically describe plot structures.
:::
```

## Layout

This poster extension supports two layout modes.

### Default: Flowing Columns

If none of the layout controls below are specified, the document is divided into the specified number of columns, and cards flow from one column to the next, like newspaper columns.

You can view an example of this layout in [template.qmd](https://github.com/maliny12/monash-poster/blob/main/template.qmd).

### Custom: Rows and Columns

| Control | Markdown | Effect |
| --- | --- | --- |
| Row break | `---` on its own line | Starts a new row. Each row is laid out independently. |
| Stack | `# Heading {.stack}` | Places this card below the previous card in the same column. |
| Width | `# Heading {width="40%"}` | Sets the width of the card's column. |
| Column break | A raw `#colbreak()` (see below) | Starts a new column. |

Example:

````markdown
# Background
...

# Aims {.stack}
...

# Methods {width="40%"}
...

```{=typst}
#colbreak()
```

# Study site
...

---

# Results {#highlight-results width="60%"}
...

# Conclusions
...
````

You can view an example of this layout in [custom.qmd](https://github.com/maliny12/monash-poster/blob/main/custom.qmd).