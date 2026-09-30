---
title: vm-unsupported-releases
categories:
  - Configuration and themes
---

**vm-unsupported-releases** holds source packages for a 2018 Debian virtual
machine that can no longer install them from its repositories: tmux 2.8
with its dependencies, libevent 2.1.8 and ncurses 6.1.

## Building

tmux needs libevent and ncurses. For each package:

```
$ ./configure
$ make
# make install
```

Say thanks to C when a project still builds almost 10 years later.

## See also

- [Source code](https://github.com/hugoocoto/vm-unsupported-releases)
