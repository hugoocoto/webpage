# Compile the wiki markdown (content/wiki.md + content/wiki/**/*.md) into
# ArchWiki-looking html pages next to their sources. Runs in parallel.
#
#   make          build everything that changed
#   make public   build, then copy the whole site to public/ (what Cloudflare
#                 Pages serves; only the GitHub Action runs this)
#   make clean    remove generated html
#   make serve    build and serve content/ on http://127.0.0.1:8000

MAKEFLAGS += -j$(shell nproc 2>/dev/null || echo 4)

PANDOC   ?= pandoc
TEMPLATE := tools/archwiki.html
FILTER   := tools/archwiki.lua

WIKI_MD   := content/wiki.md $(shell find content/wiki -name '*.md' 2>/dev/null)
WIKI_HTML := $(WIKI_MD:.md=.html)
INDEX     := content/wiki/search.json

# "26 September 2026, at 05:27" from the last commit that touched the page
lastmod = $(shell git log -1 --format=%cd --date='format:%-d %B %Y, at %H:%M' -- $(1) 2>/dev/null)

.PHONY: all public clean serve

all: $(WIKI_HTML) $(INDEX)

content/%.html: content/%.md $(TEMPLATE) $(FILTER)
	@echo "  PANDOC  $@"
	@$(PANDOC) --from=gfm+yaml_metadata_block --to=html5 \
		--template=$(TEMPLATE) --lua-filter=$(FILTER) \
		--metadata=date:"$(or $(call lastmod,$<),$(shell date '+%-d %B %Y, at %H:%M'))" \
		--output=$@ $<

# titles and descriptions for the search box
$(INDEX): $(WIKI_MD) tools/index.lua
	@echo "  INDEX   $@"
	@$(PANDOC) lua tools/index.lua $(WIKI_MD) > $@

public: all
	rm -rf public
	cp -r content public

clean:
	rm -f $(WIKI_HTML) $(INDEX)

serve: all
	./serve.sh
