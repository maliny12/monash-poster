# Monash Poster for Quarto Document

This extension renders a Quarto documen into an A0, Monash-branded poster using Typst and Lua. It features a white M monash logo, feature image and cards (generated from level 1 heading) as a visual seperation for content. 

[![](images/snapshot.jpg)](https://github.com/maliny12/monash-poster/blob/main/template.pdf)

## Quick Start

1. Put the extension folder in your project's _extensions/ folder.
2. Create the poster with your QMD file and set format to monash-poster-typst. 

```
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

# Background

Why the question matters.

# Methods

What we did.

# Key findings {#highlight-findings}

- The one result people should remember

```
3. Render

```
quarto render poster.qmd
```

## Poster Options

You can customised the poster by specifying the following opions in the YAML.

| Option | Default | What it does |
| --- | --- | --- |
| `title` | none | Poster title |
| `kicker` | none | Small line above the title reserved for faculty and conference name |
| `authors` | none | List of authors, each with `name` and an optional `affiliations` list. Affiliations are numbered in order of first appearance and shown as superscripts. |
| `logo` | none | Image at the right of the header set to full header height. |
| `banner` | none | Background image for the header. |
| `header-height` | `700px` | Height of the blue header band. |
| `feature-image` | none | Full-width image under the header, in a framed card with a shadow. |
| `feature-height` | `1050px` | Height of the feature image card. |
| `feature-caption` | none | Text on a black strip along the bottom of the feature image. |
| `references` | none | List of references, numbered in the footer's left column. |
| `contact` | none | List of references `icon` / `text` pairs for personal contact. |
| `cols` | `3` | Number of columns in the default flowing layout. |
| `card-gap` | `50px` | Gap between cards, columns and rows. A number is read as px. |
| `section-level` | `1` | Heading level that starts a new card. |
| `font-size` | `38px` | Body text size. |
| `card-radius` | `20` | Corner radius of cards and the feature image. A number is read as px. |

## Cards

Every level 1 header starts a new card. Each card holds every content until the the next level 1 card, or a row break (---) or column break (colbreak()). Content before the first heading, or between row break and the next heading will be displayed without a card. 

### Highlight Cards

You can create a highlight card by providing an ID that starts with `highlight`. The card turns solid blue with white bold text to grab reader's attention.

```
# Main findings {#highlight-findings}
```
[![](images/highlight-card.jpg)](https://github.com/maliny12/monash-poster/blob/main/template.pdf)

### Soft-box

You can also highlight specific content within a card using a soft-box. This will add a light blue background to the content but does not create a new card for it. 

```
::: {.soft-box icon="lightbulb"}
**Take-home message.** Further work is needed to improve LLMs’ ability to automatically describe plot structures.
:::
```

## Layout

This poster extension has two layout modes. 

### Default: Flowing Columns

If you use none of the layout controls below, the documents will be split based on the specified number of column and cards will flow in order like a newspaper columns. You can view this layout in [template.qmd](https://github.com/maliny12/monash-poster/blob/main/template.qmd). 

### Custom: Rows and Columns
 
| Control | Markdown | Effect |
| --- | --- | --- |
| Row break | `---` on its own line | Starts a new row. Each row is laid out on its own. |
| Stack | `# Heading {.stack}` | Puts this card under the previous card, in the same column. |
| Width | `# Heading {width="40%"}` | Sets the width of the card's column. |
| Column break | a raw `#colbreak()` (below) | Starts a new column. |


```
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

```

You can view this layout in [custom.qmd](https://github.com/maliny12/monash-poster/blob/main/custom.qmd). 
