-- Use the "matugen" colour scheme (~/.config/nvim/colors/matugen.lua),
-- which follows your wallpaper like kitty, waybar and the rest of 0xNiri.
---@type LazySpec
return {
  -- mini.base16 turns a 16-colour palette into a full colour scheme.
  { "echasnovski/mini.base16", lazy = true },
  {
    "AstroNvim/astroui",
    ---@type AstroUIOpts
    opts = {
      colorscheme = "matugen",
    },
  },
}
