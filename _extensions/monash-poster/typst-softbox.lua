
-- Soft-box
local boxes = { "soft-box", "highlight-box" }

function Div(el)
  if not quarto.doc.is_format("typst") then return nil end
  for _, name in ipairs(boxes) do
    if el.classes:includes(name) then
      local out = pandoc.List({ pandoc.RawBlock("typst", "#" .. name .. "[") })
      out:extend(el.content)
      out:insert(pandoc.RawBlock("typst", "]"))
      return out
    end
  end
end

-- Layout for customisable rows and columns
local function raws(s) return pandoc.RawBlock("typst", s) end

local function typst_width(v) -- return px(xx) or xx%
  v = v:match("^%s*(.-)%s*$") -- filter out whitespace
  if v:match("^[%d%.]+%%$") then return v end
  local n = v:match("^([%d%.]+)px$") or v:match("^([%d%.]+)$")
  if n then return "px(" .. n .. ")" end
  return nil
end
