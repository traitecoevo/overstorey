-- Adds a "Packages used" line under the eyebrow of every guide, from the table
-- below. The line is added at render time so that a guide's frozen output stays
-- valid: editing a guide's source would re-run all of its code.
--
-- Keep each list to the packages the guide's code calls (library() and ::),
-- family packages first. Add a row when a guide is added.

local family = {
  plant = true, odelia = true, phylloptim = true,
  fieldtrial = true, regnans = true, plantpress = true,
}

local packages = {
    ["emergent-properties"] = {"plant", "fieldtrial", "dplyr", "tidyr"},
  ["example-analysis"] = {"plant", "fieldtrial", "plantpress", "dplyr", "tidyr", "ggplot2", "patchwork"},
  ["extrinsic-drivers"] = {"plant", "fieldtrial"},
  ["first-individual"] = {"plant", "fieldtrial", "deSolve"},
  ["initialising-a-patch"] = {"plant", "fieldtrial", "plantpress", "dplyr", "tidyr", "ggplot2"},
  ["install"] = {"plant", "fieldtrial", "remotes"},
  ["patch-dynamics"] = {"plant", "fieldtrial", "dplyr", "tidyr"},
  ["running-in-parallel"] = {"plant", "fieldtrial", "dplyr", "ggplot2", "targets", "crew", "future", "pkgload", "parallel"},
  ["self-thinning"] = {"plant", "fieldtrial", "dplyr", "ggplot2"},
  ["strategies"] = {"plant", "fieldtrial"},
  ["tf24-flexible-allometry"] = {"plant", "dplyr", "tidyr", "ggplot2", "patchwork", "knitr"},
  ["tf24-hydraulics-and-acclimation"] = {"plant", "fieldtrial", "plantpress", "dplyr", "tidyr", "ggplot2"},
  ["tf24-nsc-storage"] = {"plant", "dplyr", "tidyr", "ggplot2"},
  ["tf24-penman-monteith"] = {"plant", "dplyr", "tidyr", "ggplot2", "patchwork"},
  ["tf24-stand-gradients"] = {"plant", "odelia", "dplyr", "tidyr", "ggplot2", "patchwork", "scales", "tibble", "knitr"},
  ["tf24t-thermal-damage"] = {"plant", "dplyr", "tidyr", "ggplot2", "patchwork", "knitr"},
}

-- Guides that run no code: the packages they discuss.
local discussed = {
  ["calibration"] = {"plant", "regnans"},
}

local function is_guide_slug()
  local input = quarto.doc.input_file or ""
  if not input:match("/guides/[^/]+%.qmd$") then return nil end
  return input:match("([^/]+)%.qmd$")
end

local function make_packages_line(names, label)
  local inlines = {pandoc.Strong(pandoc.Str(label)), pandoc.Space()}
  for i, name in ipairs(names) do
    if i > 1 then
      table.insert(inlines, pandoc.Str(","))
      table.insert(inlines, pandoc.Space())
    end
    local code = pandoc.Code(name)
    if family[name] then
      table.insert(inlines, pandoc.Link(code, "../family.html#" .. name))
    else
      table.insert(inlines, code)
    end
  end
  table.insert(inlines, pandoc.Str("."))
  return pandoc.Para(inlines)
end

function Pandoc(doc)
  local slug = is_guide_slug()
  local names = slug and (packages[slug] or discussed[slug])
  if not names then return nil end
  local label = packages[slug] and "Packages used:" or "Packages discussed (no code runs):"

  local line = pandoc.Div({make_packages_line(names, label)}, pandoc.Attr("", {"packages-used"}))
  for i, block in ipairs(doc.blocks) do
    if block.t == "Div" and block.classes:includes("eyebrow") then
      doc.blocks:insert(i + 1, line)
      return doc
    end
  end
  doc.blocks:insert(1, line)
  return doc
end
