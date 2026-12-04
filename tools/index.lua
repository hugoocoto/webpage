-- Search index for the wiki: `pandoc lua tools/index.lua FILE.md...` prints a
-- JSON array of { title, url, description } used by the search box (vector.js).

local stringify = pandoc.utils.stringify

local function file_title(path)
  local name = pandoc.path.split_extension(pandoc.path.filename(path))
  return (name:gsub("[_-]", " "))
end

local pages = {}
for _, path in ipairs(arg) do
  local f = assert(io.open(path, "r"))
  local fmt = path:match("%.typ$") and "typst" or "gfm+yaml_metadata_block"
  local doc = pandoc.read(f:read("a"), fmt)
  f:close()

  -- the first paragraph, as the one-line description under the title
  local description = ""
  for _, b in ipairs(doc.blocks) do
    if b.t == "Para" then
      description = stringify(b):gsub("%s+", " ")
      if #description > 140 then
        description = description:sub(1, 137):gsub("%s+%S*$", "") .. "..."
      end
      break
    end
  end

  pages[#pages + 1] = {
    title = doc.meta.title and stringify(doc.meta.title) or file_title(path),
    url = "/" .. path:gsub("^%./", ""):gsub("^content/", ""):gsub("%.md$", ".html"):gsub("%.typ$", ".html"),
    description = description,
  }
end

table.sort(pages, function(a, b) return a.title:lower() < b.title:lower() end)
io.write(pandoc.json.encode(pages), "\n")
