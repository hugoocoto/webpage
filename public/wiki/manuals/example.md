---
title: example(1)
---

## Name

**example** — example 80-column manual page

## Synopsis

**example** \[**-h**] \[**-v**] *file* ...

## Description

**example** demonstrates how Markdown (or Typst) pages inside
`content/wiki/manuals/` render as 80-column, Iosevka-styled manual pages.

Standard man-page sections (`NAME`, `SYNOPSIS`, `DESCRIPTION`, `OPTIONS`,
`EXAMPLES`, `SEE ALSO`) map directly to level-2 headings (`##` in Markdown or
`=` in Typst).

### Formatting

- **Bold text** highlights command names, flags, and literals.
- *Italic text* renders underlined for placeholders like *file* or *N*.
- Fenced code blocks align at the standard 7-column body indent.

## Options

| Flag | Meaning |
|---|---|
| **-h**, **--help** | Print usage summary and exit |
| **-v**, **--version** | Print version information and exit |
| **-n** *count* | Limit output to *count* lines |

## Examples

Run **example** on a file:

```sh
$ example -n 10 input.txt
```

## See also

- [Main page](../../wiki.md)
- [Manuals](../manuals.md)
