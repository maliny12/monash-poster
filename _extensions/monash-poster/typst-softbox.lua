
-- Soft-box
local boxes = { "soft-box", "highlight-box" }

function Div(el)
  if not quarto.doc.is_format("typst") then return nil end
  for _, name in ipairs(boxes) do
    if el.classes:includes(name) then
      local icon = el.attributes["icon"]
      local args = icon and ('(icon: "' .. icon .. '")') or ""
      local out = pandoc.List({ pandoc.RawBlock("typst", "#" .. name .. args .. "[") })
      out:extend(el.content)
      out:insert(pandoc.RawBlock("typst", "]"))
      return out
    end
  end
end
 
-- Layout for customisable rows and columns 
local function raw(s) return pandoc.RawBlock("typst", s) end

local function typst_width(v) -- return px(xx) or xx%
  v = v:match("^%s*(.-)%s*$") -- filter out whitespace
  if v:match("^[%d%.]+%%$") then return v end
  local n = v:match("^([%d%.]+)px$") or v:match("^([%d%.]+)$")
  if n then return "px(" .. n .. ")" end
  return nil
end

function Header(el)
  -- check for level heading
  if not quarto.doc.is_format("typst") or el.level ~= 1 then return nill end

  local out = pandoc.List()
  -- add stack marker
  if el.classes:includes("stack") then
    out:insert(raw('#metadata((poster: "stack"))'))
  end

  local w = el.attributes["width"]
  if w then 
    local len = typst_width(w)
    if len then -- add width marker
      out:insert(raw('#metadata((poster: "width", value: ' .. len .. '))'))
    else -- else no marker
      io.stderr:write("monash-poster: ignoring width '" .. w .. "' (use e.g. 40% or 880px)\n")
    end
  end

  if #out == 0 then return nil end
  out:insert(el)
  return out
end

-- function to convert '----' to #metadata((poster: "row"))
function HorizontalRule(el)
  if not quarto.doc.is_format("typst") then return nill end
  return raw('#metadata((poster: "row"))')
end