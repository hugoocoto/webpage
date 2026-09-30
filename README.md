# landing

Everything that gets served lives in `content/`.

The wiki is written in markdown and compiled to ArchWiki-styled html:

- `content/wiki.md` is the wiki main page (`/wiki.html`, linked from the home page).
- `content/wiki/<page>.md` are the pages; subpages go in `content/wiki/<page>/<sub>.md`
  (one per public project in `content/wiki/projects/`).
- Links to `foo.md` are rewritten to `foo.html`.
- `> [!NOTE]`, `> [!TIP]`, `> [!WARNING]` (and `CAUTION`, `IMPORTANT`) blockquotes become ArchWiki boxes.
- The *View source* tab links to the page's `.md`, served as plain text (`content/_headers`).
- Front matter supports `title`, `related` (list of links) and `categories`.

Generated html is git-ignored. Build with `make` (parallel, needs `pandoc`)
or `./serve.sh` to build and serve locally. On push to `main`, the GitHub
Action builds the wiki and deploys `content/` with wrangler.

`content/css/archwiki.css` is the stylesheet copied verbatim from
wiki.archlinux.org; `tools/` has the pandoc template and Lua filter.
