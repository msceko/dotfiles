-- "matugen" colour scheme: Neovim matching your kitty terminal.
-- Background, text and accent colours come from ~/.config/nvim/colors.json, which
-- matugen (0xNiri's set-wallpaper) rewrites every time you change wallpaper.
-- The other syntax colours are the same fixed ANSI colours kitty uses
-- (see ~/.config/matugen/templates/kitty.conf).

local dir = vim.fn.stdpath("config")
local path = dir .. "/colors.json"

local file = io.open(path, "r")
if not file then
  vim.notify("matugen colours: " .. path .. " not found. Run set-wallpaper first.", vim.log.levels.WARN)
  return
end
local ok, c = pcall(vim.json.decode, file:read("*a"))
file:close()
if not ok or type(c) ~= "table" or not c.surface then
  vim.notify("matugen colours: could not read " .. path, vim.log.levels.WARN)
  return
end

vim.o.background = (c.mode == "light") and "light" or "dark"

require("mini.base16").setup({
  palette = {
    base00 = c.surface,                -- editor background (= kitty background)
    base01 = c.surface_container,      -- status line, cursor line
    base02 = c.surface_container_high, -- selection
    base03 = c.outline,                -- comments, line numbers
    base04 = c.on_surface_variant,     -- dimmed text
    base05 = c.on_surface,             -- normal text (= kitty foreground)
    base06 = c.on_surface,
    base07 = c.on_surface,
    base08 = "#f38ba8",                -- red    (kitty color1)
    base09 = c.tertiary,               -- numbers, constants: wallpaper accent
    base0A = "#f9e2af",                -- yellow (kitty color3)
    base0B = "#a6e3a1",                -- green  (kitty color2): strings
    base0C = "#94e2d5",                -- cyan   (kitty color6)
    base0D = c.primary,                -- blue slot (kitty color4 = primary): functions
    base0E = "#cba6f7",                -- magenta (kitty color5): keywords
    base0F = c.secondary,
  },
  use_cterm = true,
})

vim.g.colors_name = "matugen"

-- Re-apply automatically when set-wallpaper writes new colours.
if not vim.g.matugen_watching then
  vim.g.matugen_watching = true
  local watcher = vim.uv.new_fs_event()
  if watcher then
    watcher:start(dir, {}, function(_, filename)
      if filename == "colors.json" then
        vim.defer_fn(function()
          if vim.g.colors_name == "matugen" then
            vim.cmd.colorscheme("matugen")
          end
        end, 200)
      end
    end)
  end
end
