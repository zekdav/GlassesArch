local ts_languages = {
  "c_sharp",
  "lua",
  "vim",
  "vimdoc",
  "query",
  "regex",
  "html",
  "css",
  "javascript",
  "typescript",
  "c",
  "cpp",
  "json",
  "yaml",
  "bash",
  "markdown",
  "markdown_inline",
}

return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      local ts = require("nvim-treesitter")
      ts.setup({
        install_dir = vim.fs.joinpath(vim.fn.stdpath("data"), "site"),
      })

      vim.api.nvim_create_user_command("TSEnsure", function()
        if vim.fn.executable("tree-sitter") ~= 1 then
          vim.notify("tree-sitter CLI not found (run :MasonToolsInstall)", vim.log.levels.WARN)
          return
        end
        ts.install(ts_languages)
      end, { desc = "Install configured Treesitter parsers" })

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("TreesitterAttach", { clear = true }),
        callback = function(args)
          local buf = args.buf
          if vim.bo[buf].buftype ~= "" then
            return
          end
          if vim.api.nvim_buf_line_count(buf) > 10000 then
            return
          end
          local name = vim.api.nvim_buf_get_name(buf)
          if name ~= "" then
            local stat = vim.uv.fs_stat(name)
            if stat and stat.size > 512 * 1024 then
              return
            end
          end

          local ok = pcall(vim.treesitter.start, buf)
          if ok then
            vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    event = { "BufReadPost", "BufNewFile" },
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    config = function()
      require("nvim-treesitter-textobjects").setup({
        select = {
          lookahead = true,
          selection_modes = {
            ["@parameter.outer"] = "v",
            ["@function.outer"] = "V",
            ["@class.outer"] = "V",
          },
          include_surrounding_whitespace = false,
        },
        move = {
          set_jumps = true,
        },
      })

      local select = require("nvim-treesitter-textobjects.select")
      local move = require("nvim-treesitter-textobjects.move")

      local select_maps = {
        ["af"] = { "@function.outer", "Outer function" },
        ["if"] = { "@function.inner", "Inner function" },
        ["ac"] = { "@class.outer", "Outer class" },
        ["ic"] = { "@class.inner", "Inner class" },
        ["aa"] = { "@parameter.outer", "Outer argument" },
        ["ia"] = { "@parameter.inner", "Inner argument" },
      }
      for lhs, spec in pairs(select_maps) do
        vim.keymap.set({ "x", "o" }, lhs, function()
          select.select_textobject(spec[1], "textobjects")
        end, { desc = spec[2] })
      end

      local move_maps = {
        ["]m"] = { move.goto_next_start, "@function.outer", "Next function start" },
        ["[m"] = { move.goto_previous_start, "@function.outer", "Prev function start" },
        ["]M"] = { move.goto_next_end, "@function.outer", "Next function end" },
        ["[M"] = { move.goto_previous_end, "@function.outer", "Prev function end" },
      }
      for lhs, spec in pairs(move_maps) do
        vim.keymap.set({ "n", "x", "o" }, lhs, function()
          spec[1](spec[2], "textobjects")
        end, { desc = spec[3] })
      end
    end,
  },
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    opts = {
      check_ts = true,
      ts_config = {
        lua = { "string", "source" },
        javascript = { "string", "template_string" },
      },
    },
    config = function(_, opts)
      require("nvim-autopairs").setup(opts)
      local cmp_autopairs = require("nvim-autopairs.completion.cmp")
      local ok, cmp = pcall(require, "cmp")
      if ok then
        cmp.event:on("confirm_done", cmp_autopairs.on_confirm_done())
      end
    end,
  },
  {
    "kylechui/nvim-surround",
    version = "*",
    event = "VeryLazy",
    opts = {},
  },
  {
    "numToStr/Comment.nvim",
    event = { "BufReadPost", "BufNewFile" },
    opts = {},
  },
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      signs = {
        add = { text = "▎" },
        change = { text = "▎" },
        delete = { text = "" },
        topdelete = { text = "" },
        changedelete = { text = "▎" },
        untracked = { text = "▎" },
      },
      signcolumn = true,
      numhl = false,
      linehl = false,
      word_diff = false,
      watch_gitdir = { interval = 1000, follow_files = true },
      current_line_blame = false,
      current_line_blame_opts = { delay = 500, virt_text_pos = "eol" },
      on_attach = function(bufnr)
        local gs = require("gitsigns")
        local function map(mode, lhs, rhs, desc)
          vim.keymap.set(mode, lhs, rhs, { buf = bufnr, desc = desc })
        end
        map("n", "]h", function()
          if vim.wo.diff then
            vim.cmd.normal({ "]c", bang = true })
          else
            gs.nav_hunk("next")
          end
        end, "Next git hunk")
        map("n", "[h", function()
          if vim.wo.diff then
            vim.cmd.normal({ "[c", bang = true })
          else
            gs.nav_hunk("prev")
          end
        end, "Prev git hunk")
        map("n", "<leader>gp", gs.preview_hunk, "Preview git hunk")
        map("n", "<leader>gb", gs.toggle_current_line_blame, "Toggle git blame")
        map("n", "<leader>gr", gs.reset_hunk, "Reset git hunk")
      end,
    },
  },
  {
    "folke/todo-comments.nvim",
    event = { "BufReadPost", "BufNewFile" },
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {},
  },
}
