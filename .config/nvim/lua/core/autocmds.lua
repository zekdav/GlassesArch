local augroup = vim.api.nvim_create_augroup
local autocmd = vim.api.nvim_create_autocmd

do
  local ns = vim.api.nvim_create_namespace("typing_anim")
  local uv = vim.uv
  local timer = uv.new_timer()
  local active_buf = nil

  vim.api.nvim_set_hl(0, "TypingPop", { fg = "#ffffff", bold = false })

  local function is_printable(char)
    if not char or char == "" then
      return false
    end
    local b = char:byte(1)
    return (b >= 32 and b < 127) or b >= 0xC0
  end

  local function utf8_char_start(line, end_col_0)
    local idx = end_col_0
    local min_idx = math.max(1, end_col_0 - 3)
    while idx > min_idx do
      local b = line:byte(idx)
      if not b or bit.band(b, 0xC0) ~= 0x80 then
        break
      end
      idx = idx - 1
    end
    return idx - 1
  end

  vim.on_key(function(key)
    local mode = vim.api.nvim_get_mode().mode
    if mode ~= "i" and mode ~= "ic" then
      return
    end
    if not is_printable(key) then
      return
    end

    vim.schedule(function()
      local bufnr = vim.api.nvim_get_current_buf()
      if not vim.api.nvim_buf_is_valid(bufnr) then
        return
      end
      if vim.bo[bufnr].buftype ~= "" or not vim.bo[bufnr].modifiable then
        return
      end

      local ok, cur = pcall(vim.api.nvim_win_get_cursor, 0)
      if not ok then
        return
      end

      local row = cur[1] - 1
      local end_col = cur[2]
      if end_col <= 0 then
        return
      end

      local line = vim.api.nvim_buf_get_lines(bufnr, row, row + 1, false)[1]
      if not line or end_col > #line then
        return
      end

      local start_col = utf8_char_start(line, end_col)
      if start_col < 0 or start_col >= end_col then
        return
      end

      if active_buf and vim.api.nvim_buf_is_valid(active_buf) then
        vim.api.nvim_buf_clear_namespace(active_buf, ns, 0, -1)
      end
      active_buf = bufnr

      pcall(vim.api.nvim_buf_set_extmark, bufnr, ns, row, start_col, {
        end_col = end_col,
        hl_group = "TypingPop",
        priority = 300,
      })

      timer:stop()
      timer:start(60, 0, vim.schedule_wrap(function()
        if vim.api.nvim_buf_is_valid(bufnr) then
          vim.api.nvim_buf_clear_namespace(bufnr, ns, 0, -1)
        end
      end))
    end)
  end, ns)
end

local general_group = augroup("GeneralAutocmds", { clear = true })
local yank_group = augroup("YankHighlight", { clear = true })
local tree_group = augroup("NeoTreeStartup", { clear = true })
local theme_group = augroup("ThemeTransparency", { clear = true })

autocmd({ "VimEnter", "ColorScheme" }, {
  group = theme_group,
  callback = function(event)
    if event.event == "ColorScheme" and (event.match == "minimal" or event.match == "minimal-base16") then
      vim.g.colors_name = event.match
    end
    require("core.themes").apply_highlights()
  end,
})

autocmd("FileType", {
  group = theme_group,
  pattern = "neo-tree",
  callback = function()
    vim.opt_local.winhighlight =
      "Normal:NeoTreeNormal,NormalNC:NeoTreeNormalNC,EndOfBuffer:NeoTreeEndOfBuffer,WinSeparator:NeoTreeWinSeparator"
  end,
})

autocmd("VimEnter", {
  group = tree_group,
  once = true,
  callback = function(event)
    if #vim.api.nvim_list_uis() == 0 then
      return
    end

    local target = event.file
    if target ~= "" and vim.fn.isdirectory(target) == 1 then
      local dir_buf = event.buf ~= 0 and event.buf or vim.api.nvim_get_current_buf()
      vim.cmd.cd(target)
      require("neo-tree.command").execute({
        action = "focus",
        source = "filesystem",
        position = "right",
        dir = target,
      })
      vim.schedule(function()
        if vim.api.nvim_buf_is_valid(dir_buf) and vim.api.nvim_buf_get_name(dir_buf) == target then
          vim.bo[dir_buf].buflisted = false
          pcall(vim.api.nvim_buf_delete, dir_buf, { force = true })
        end
      end)
      return
    end

    if vim.fn.argc() == 0 then
      local buf = vim.api.nvim_get_current_buf()
      local is_empty = vim.api.nvim_buf_get_name(buf) == ""
        and vim.bo[buf].buftype == ""
        and vim.api.nvim_buf_line_count(buf) <= 1
        and (vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1] or "") == ""
      if is_empty then
        pcall(function()
          require("neo-tree.command").execute({
            action = "show",
            source = "filesystem",
            position = "right",
          })
        end)
      end
    end
  end,
})

autocmd("BufReadPost", {
  group = general_group,
  callback = function(event)
    if vim.bo[event.buf].buftype ~= "" or vim.api.nvim_buf_get_name(event.buf) == "" then
      return
    end
    for _, b in ipairs(vim.api.nvim_list_bufs()) do
      if b ~= event.buf and vim.api.nvim_buf_is_valid(b) and vim.bo[b].buflisted then
        local is_empty_unnamed = vim.api.nvim_buf_get_name(b) == ""
          and vim.bo[b].buftype == ""
          and not vim.bo[b].modified
          and vim.api.nvim_buf_line_count(b) <= 1
          and (vim.api.nvim_buf_get_lines(b, 0, 1, false)[1] or "") == ""
        if is_empty_unnamed and #vim.fn.win_findbuf(b) == 0 then
          pcall(vim.api.nvim_buf_delete, b, { force = false })
        end
      end
    end
  end,
})

autocmd("TextYankPost", {
  group = yank_group,
  callback = function()
    if not package.loaded["tiny-glimmer"] then
      vim.hl.hl_op({ higroup = "Visual", timeout = 180 })
    end
  end,
})

autocmd("BufReadPost", {
  group = general_group,
  callback = function(event)
    local exclude = { gitcommit = true, gitrebase = true }
    if exclude[vim.bo[event.buf].filetype] or vim.bo[event.buf].buftype ~= "" then
      return
    end
    local mark = vim.api.nvim_buf_get_mark(event.buf, '"')
    local lcount = vim.api.nvim_buf_line_count(event.buf)
    if mark[1] > 0 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

autocmd("FileType", {
  group = general_group,
  pattern = {
    "help",
    "man",
    "qf",
    "notify",
    "lspinfo",
    "checkhealth",
    "startuptime",
    "query",
    "gitsigns-blame",
    "tsplayground",
  },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<CR>", { buf = event.buf, silent = true, desc = "Close window" })
  end,
})

autocmd("VimResized", {
  group = general_group,
  callback = function()
    local current_tab = vim.fn.tabpagenr()
    vim.cmd("tabdo wincmd =")
    vim.cmd("tabnext " .. current_tab)
  end,
})

autocmd({ "FocusGained", "TermClose", "TermLeave" }, {
  group = general_group,
  callback = function()
    if vim.o.buftype ~= "nofile" then
      vim.cmd("checktime")
    end
  end,
})

autocmd("BufWritePre", {
  group = general_group,
  callback = function(event)
    if event.match:match("^%w%w+:[\\/][\\/]") then
      return
    end
    local file = vim.uv.fs_realpath(event.match) or event.match
    vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")

    local buf = event.buf
    local ft = vim.bo[buf].filetype
    if vim.bo[buf].buftype ~= "" or not vim.bo[buf].modifiable then
      return
    end
    if ft == "markdown" or ft == "diff" or ft == "gitcommit" then
      return
    end
    local view = vim.fn.winsaveview()
    vim.cmd([[silent! keeppatterns %s/\s\+$//e]])
    vim.fn.winrestview(view)
  end,
})

autocmd({ "QuitPre", "VimLeavePre" }, {
  group = augroup("FastExitOnQuit", { clear = true }),
  callback = function()
    pcall(function()
      if package.loaded["smear_cursor"] then
        require("smear_cursor").enabled = false
      end
    end)
    pcall(function()
      if package.loaded["notify"] then
        require("notify").dismiss({ silent = true, pending = false })
      end
    end)
  end,
})
