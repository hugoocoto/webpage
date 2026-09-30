# landing

Everything that gets served lives in `content/`.

The wiki is written in markdown and compiled to ArchWiki-styled html:

- `content/wiki.md` is the wiki main page (`/wiki.html`, linked from the home page).
- `content/wiki/<page>.md` are the pages; subpages go in `content/wiki/<page>/<sub>.md`
  (one per public project in `content/wiki/projects/`).
- Links to `foo.md` are rewritten to `foo.html`.
- `> [!NOTE]`, `> [!TIP]`, `> [!WARNING]` (and `CAUTION`, `IMPORTANT`) blockquotes become ArchWiki boxes.
- The *View source* tab links to the page's `.md`, served as plain text (`content/_headers`).
- `make` also writes `content/wiki/search.json` (titles and descriptions) for the search box.
- Front matter supports `title`, `related` (list of links) and `categories`.

Generated html is git-ignored. Build with `make` (parallel, needs `pandoc`)
or `./serve.sh` to build and serve locally.

On push to `main`, the GitHub Action runs `make public` and commits the
finished site to `public/`, which Cloudflare Pages serves
(`pages_build_output_dir` in `wrangler.jsonc`). `public/` is git-ignored:
only the Action commits it, with `git add -f`. Since it pushes to `main`,
run `git pull --rebase` before your next push.

`content/css/archwiki.css` is the stylesheet copied verbatim from
wiki.archlinux.org; `tools/` has the pandoc template and Lua filter.
