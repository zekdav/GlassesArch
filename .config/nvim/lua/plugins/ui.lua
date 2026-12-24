local function build_lualine_config()
  local function resolve_username()
    local user = os.getenv("USER") or os.getenv("LOGNAME") or vim.env.USER or vim.env.USERNAME
    if user and user ~= "" then
      return user
    end
    local ok, pw = pcall(vim.uv.os_get_passwd)
    if ok and type(pw) == "table" and pw.username and pw.username ~= "" then
      return pw.username
    end
    return "user"
  end

  local current_user = resolve_username()
  local c = require("core.themes").lualine_palette()

  local pill_theme = {
    normal = {
      a = { fg = c.dark, bg = c.mode_norm, gui = "bold" },
      b = { fg = c.fg, bg = "NONE" },
      c = { fg = c.fg, bg = "NONE" },
    },
    insert = {
      a = { fg = c.dark, bg = c.mode_ins, gui = "bold" },
      b = { fg = c.fg, bg = "NONE" },
      c = { fg = c.fg, bg = "NONE" },
    },
    visual = {
      a = { fg = c.dark, bg = c.mode_vis, gui = "bold" },
      b = { fg = c.fg, bg = "NONE" },
      c = { fg = c.fg, bg = "NONE" },
    },
    command = {
      a = { fg = c.dark, bg = c.mode_cmd, gui = "bold" },
      b = { fg = c.fg, bg = "NONE" },
      c = { fg = c.fg, bg = "NONE" },
    },
    replace = {
      a = { fg = c.dark, bg = c.mode_rep, gui = "bold" },
      b = { fg = c.fg, bg = "NONE" },
      c = { fg = c.fg, bg = "NONE" },
    },
    terminal = {
      a = { fg = c.dark, bg = c.mode_cmd, gui = "bold" },
      b = { fg = c.fg, bg = "NONE" },
      c = { fg = c.fg, bg = "NONE" },
    },
    inactive = {
      a = { fg = c.fg, bg = "NONE" },
      b = { fg = c.fg, bg = "NONE" },
      c = { fg = c.fg, bg = "NONE" },
    },
  }

  return {
    options = {
      theme = pill_theme,
      globalstatus = true,
      component_separators = "",
      section_separators = "",
      disabled_filetypes = {
        statusline = { "neo-tree", "lazy", "mason" },
      },
    },
    sections = {
      lualine_a = {
        {
          "mode",
          icon = "",
          separator = { left = "", right = "" },
          padding = { left = 1, right = 1 },
        },
      },
      lualine_b = {
        {
          "filename",
          file_status = true,
          path = 0,
          symbols = { modified = " ●", readonly = " ", unnamed = "[No Name]" },
          padding = { left = 2, right = 1 },
        },
        {
          "diagnostics",
          sources = { "nvim_diagnostic" },
          symbols = { error = "󰅚 ", warn = "󰀪 ", info = "󰋽 ", hint = "󰠠 " },
        },
      },
      lualine_c = { "%=" },
      lualine_x = {
        {
          function()
            return " " .. current_user
          end,
          color = { fg = c.dark, bg = c.user_pill, gui = "bold" },
          separator = { left = "", right = "" },
          padding = { left = 1, right = 1 },
        },
        {
          function()
            return " "
          end,
          color = { bg = "NONE" },
          padding = 0,
        },
        {
          function()
            return string.format(" %d/%d", vim.fn.line("."), vim.fn.col("."))
          end,
          color = { fg = c.dark, bg = c.pos_pill, gui = "bold" },
          separator = { left = "", right = "" },
          padding = { left = 1, right = 1 },
        },
      },
      lualine_y = {},
      lualine_z = {},
    },
    inactive_sections = {
      lualine_a = { { "filename", separator = { left = "", right = "" } } },
      lualine_b = {},
      lualine_c = {},
      lualine_x = {},
      lualine_y = {},
      lualine_z = {},
    },
  }
end

return {
  {
    "nvim-lualine/lualine.nvim",
    event = "VimEnter",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      local lualine = require("lualine")
      lualine.setup(build_lualine_config())

      vim.api.nvim_create_autocmd("ColorScheme", {
        group = vim.api.nvim_create_augroup("LualineThemeSync", { clear = true }),
        callback = function()
          lualine.setup(build_lualine_config())
        end,
      })
    end,
  },

  {
    "rcarriga/nvim-notify",
    lazy = false,
    priority = 900,
    config = function()
      local notify = require("notify")
      notify.setup({
        timeout = 2500,
        render = "wrapped-compact",
        stages = "fade_in_slide_out",
        max_width = function()
          return math.floor(vim.o.columns * 0.45)
        end,
        max_height = function()
          return math.floor(vim.o.lines * 0.35)
        end,
        background_colour = "#16181D",
      })
      vim.notify = notify
    end,
  },

  {
    "folke/noice.nvim",
    event = "VeryLazy",
    dependencies = {
      "MunifTanjim/nui.nvim",
      "rcarriga/nvim-notify",
    },
    opts = {
      cmdline = {
        enabled = true,
        view = "cmdline_popup",
        opts = {
          position = { row = "40%", col = "50%" },
          size = { min_width = 60, width = "auto" },
          border = { style = "rounded", padding = { 0, 1 } },
        },
        format = {
          cmdline = { icon = "›" },
          search_down = { icon = " " },
          search_up = { icon = " " },
          filter = { icon = "$" },
          lua = { icon = "" },
          help = { icon = "?" },
        },
      },
      messages = { enabled = true },
      popupmenu = { enabled = true, backend = "nui" },
      notify = { enabled = true, view = "notify" },
      lsp = {
        progress = { enabled = true, view = "mini" },
        hover = { enabled = true },
        signature = { enabled = true },
        override = {
          ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
          ["vim.lsp.util.stylize_markdown"] = true,
          ["cmp.entry.get_documentation"] = true,
        },
      },
      routes = {
        { filter = { event = "msg_show", find = "written" }, opts = { skip = true } },
        { filter = { event = "msg_show", kind = "search_count" }, opts = { skip = true } },
      },
      presets = {
        bottom_search = false,
        command_palette = true,
        long_message_to_split = true,
        lsp_doc_border = true,
      },
    },
  },

  {
    "akinsho/bufferline.nvim",
    version = "*",
    event = "VimEnter",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
      options = {
        mode = "buffers",
        themable = true,
        numbers = "none",
        close_command = "bdelete! %d",
        right_mouse_command = "bdelete! %d",
        left_mouse_command = "buffer %d",
        diagnostics = "nvim_lsp",
        always_show_bufferline = false,
        auto_toggle_bufferline = true,
        show_buffer_close_icons = false,
        show_close_icon = false,
        separator_style = { " ", " " },
        indicator = {
          style = "icon",
          icon = "▎",
        },
        offsets = {
          {
            filetype = "neo-tree",
            text = "  EXPLORER",
            highlight = "Directory",
            text_align = "left",
            separator = false,
          },
        },
        color_icons = true,
      },
      highlights = {
        fill = { bg = "NONE" },
        background = { fg = "#6E7380", bg = "NONE" },
        buffer_visible = { fg = "#9BA0B4", bg = "NONE" },
        buffer_selected = { fg = "#DFE0EA", bg = "NONE", bold = true, italic = false },
        separator = { fg = "NONE", bg = "NONE" },
        separator_visible = { fg = "NONE", bg = "NONE" },
        separator_selected = { fg = "NONE", bg = "NONE" },
        indicator_selected = { fg = "#E85A84", bg = "NONE" },
        modified = { fg = "#E9D26C", bg = "NONE" },
        modified_visible = { fg = "#E9D26C", bg = "NONE" },
        modified_selected = { fg = "#E9D26C", bg = "NONE" },
        tab = { fg = "#6E7380", bg = "NONE" },
        tab_selected = { fg = "#DFE0EA", bg = "NONE", bold = true },
        tab_separator = { fg = "NONE", bg = "NONE" },
        tab_separator_selected = { fg = "NONE", bg = "NONE" },
        trunc_marker = { fg = "#6E7380", bg = "NONE" },
        offset_separator = { fg = "#2F3440", bg = "NONE" },
      },
    },
  },

  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      preset = "modern",
      delay = 400,
      icons = {
        mappings = true,
      },
      win = {
        border = "rounded",
        padding = { 1, 2 },
      },
      spec = {
        { "<leader>f", group = "Find" },
        { "<leader>t", group = "Theme" },
        { "<leader>b", group = "Buffer" },
        { "<leader>l", group = "LSP" },
        { "<leader>g", group = "Git" },
        { "<leader>d", group = "Diagnostics" },
        { "<leader>u", group = "UI / Toggle" },
        { "<leader>w", group = "Window" },
      },
    },
  },

  {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      indent = { char = "│", highlight = "IblIndent" },
      scope = { enabled = true, show_start = false, highlight = "IblScope" },
      exclude = {
        filetypes = {
          "help",
          "lazy",
          "mason",
          "neo-tree",
          "toggleterm",
          "notify",
          "noice",
          "checkhealth",
          "qf",
          "TelescopePrompt",
        },
      },
    },
  },

  {
    "stevearc/dressing.nvim",
    event = "VeryLazy",
    opts = {
      input = {
        border = "rounded",
        win_options = { winblend = 0 },
      },
      select = {
        border = "rounded",
        win_options = { winblend = 0 },
      },
    },
  },

  {
    "karb94/neoscroll.nvim",
    event = "VeryLazy",
    opts = {
      mappings = { "<C-u>", "<C-d>", "<C-b>", "<C-f>", "<C-y>", "<C-e>", "zt", "zz", "zb" },
      hide_cursor = false,
      stop_eof = true,
      respect_scrolloff = true,
      cursor_scrolls_alone = true,
      easing = "quadratic",
      duration_multiplier = 1.0,
      performance_mode = false,
    },
  },

  { "MunifTanjim/nui.nvim", lazy = true },

  {
    "rachartier/tiny-glimmer.nvim",
    event = "VeryLazy",
    priority = 10,
    opts = {
      enabled = true,
      disable_warnings = true,
      refresh_interval_ms = 16,
      transparency_color = "#16181D",
      default_animation = "fade",
      animations = {
        fade = {
          from_color = "#3A2732",
          to_color = "#16181D",
        },
        reverse_fade = {
          from_color = "#23333D",
          to_color = "#16181D",
        },
        pulse = {
          from_color = "#3A3424",
          to_color = "#16181D",
        },
      },
      overwrite = {
        auto_map = true,
        yank = {
          enabled = true,
          default_animation = "fade",
        },
        paste = {
          enabled = true,
          default_animation = "reverse_fade",
          paste_mapping = "p",
          Paste_mapping = "P",
        },
        undo = {
          enabled = true,
          default_animation = {
            name = "fade",
            settings = {
              from_color = "#3D2428",
              to_color = "#16181D",
            },
          },
          undo_mapping = "u",
        },
        redo = {
          enabled = true,
          default_animation = {
            name = "fade",
            settings = {
              from_color = "#24382A",
              to_color = "#16181D",
            },
          },
          redo_mapping = "<C-r>",
        },
        search = {
          enabled = true,
          default_animation = "pulse",
          next_mapping = "n",
          prev_mapping = "N",
        },
      },
    },
  },

  {
    "sphamba/smear-cursor.nvim",
    event = "VeryLazy",
    opts = {
      cursor_color = "#7EB7E6",
      transparent_bg_fallback_color = "#16181D",
      stiffness = 0.65,
      trailing_stiffness = 0.55,
      damping = 0.85,
      trailing_exponent = 0.1,
      distance_stop_animating = 0.5,
      min_horizontal_distance_smear = 2,
      min_vertical_distance_smear = 1,
      scroll_buffer_space = true,
      smear_between_buffers = true,
      smear_between_neighbor_lines = true,
      smear_insert_mode = true,
      use_floating_windows = true,
      legacy_computing_symbols_support = false,
      never_draw_over_target = false,
      filetypes_disabled = { "neo-tree", "lazy", "mason", "notify", "toggleterm" },
    },
  },

  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {
      search = {
        multi_window = true,
        forward = true,
        wrap = true,
      },
      jump = {
        autojump = true,
        pos = "start",
      },
      label = {
        uppercase = false,
        rainbow = {
          enabled = true,
          shade = 7,
        },
      },
      modes = {
        char = {
          enabled = true,
          jump_labels = true,
        },
      },
    },
    keys = {
      { "s", mode = { "n", "x", "o" }, function() require("flash").jump() end, desc = "Flash jump" },
      { "S", mode = { "n", "x", "o" }, function() require("flash").treesitter() end, desc = "Flash treesitter" },
      { "r", mode = "o", function() require("flash").remote() end, desc = "Flash remote" },
      { "<c-s>", mode = { "c" }, function() require("flash").toggle() end, desc = "Toggle flash search" },
    },
  },

  {
    "petertriho/nvim-scrollbar",
    branch = "v1",
    event = { "BufReadPost", "BufNewFile" },
    dependencies = { "lewis6991/gitsigns.nvim" },
    init = function()
      vim.g.scrollbar_v2_notice = false
    end,
    config = function()
      require("scrollbar").setup({
        show = true,
        show_in_active_only = false,
        set_highlights = true,
        folds = 1000,
        max_lines = false,
        hide_if_all_visible = true,
        throttle_ms = 100,
        handle = {
          text = " ",
          color = "#363B48",
          highlight = "ScrollbarHandle",
          hide_if_all_visible = true,
        },
        marks = {
          Search = { text = { "-", "=" }, priority = 0, color = "#E9D26C" },
          Error = { text = { "-", "=" }, priority = 1, color = "#D95555" },
          Warn = { text = { "-", "=" }, priority = 2, color = "#E39A65" },
          Info = { text = { "-", "=" }, priority = 3, color = "#7EB7E6" },
          Hint = { text = { "-", "=" }, priority = 4, color = "#94DD8E" },
          Misc = { text = { "-", "=" }, priority = 5, color = "#D895C7" },
          GitAdd = { text = "│", priority = 6, color = "#94DD8E" },
          GitChange = { text = "│", priority = 7, color = "#7EB7E6" },
          GitDelete = { text = "▸", priority = 8, color = "#E85A84" },
        },
        excluded_buftypes = { "terminal" },
        excluded_filetypes = { "prompt", "TelescopePrompt", "noice", "neo-tree", "notify", "lazy", "mason" },
        autocmd = {
          render = {
            "BufWinEnter",
            "TabEnter",
            "TermEnter",
            "WinEnter",
            "CmdwinLeave",
            "TextChanged",
            "VimResized",
            "WinScrolled",
          },
          clear = { "BufWinLeave", "TabLeave", "TermLeave", "WinLeave" },
        },
        handlers = {
          cursor = true,
          diagnostic = true,
          gitsigns = true,
          handle = true,
          search = false,
        },
      })
      require("scrollbar.handlers.gitsigns").setup()
    end,
  },
}
