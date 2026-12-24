return {
  {
    "b0o/schemastore.nvim",
    lazy = true,
  },
  {
    "NvChad/nvim-colorizer.lua",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      filetypes = {
        "*",
        "!neo-tree",
        "!lazy",
        "!mason",
        "!noice",
        "!notify",
        "!TelescopePrompt",
        "!help",
        "!qf",
        "!checkhealth",
      },
      options = {
        parsers = {
          hex = { default = true, rgb = true, rgba = true, rrggbb = true, rrggbbaa = false },
          rgb = { enable = true },
          hsl = { enable = true },
          oklch = { enable = true },
          names = { enable = false },
          tailwind = { enable = false },
        },
        display = {
          mode = "background",
        },
      },
    },
  },
}
