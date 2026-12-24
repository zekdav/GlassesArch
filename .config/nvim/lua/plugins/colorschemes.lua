return {
  {
    "Yazeed1s/minimal.nvim",
    lazy = false,
    priority = 1000,
    init = function()
      vim.g.minimal_transparent_background = true
      vim.g.minimal_italic_comments = true
    end,
    config = function()
      require("core.themes").set("minimal", true)
    end,
  },
  {
    "olivercederborg/poimandres.nvim",
    lazy = true,
    opts = {
      bold_vert_split = false,
      dim_nc_background = false,
      disable_background = true,
      disable_float_background = false,
      disable_italics = false,
    },
  },
  {
    "daltonmenezes/aura-theme",
    rtp = "packages/neovim",
    lazy = true,
    config = function(plugin)
      vim.opt.rtp:append(plugin.dir .. "/packages/neovim")
    end,
  },
}
