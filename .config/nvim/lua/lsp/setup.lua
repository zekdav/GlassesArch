local capabilities = require("cmp_nvim_lsp").default_capabilities(
  vim.lsp.protocol.make_client_capabilities()
)
capabilities.textDocument.completion.completionItem.snippetSupport = true
capabilities.textDocument.completion.completionItem.resolveSupport = {
  properties = {
    "documentation",
    "detail",
    "additionalTextEdits",
  },
}

vim.diagnostic.config({
  virtual_text = {
    enabled = true,
    spacing = 4,
    prefix = "●",
    severity = { min = vim.diagnostic.severity.WARN },
  },
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = "󰅚 ",
      [vim.diagnostic.severity.WARN] = "󰀪 ",
      [vim.diagnostic.severity.INFO] = "󰋽 ",
      [vim.diagnostic.severity.HINT] = "󰠠 ",
    },
  },
  underline = true,
  update_in_insert = false,
  severity_sort = true,
  float = {
    border = "rounded",
    source = true,
    header = "",
    prefix = "",
  },
})

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),
  callback = function(args)
    local bufnr = args.buf

    local function map(lhs, rhs, desc, mode)
      vim.keymap.set(mode or "n", lhs, rhs, {
        noremap = true,
        silent = true,
        buf = bufnr,
        desc = desc,
      })
    end

    map("gd", vim.lsp.buf.definition, "LSP definition")
    map("gD", vim.lsp.buf.declaration, "LSP declaration")
    map("gi", vim.lsp.buf.implementation, "LSP implementation")
    map("gr", vim.lsp.buf.references, "LSP references")
    map("gt", vim.lsp.buf.type_definition, "LSP type definition")
    map("K", vim.lsp.buf.hover, "LSP hover")
    map("<leader>lk", vim.lsp.buf.signature_help, "LSP signature")
    map("<leader>rn", vim.lsp.buf.rename, "LSP rename")
    map("<leader>ca", vim.lsp.buf.code_action, "LSP code action", { "n", "v" })
    map("<leader>ld", vim.diagnostic.open_float, "LSP diagnostic")
    map("[d", function()
      vim.diagnostic.jump({ count = -1 })
    end, "LSP prev diagnostic")
    map("]d", function()
      vim.diagnostic.jump({ count = 1 })
    end, "LSP next diagnostic")
  end,
})

local servers = {
  clangd = {
    cmd = {
      "clangd",
      "--background-index",
      "--clang-tidy",
      "--header-insertion=never",
      "--completion-style=detailed",
      "--fallback-style=Google",
    },
    filetypes = { "c", "cpp", "objc", "objcpp" },
    init_options = {
      usePlaceholders = true,
      completeUnimported = true,
      clangdFileStatus = true,
    },
  },
  csharp_ls = {
    filetypes = { "cs" },
    init_options = {
      AutomaticWorkspaceInit = true,
    },
  },
  jdtls = {
    settings = {
      java = {
        eclipse = { downloadSources = true },
        maven = { downloadSources = true },
        inlayHints = { parameterNames = { enabled = "all" } },
      },
    },
  },
  ts_ls = {
    settings = {
      typescript = {
        inlayHints = {
          includeInlayParameterNameHints = "all",
        },
      },
      javascript = {
        inlayHints = {
          includeInlayParameterNameHints = "all",
        },
      },
    },
  },
  html = {
    filetypes = { "html", "htmldjango" },
  },
  cssls = {
    settings = {
      css = { validate = true, lint = { unknownAtRules = "ignore" } },
      less = { validate = true },
      scss = { validate = true },
    },
  },
  lua_ls = {
    settings = {
      Lua = {
        runtime = { version = "LuaJIT" },
        diagnostics = { globals = { "vim" } },
        workspace = {
          library = {
            vim.env.VIMRUNTIME,
            vim.fn.stdpath("config") .. "/lua",
          },
          checkThirdParty = false,
        },
        telemetry = { enable = false },
      },
    },
  },
}

for name, config in pairs(servers) do
  config.capabilities = vim.tbl_deep_extend("force", vim.deepcopy(capabilities), config.capabilities or {})
  vim.lsp.config(name, config)
  vim.lsp.enable(name)
end

vim.lsp.config("lemminx", {
  filetypes = { "xml", "xsd", "xslt", "svg" },
})

vim.lsp.config("bqls", {
  filetypes = { "bigquery" },
})
