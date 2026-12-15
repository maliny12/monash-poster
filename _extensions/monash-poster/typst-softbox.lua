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