---
title: Main page
---

Welcome to **Hugo's wiki**. This is the documentation for the software I
write: one article per public project, with what it does, how to build it
and how to use it, plus a few [guides](wiki/guides.md). The code itself lives on
[GitHub](https://github.com/hugoocoto).

Most of it is C, small, and written because I wanted to know how something
works underneath. Some of it is useful. The [projects](wiki/projects.md) page
lists everything.

> [!TIP]
> Every article has a *View source* tab with the markdown it was generated
> from.

## Featured

- [pm](wiki/projects/pm.md) — a package manager configured in Lua that builds
  everything in parallel, with a [community registry](wiki/projects/pm-user-repository.md).
- [isf](wiki/projects/isf.md) — keeps a local and a remote folder in sync, both
  ways, over ssh.
- [vicel](wiki/projects/vicel.md) — a spreadsheet editor for the terminal with
  Vim motions.
- [wl2kodi](wiki/projects/wl2kodi.md) — low-latency screen mirroring from a
  Wayland desktop to Kodi.

## Single-header C libraries

Copy one file into your project and include it.

- [flag.h](wiki/projects/flag.h.md) — command line flag parser inspired by
  Python's argparse.
- [conf.h](wiki/projects/conf.h.md) — read Lua config files from C and C++.
- [cum.h](wiki/projects/cum.h.md) — cursed yet useful macros, recursive ones
  included.
- [bt.h](wiki/projects/bt.h.md), [timeslice.h](wiki/projects/timeslice.h.md),
  [cpu-usage](wiki/projects/cpu-usage.md), [enc](wiki/projects/enc.md).

## Guides

- [Zathura](wiki/guides/zathura.md): set up and customize the PDF reader.
- [Isolating a CPU](wiki/guides/aislamiento_cpu.md) for more precise
  measurements (Spanish).

## Browse

- [All projects](wiki/projects.md), grouped by kind.
- [All guides](wiki/guides.md).
- [Home page](/index.html).
