-- Render markdown pipe tables as small bordered tabulars.
-- Pandoc's default longtable output does not work inside multicols.
local function cell_tex(cell)
  local tex = pandoc.write(pandoc.Pandoc(cell.contents), 'latex')
  return (tex:gsub('%s+$', ''):gsub('\n\n', ' '))
end

local function row_tex(row)
  local cells = {}
  for _, c in ipairs(row.cells) do cells[#cells + 1] = cell_tex(c) end
  return table.concat(cells, ' & ') .. '\\\\ \\hline'
end

function Table(tbl)
  if not FORMAT:match('latex') then return nil end
  -- long columns wrap (p{}) so the table fits one column of the sheet
  local maxlen = {}
  local function scan(rows)
    for _, r in ipairs(rows) do
      for i, c in ipairs(r.cells) do
        local n = #pandoc.utils.stringify(c.contents)
        if n > (maxlen[i] or 0) then maxlen[i] = n end
      end
    end
  end
  scan(tbl.head.rows)
  for _, b in ipairs(tbl.bodies) do scan(b.body) end
  local spec = {}
  for i = 1, #tbl.colspecs do
    spec[#spec + 1] = ((maxlen[i] or 0) >= 48) and 'p{0.6\\linewidth}' or 'l'
  end
  local out = {'{\\fontsize{8.5}{10}\\selectfont\\setlength{\\tabcolsep}{3pt}',
               '\\begin{tabular}{|' .. table.concat(spec, '|') .. '|}', '\\hline'}
  for _, r in ipairs(tbl.head.rows) do out[#out + 1] = row_tex(r) end
  for _, b in ipairs(tbl.bodies) do
    for _, r in ipairs(b.body) do out[#out + 1] = row_tex(r) end
  end
  out[#out + 1] = '\\end{tabular}}'
  return pandoc.RawBlock('latex', table.concat(out, '\n'))
end

-- Code blocks (ASCII diagrams) in small monospace so they fit one column.
function CodeBlock(cb)
  if not FORMAT:match('latex') then return nil end
  return pandoc.RawBlock('latex',
    '{\\fontsize{6.3}{7.2}\\selectfont\\begin{verbatim}\n' .. cb.text .. '\n\\end{verbatim}}')
end
