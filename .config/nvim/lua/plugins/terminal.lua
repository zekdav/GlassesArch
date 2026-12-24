return {
  {
    "akinsho/toggleterm.nvim",
    version = "*",
    cmd = "ToggleTerm",
    opts = {
      direction = "float",
      shade_terminals = false,
      dir = function()
        return vim.fn.getcwd()
      end,
      start_in_insert = true,
      close_on_exit = true,
      shell = vim.o.shell,
      float_opts = {
        border = "rounded",
        winblend = 0,
        width = function()
          return math.floor(vim.o.columns * 0.8)
        end,
        height = function()
          return math.floor(vim.o.lines * 0.8)
        end,
      },
      highlights = {
        Normal = { link = "ToggleTermNormal" },
        FloatBorder = { link = "ToggleTermBorder" },
        NormalFloat = { link = "ToggleTermNormal" },
      },
    },
  },
}
