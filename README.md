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


