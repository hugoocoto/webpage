---
title: c-tool
related:
  - "[flag.h](flag.h.md)"
  - "[conf.h](conf.h.md)"
  - "[pm](pm.md)"
categories:
  - Tools and applications
---

**c-tool** is a GitHub template for command line tools written in C. It is
everything around the program that I kept rewriting for every project:
build, tests, docs, releases and an install script. It uses
[flag.h](flag.h.md) for the arguments and [conf.h](conf.h.md) for a Lua 5.4
config file.

## Starting a project

Create a repo from it (*Use this template* on GitHub), clone it with
`--recursive` and run:

```
$ scripts/template-init.sh
```

It asks for the name, the description, the repo, the author and the license,
suggesting what it finds in git, and which optional parts to keep. Then it
removes the rest and fills in the placeholders (`__NAME__`, `__REPO__`...),
so none of the template's own details end up in your project. What's left to
write is the program and its tests.

## What it comes with

| Part | Details |
|---|---|
| Build | `make` with hardening flags, `make debug` and `make test` with sanitizers, `make static` with musl |
| Docs | A Typst manual and a man page; `make test` fails if the README's usage differs from `--help` |
| Releases | Static binaries and AppImages for x86_64 and aarch64, shell completions, `SHA256SUMS` and build attestations, plus a nightly release |
| Install | `curl ... install.sh \| bash` checks every file against the checksums and the attestation before replacing anything |
| CI | GitHub Actions with pinned actions and tools, warnings as errors, the clang analyzer, Dependabot |

## See also

- [Source code](https://github.com/hugoocoto/c-tool) (GPL-3.0)
