local ensure_tools = {
  "tree-sitter-cli",
  "csharp-language-server",
  "csharpier",
  "clangd",
  "clang-format",
  "jdtls",
  "google-java-format",
  "prettier",
  "stylua",
}

local function install_missing_tools()
  local mr = require("mason-registry")
  mr.refresh(function()
    for _, tool in ipairs(ensure_tools) do
      local ok, pkg = pcall(mr.get_package, tool)
      if ok and not pkg:is_installed() then
        pkg:install()
      end
    end
  end)
end

return {
  {
    "williamboman/mason.nvim",
    cmd = { "Mason", "MasonInstall", "MasonUpdate", "MasonToolsInstall" },
    keys = { { "<leader>lm", "<cmd>Mason<cr>", desc = "Mason" } },
    build = ":MasonUpdate",
    opts = {
      ui = {
        border = "rounded",
        icons = {
          package_installed = "✓",
          package_pending = "➜",
          package_uninstalled = "✗",
        },
      },
    },
    config = function(_, opts)
      require("mason").setup(opts)
      vim.api.nvim_create_user_command("MasonToolsInstall", install_missing_tools, {
        desc = "Install missing Mason CLI/LSP/formatter tools",
      })
    end,
  },
  {
    "williamboman/mason-lspconfig.nvim",
    lazy = true,
    dependencies = {
      "williamboman/mason.nvim",
      "neovim/nvim-lspconfig",
    },
    opts = {
      ensure_installed = {
        "clangd",
        "csharp_ls",
        "jdtls",
        "ts_ls",
        "html",
        "cssls",
        "lua_ls",
      },
      automatic_enable = {
        exclude = { "omnisharp", "stylua" },
      },
    },
  },
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "williamboman/mason.nvim",
      "williamboman/mason-lspconfig.nvim",
      "hrsh7th/cmp-nvim-lsp",
    },
    config = function()
      require("lsp.setup")
    end,
  },
  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    cmd = "ConformInfo",
    keys = {
      {
        "<leader>lf",
        function()
          require("conform").format({ async = true, lsp_format = "fallback" })
        end,
        mode = { "n", "v" },
        desc = "Format buffer",
      },
    },
    opts = {
      formatters_by_ft = {
        c = { "clang-format" },
        cpp = { "clang-format" },
        cs = { "csharpier" },
        java = { "google-java-format" },
        javascript = { "prettier" },
        typescript = { "prettier" },
        html = { "prettier" },
        css = { "prettier" },
        json = { "prettier" },
        yaml = { "prettier" },
        lua = { "stylua" },
      },
      format_on_save = {
        timeout_ms = 1000,
        lsp_format = "fallback",
      },
    },
  },
}
