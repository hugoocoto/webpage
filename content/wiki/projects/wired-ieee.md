---
title: wired-ieee
related:
  - "[resume](resume.md)"
  - "[conf.h-paper](conf.h-paper.md)"
  - "[always-typst.skill](always-typst.skill.md)"
categories:
  - Documents and Typst
---

**wired-ieee** is a multilanguage [Typst](https://typst.app) template for
academic papers in the IEEE style (unofficial), based on the charged-ieee
template.

![wired-ieee](https://raw.githubusercontent.com/hugoocoto/wired-ieee/main/thumbnail.png)

## Usage

From Typst Universe:

```
#import "@preview/wired-ieee:1.0.0": ieee

#show: ieee.with(
  title: [A Novel Approach to Typst Templates],
  authors: (
    (name: "Jane Doe", organization: "University of Typst", email: "jane@example.com"),
  ),
  abstract: [This paper introduces a comprehensive IEEE template...],
  index-terms: ("Typst", "IEEE", "Typesetting"),
  bibliography: bibliography("refs.bib"),
  lang: "en",
)

= Introduction
Your article content goes here...
```

Or locally: run `./install.sh` to copy the package to your local Typst path,
then `typst init @local/wired-ieee:1.0.0`.

## See also

- [Source code](https://github.com/hugoocoto/wired-ieee) (MIT)
