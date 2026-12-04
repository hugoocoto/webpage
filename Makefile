# Compile the wiki sources (content/wiki.md + content/wiki/**/*.{md,typ}) into
# ArchWiki-looking html pages next to their sources. Runs in parallel.
#
#   make          build everything that changed
#   make public   build, then copy the whole site to public/ (what Cloudflare
#                 Pages serves; only the GitHub Action runs this)
#   make clean    remove generated html
#   make serve    build and serve content/ on http://127.0.0.1:8000

MAKEFLAGS += -j$(shell nproc 2>/dev/null || echo 4)

PANDOC   ?= pandoc
TEMPLATE     := tools/archwiki.html
MAN_TEMPLATE := tools/manpage.html
FILTER       := tools/archwiki.lua

WIKI_MD   := content/wiki.md $(shell find content/wiki -name '*.md' 2>/dev/null)
WIKI_TYP  := $(shell find content/wiki -name '*.typ' 2>/dev/null)
WIKI_SRC  := $(WIKI_MD) $(WIKI_TYP)
WIKI_HTML := $(WIKI_MD:.md=.html) $(WIKI_TYP:.typ=.html)
INDEX     := content/wiki/search.json

# "26 September 2026, at 05:27" from the last commit that touched the page
lastmod = $(shell git log -1 --format=%cd --date='format:%-d %B %Y, at %H:%M' -- $(1) 2>/dev/null)

.PHONY: all public clean serve

all: $(WIKI_HTML) $(INDEX)

content/wiki/manuals/%.html: content/wiki/manuals/%.md $(MAN_TEMPLATE) $(FILTER)
	@echo "  MAN     $@"
	@$(PANDOC) --from=gfm+yaml_metadata_block --to=html5 \
		--template=$(MAN_TEMPLATE) --lua-filter=$(FILTER) \
		--metadata=date:"$(or $(call lastmod,$<),$(shell date '+%-d %B %Y, at %H:%M'))" \
		--output=$@ $<

content/wiki/manuals/%.html: content/wiki/manuals/%.typ $(MAN_TEMPLATE) $(FILTER)
	@echo "  MAN     $@"
	@$(PANDOC) --from=typst --to=html5 \
		--template=$(MAN_TEMPLATE) --lua-filter=$(FILTER) \
		--metadata=date:"$(or $(call lastmod,$<),$(shell date '+%-d %B %Y, at %H:%M'))" \
		--output=$@ $<

content/%.html: content/%.md $(TEMPLATE) $(FILTER)
	@echo "  PANDOC  $@"
	@$(PANDOC) --from=gfm+yaml_metadata_block --to=html5 \
		--template=$(TEMPLATE) --lua-filter=$(FILTER) \
		--metadata=date:"$(or $(call lastmod,$<),$(shell date '+%-d %B %Y, at %H:%M'))" \
		--output=$@ $<

content/%.html: content/%.typ $(TEMPLATE) $(FILTER)
	@echo "  PANDOC  $@"
	@$(PANDOC) --from=typst --to=html5 \
		--template=$(TEMPLATE) --lua-filter=$(FILTER) \
		--metadata=date:"$(or $(call lastmod,$<),$(shell date '+%-d %B %Y, at %H:%M'))" \
		--output=$@ $<

# titles and descriptions for the search box
$(INDEX): $(WIKI_SRC) tools/index.lua
	@echo "  INDEX   $@"
	@$(PANDOC) lua tools/index.lua $(WIKI_SRC) > $@

public: all
	rm -rf public
	cp -r content public

clean:
	rm -f $(WIKI_HTML) $(INDEX)

serve: all
	./serve.sh
