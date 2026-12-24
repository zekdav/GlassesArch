return {
  {
    "nvim-telescope/telescope.nvim",
    branch = "0.1.x",
    cmd = "Telescope",
    dependencies = {
      "nvim-lua/plenary.nvim",
      {
        "nvim-telescope/telescope-fzf-native.nvim",
        build = "make",
        cond = function()
          return vim.fn.executable("make") == 1
        end,
      },
    },
    opts = function()
      local has_rg = vim.fn.executable("rg") == 1
      local has_fd = vim.fn.executable("fd") == 1

      local defaults = {
        prompt_prefix = "   ",
        selection_caret = " ❯ ",
        entry_prefix = "   ",
        path_display = { "smart" },
        sorting_strategy = "ascending",
        layout_strategy = "horizontal",
        layout_config = {
          horizontal = {
            prompt_position = "top",
            preview_width = 0.55,
          },
          width = 0.85,
          height = 0.80,
        },
        borderchars = { "─", "│", "─", "│", "╭", "╮", "╯", "╰" },
        file_ignore_patterns = {
          "node_modules",
          ".git/",
          "%.o",
          "%.a",
          "%.out",
          "%.class",
          "%.pdf",
          "%.mkv",
          "%.mp4",
          "%.zip",
        },
        mappings = {
          i = {
            ["<C-j>"] = "move_selection_next",
            ["<C-k>"] = "move_selection_previous",
            ["<Esc>"] = "close",
          },
          n = {
            ["q"] = "close",
          },
        },
      }

      local pickers = {}
      if has_fd then
        pickers.find_files = {
          find_command = { "fd", "--type", "f", "--strip-cwd-prefix", "--hidden", "--exclude", ".git" },
        }
      end

      if not has_rg then
        defaults.vimgrep_arguments = {
          "grep",
          "--recursive",
          "--line-number",
          "--with-filename",
          "--extended-regexp",
          "--ignore-case",
          "--color=never",
          "--exclude-dir=.git",
          "--exclude-dir=node_modules",
        }
        local make_entry = require("telescope.make_entry")
        pickers.live_grep = {
          entry_maker = make_entry.gen_from_vimgrep({ __inverted = true }),
        }
        pickers.grep_string = {
          entry_maker = make_entry.gen_from_vimgrep({ __inverted = true }),
        }
      end

      return {
        defaults = defaults,
        pickers = pickers,
      }
    end,
    config = function(_, opts)
      local telescope = require("telescope")
      telescope.setup(opts)
      pcall(telescope.load_extension, "fzf")
    end,
  },
}
