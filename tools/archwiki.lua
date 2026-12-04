-- Pandoc filter that turns plain markdown into ArchWiki-shaped HTML.
--
--  * heading ids like MediaWiki ("See also" -> "See_also")
--  * headings wrapped in <div class="mw-heading mw-headingN">
--  * sidebar table of contents in vector-2022 markup (toc variable)
--  * code blocks as bare <pre> (no highlighting, like the wiki)
--  * tables get the "wikitable" class
--  * "> [!NOTE]", "> [!TIP]", "> [!WARNING]"... -> archwiki-template-box
--  * relative links to foo.md / foo.typ become foo.html; external links get class "external"
--  * title / breadcrumb / view-source link derived from the file path

local stringify = pandoc.utils.stringify

local function mw_id(text)
  return (text:gsub("%s+", "_"))
end

local function esc(s)
  return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;"))
end

local function file_title(path)
  local name = pandoc.path.split_extension(pandoc.path.filename(path))
  return (name:gsub("[_-]", " "))
end

-- title: from another page's front matter (or Typst document title), or nil if missing
local function page_title(base)
  for _, ext in ipairs({ ".md", ".typ" }) do
    local path = base .. ext
    local f = io.open(path, "r")
    if f then
      local head = f:read(4096) or ""
      f:close()
      local docargs = head:match("#set%s+document(%b())")
      local t = head:match("^%-%-%-\n.-\ntitle:%s*([^\n]+)")
             or head:match("^%-%-%-\ntitle:%s*([^\n]+)")
             or (docargs and docargs:match('title:%s*"([^"]+)"'))
      if t then return (t:gsub("^[\"']", ""):gsub("[\"']%s*$", "")) end
      return file_title(path)
    end
  end
  return nil
end

-- Links -------------------------------------------------------------------

function Link(el)
  local t = el.target
  if not t:match("^%a[%w+.-]*:") and not t:match("^#") then
    el.target = t:gsub("%.md$", ".html"):gsub("%.md#", ".html#")
                 :gsub("%.typ$", ".html"):gsub("%.typ#", ".html#")
  elseif t:match("^https?://") and not t:match("^https?://hugocoto%.com") then
    -- external links get MediaWiki's classes, and with them the arrow icon
    el.classes:insert("external")
    el.classes:insert(stringify(el.content) == t and "free" or "text")
    el.attributes.rel = "nofollow"
  end
  return el
end

-- Code blocks --------------------------------------------------------------

function CodeBlock(el)
  return pandoc.RawBlock("html", "<pre>" .. esc(el.text) .. "</pre>")
end

-- Tables -----------------------------------------------------------------

function Table(el)
  el.classes:insert("wikitable")
  return el
end

-- Note / Tip / Warning boxes ----------------------------------------------

-- GitHub alert kind -> { archwiki box class, label }
local boxes = {
  NOTE = { "note", "Note" }, IMPORTANT = { "note", "Note" },
  TIP = { "tip", "Tip" },
  WARNING = { "warning", "Warning" }, CAUTION = { "warning", "Warning" },
}

local function box(kind, blocks)
  -- a leading paragraph goes inline, right after the bold label
  if blocks[1] and blocks[1].t == "Para" then
    blocks[1] = pandoc.Plain(blocks[1].content)
  end
  local body = pandoc.write(pandoc.Pandoc(blocks), "html")
  return pandoc.RawBlock("html", string.format(
    '<div class="archwiki-template-box archwiki-template-box-%s"><strong>%s</strong> %s</div>',
    boxes[kind][1], boxes[kind][2], body))
end

-- pandoc < 3.1.10: the alert is still a blockquote starting with "[!NOTE]"
function BlockQuote(el)
  local first = el.content[1]
  if not first or first.t ~= "Para" then return nil end
  local kind = stringify(first.content[1] or ""):match("^%[!(%u+)%]$")
  if not kind or not boxes[kind] then return nil end

  local inlines = pandoc.List(first.content)
  inlines:remove(1)
  while inlines[1] and (inlines[1].t == "Space" or inlines[1].t == "SoftBreak") do
    inlines:remove(1)
  end

  local blocks = pandoc.List({ pandoc.Para(inlines) })
  for i = 2, #el.content do blocks:insert(el.content[i]) end
  return box(kind, blocks)
end

-- newer pandoc (gfm "alerts"): <div class="note"><div class="title">Note</div>...
function Div(el)
  local kind = el.classes[1] and el.classes[1]:upper()
  local title = el.content[1]
  if not boxes[kind] or not title or title.t ~= "Div" or not title.classes:includes("title") then
    return nil
  end
  local blocks = pandoc.List()
  for i = 2, #el.content do blocks:insert(el.content[i]) end
  return box(kind, blocks)
end

-- Split a list item's first block at the first ": " after a Link into <dt> and <dd>
local function dl_item(item)
  local first = item[1]
  if not first or (first.t ~= "Plain" and first.t ~= "Para") then return nil end
  local inlines = first.content
  local dt, dd = pandoc.List(), pandoc.List()
  local split = false
  for _, x in ipairs(inlines) do
    if not split then
      if x.t == "Str" and x.text:match("^:") then
        local rest = x.text:sub(2)
        if rest ~= "" then dd:insert(pandoc.Str(rest)) end
        split = true
      elseif x.t == "Str" and x.text:match(":$") and #dt > 0 then
        local before = x.text:sub(1, -2)
        if before ~= "" then dt:insert(pandoc.Str(before)) end
        split = true
      else
        dt:insert(x)
      end
    else
      if not (#dd == 0 and x.t == "Space") then dd:insert(x) end
    end
  end
  if not split then return nil end
  -- capitalize description's leading character? keep exact text from markdown
  local dt_html = pandoc.write(pandoc.Pandoc({ pandoc.Plain(dt) }), "html")
  local dd_html = pandoc.write(pandoc.Pandoc({ pandoc.Plain(dd) }), "html")
  return "<dl><dt>" .. dt_html .. "</dt><dd>" .. dd_html .. "</dd></dl>"
end

-- Headings + TOC + page metadata ------------------------------------------

function Pandoc(doc)
  local input = PANDOC_STATE.input_files[1] or ""
  local is_typst = input:match("%.typ$") ~= nil
  local toc, counters = {}, {}
  local blocks = pandoc.List()
  local in_cols = false

  for _, b in ipairs(doc.blocks) do
    if b.t == "RawBlock" and b.format == "html" then
      if b.text:match('<div%s+class="archwiki%-main%-page%-columns"') then
        in_cols = true
      elseif b.text:match("</div>") and in_cols then
        in_cols = false
      end
      blocks:insert(b)
    elseif in_cols and b.t == "BulletList" then
      local out = {}
      for _, item in ipairs(b.content) do
        local dl = dl_item(item)
        if dl then
          out[#out + 1] = dl
        else
          out[#out + 1] = pandoc.write(pandoc.Pandoc({ pandoc.BulletList({ item }) }), "html")
        end
      end
      blocks:insert(pandoc.RawBlock("html", table.concat(out, "\n")))
    else
      if b.t == "Header" and is_typst then
        b.level = b.level + 1
      end
      if b.t == "Header" and b.level >= 2 then
        local text = stringify(b.content)
        local id = mw_id(text)
        local level = b.level - 1 -- h2 is the top level of the wiki TOC

        for i = level + 1, #counters do counters[i] = nil end
        for i = 1, level - 1 do counters[i] = counters[i] or 1 end
        counters[level] = (counters[level] or 0) + 1
        toc[#toc + 1] = { level = level, id = id, text = text,
                          numb = table.concat(counters, ".") }

        b.identifier = id
        local inner = pandoc.write(pandoc.Pandoc({ b }), "html")
        blocks:insert(pandoc.RawBlock("html", string.format(
          '<div class="mw-heading mw-heading%d">%s</div>', b.level, inner)))
      else
        blocks:insert(b)
      end
    end
  end
  doc.blocks = blocks

  -- vector-2022 TOC markup (only when the page has sections and notoc is unset)
  if #toc > 0 and not doc.meta.notoc then
    local out = {
      '<li id="toc-mw-content-text" class="vector-toc-list-item vector-toc-level-1">',
      '<a href="#" class="vector-toc-link"><div class="vector-toc-text">Beginning</div></a></li>',
    }
    local depth = 0
    for i, e in ipairs(toc) do
      while depth > e.level - 1 do out[#out + 1] = "</ul></li>"; depth = depth - 1 end
      local next = toc[i + 1]
      local toggle = ""
      if e.level == 1 and next and next.level > 1 then
        -- the arrow that expands/collapses the section (toc.js)
        toggle = string.format(
          '<button aria-controls="toc-%s-sublist" class="cdx-button cdx-button--weight-quiet ' ..
          'cdx-button--icon-only vector-toc-toggle"><span class="vector-icon mw-ui-icon-wikimedia-expand">' ..
          '</span><span>Toggle %s subsection</span></button>', e.id, esc(e.text))
      end
      out[#out + 1] = string.format(
        '<li id="toc-%s" class="vector-toc-list-item vector-toc-level-%d">' ..
        '<a class="vector-toc-link" href="#%s"><div class="vector-toc-text">' ..
        '<span class="vector-toc-numb">%s</span><span>%s</span></div></a>%s' ..
        '<ul id="toc-%s-sublist" class="vector-toc-list">',
        e.id, e.level, e.id, e.numb, esc(e.text), toggle, e.id)
      if not next or next.level <= e.level then
        out[#out + 1] = "</ul></li>"
      else
        depth = depth + 1
      end
    end
    while depth > 0 do out[#out + 1] = "</ul></li>"; depth = depth - 1 end
    doc.meta.toc = pandoc.RawInline("html", table.concat(out, "\n"))
  end

  -- title, breadcrumb, page url and source link from the input path
  local rel = input:gsub("^%./", ""):gsub("^content/", "")
  if not doc.meta.title then
    doc.meta.title = pandoc.MetaString(file_title(rel))
  end
  doc.meta.url = pandoc.MetaString("/" .. rel:gsub("%.md$", ".html"):gsub("%.typ$", ".html"))
  doc.meta.source = pandoc.MetaString("/" .. rel) -- the .md, served as text

  -- wiki/foo/bar.md -> "< Foo" breadcrumb pointing at wiki/foo.html (if it exists),
  -- otherwise fall back to "< Main page" (/wiki.html) so new folders don't 404.
  local dir = pandoc.path.directory(rel)
  if dir ~= "." and dir ~= "" and dir ~= "wiki" then
    local parent_title = page_title(pandoc.path.directory(input))
    if parent_title then
      doc.meta.parent = pandoc.MetaString("/" .. dir .. ".html")
      doc.meta.parenttitle = pandoc.MetaString(parent_title)
    else
      doc.meta.parent = pandoc.MetaString("/wiki.html")
      doc.meta.parenttitle = pandoc.MetaString(page_title("content/wiki") or "Main page")
    end
  end

  return doc
end

return {
  { Link = Link, CodeBlock = CodeBlock, BlockQuote = BlockQuote, Div = Div, Table = Table },
  { Pandoc = Pandoc },
}
