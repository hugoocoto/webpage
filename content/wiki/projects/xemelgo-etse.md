---
title: xemelgo-etse
related:
  - "[wired-ieee](wired-ieee.md)"
  - "[always-typst.skill](always-typst.skill.md)"
categories:
  - Documents and Typst
---

**xemelgo-etse** is a [Typst](https://typst.app) template for the TFG (final
degree project) report of Computer Engineering at the ETSE, University of
Santiago de Compostela. It clones the official LaTeX templates, in Spanish,
Galician or English. Unofficial: not affiliated with the USC or the ETSE.

I made it to write my own TFG in Typst instead of LaTeX.

![xemelgo-etse](https://raw.githubusercontent.com/hugoocoto/xemelgo-etse/main/thumbnail.png)

## Usage

```
$ typst init @preview/xemelgo-etse:0.1.0
```

Then pick a model in `main.typ`, fill in the title and the authors (you first,
then the tutors), and write: `=` for a chapter, `==` for a section, and
`#show: apendices` before the appendices.

| Model | TFG type |
|---|---|
| `modeloA` | Research or experiments |
| `modeloB` | Software or hardware system |
| `modeloC` | Project or business plan |

All three have the same layout and different suggested chapters. It also
makes the tutors' certification page, the abstract, a CD cover (`caratula`)
and, with `code-style: "wired"`, code blocks like the ones in
[wired-ieee](wired-ieee.md).

## See also

- [Source code](https://github.com/hugoocoto/xemelgo-etse) (MIT, template files MIT-0)
