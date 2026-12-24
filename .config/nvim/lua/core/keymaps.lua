local map = function(modes, lhs, rhs, desc, extra)
  local opts = vim.tbl_extend("force", { noremap = true, silent = true, desc = desc }, extra or {})
  vim.keymap.set(modes, lhs, rhs, opts)
end

local function move_vertical(dir)
  local count = vim.v.count
  if count == 0 then
    vim.cmd.normal({ "g" .. dir, bang = true })
  elseif count > 5 then
    vim.cmd.normal({ "m'" .. count .. dir, bang = true })
  else
    vim.cmd.normal({ count .. dir, bang = true })
  end
end

map("n", "j", function()
  move_vertical("j")
end, "Down (smart count + jumplist)")
map("n", "k", function()
  move_vertical("k")
end, "Up (smart count + jumplist)")
map("x", "j", "gj", "Down visual line")
map("x", "k", "gk", "Up visual line")

map("n", "<C-h>", "<C-w>h", "Window left")
map("n", "<C-j>", "<C-w>j", "Window down")
map("n", "<C-k>", "<C-w>k", "Window up")
map("n", "<leader>wl", "<C-w>l", "Window right")

map("n", "<C-Up>", "<cmd>resize +2<CR>", "Resize up")
map("n", "<C-Down>", "<cmd>resize -2<CR>", "Resize down")
map("n", "<C-Left>", "<cmd>vertical resize -2<CR>", "Resize left")
map("n", "<C-Right>", "<cmd>vertical resize +2<CR>", "Resize right")

map("n", "<S-l>", "<cmd>bnext<CR>", "Buffer next")
map("n", "<S-h>", "<cmd>bprevious<CR>", "Buffer prev")

map("n", "<leader>bd", function()
  local cur = vim.api.nvim_get_current_buf()
  if vim.bo[cur].modified then
    local choice = vim.fn.confirm(("Save changes to %s?"):format(vim.fn.bufname(cur)), "&Yes\n&No\n&Cancel", 3)
    if choice == 1 then
      vim.cmd.write()
    elseif choice ~= 2 then
      return
    end
  end

  local listed = vim.tbl_filter(function(b)
    return b ~= cur and vim.bo[b].buflisted and vim.api.nvim_buf_is_valid(b)
  end, vim.api.nvim_list_bufs())

  if #listed > 0 then
    for _, win in ipairs(vim.fn.win_findbuf(cur)) do
      vim.api.nvim_win_set_buf(win, listed[#listed])
    end
  end
  pcall(vim.api.nvim_buf_delete, cur, { force = true })
end, "Buffer delete")

map("n", "<leader>bo", function()
  local cur = vim.api.nvim_get_current_buf()
  for _, b in ipairs(vim.api.nvim_list_bufs()) do
    if b ~= cur and vim.bo[b].buflisted and not vim.bo[b].modified then
      pcall(vim.api.nvim_buf_delete, b, { force = false })
    end
  end
end, "Delete other buffers")

map("i", "jk", "<ESC>", "Exit insert mode")
map("t", "<Esc><Esc>", [[<C-\><C-n>]], "Exit terminal mode")

map("n", "<leader>nh", "<cmd>nohlsearch<CR>", "Clear search highlight")
map("n", "<Esc>", "<cmd>nohlsearch<CR>", "Clear search highlight")
map("n", "[q", "<cmd>cprev<CR>zz", "Prev quickfix item")
map("n", "]q", "<cmd>cnext<CR>zz", "Next quickfix item")

map("n", "<Space><Space>", "<cmd>ToggleTerm direction=float<CR>", "Toggle terminal")
map({ "n", "t" }, "<C-\\>", "<cmd>ToggleTerm direction=float<CR>", "Toggle terminal")

map("n", "<leader>ff", "<cmd>Telescope find_files<CR>", "Find files")
map("n", "<leader>fg", "<cmd>Telescope live_grep<CR>", "Find grep")
map("n", "<leader>fb", "<cmd>Telescope buffers<CR>", "Find buffers")
map("n", "<leader>fr", "<cmd>Telescope oldfiles<CR>", "Find recent")
map("n", "<leader>fh", "<cmd>Telescope help_tags<CR>", "Find help")

map("n", "<leader>tt", function()
  require("core.themes").cycle()
end, "Cycle theme")
map("n", "<leader>th", function()
  require("core.themes").select()
end, "Select theme")
map("n", "<leader>t1", function()
  require("core.themes").set("minimal")
end, "Theme minimal")
map("n", "<leader>t2", function()
  require("core.themes").set("zek-monochrome")
end, "Theme zek-monochrome")
map("n", "<leader>t3", function()
  require("core.themes").set("poimandres")
end, "Theme poimandres")
map("n", "<leader>t4", function()
  require("core.themes").set("aura-dark")
end, "Theme aura-dark")

map("v", "<", "<gv", "Indent left")
map("v", ">", ">gv", "Indent right")

map("n", "<A-j>", "<cmd>m .+1<CR>==", "Move line down")
map("n", "<A-k>", "<cmd>m .-2<CR>==", "Move line up")
map("v", "<A-j>", ":m '>+1<CR>gv=gv", "Move selection down")
map("v", "<A-k>", ":m '<-2<CR>gv=gv", "Move selection up")

map("n", "<leader>dd", function()
  vim.diagnostic.setqflist()
end, "Diagnostics all")
map("n", "<leader>db", function()
  vim.diagnostic.setloclist()
end, "Diagnostics buffer")
map("n", "[e", function()
  vim.diagnostic.jump({ count = -1, severity = vim.diagnostic.severity.ERROR })
end, "Prev diagnostic error")
map("n", "]e", function()
  vim.diagnostic.jump({ count = 1, severity = vim.diagnostic.severity.ERROR })
end, "Next diagnostic error")

map("n", "<leader>uh", function()
  local enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = 0 })
  vim.lsp.inlay_hint.enable(not enabled, { bufnr = 0 })
  vim.notify("Inlay hints: " .. (not enabled and "ON" or "OFF"), vim.log.levels.INFO)
end, "Toggle inlay hints")
map("n", "<leader>uw", function()
  vim.wo.wrap = not vim.wo.wrap
  vim.notify("Word wrap: " .. (vim.wo.wrap and "ON" or "OFF"), vim.log.levels.INFO)
end, "Toggle word wrap")
map("n", "<leader>ud", function()
  local enabled = vim.diagnostic.is_enabled({ bufnr = 0 })
  vim.diagnostic.enable(not enabled, { bufnr = 0 })
  vim.notify("Diagnostics: " .. (not enabled and "ON" or "OFF"), vim.log.levels.INFO)
end, "Toggle diagnostics")

map({ "n", "v" }, "<leader>y", '"+y', "Copy to system clipboard")
map("n", "<leader>Y", '"+Y', "Copy line to system clipboard")
map({ "n", "v" }, "<leader>p", '"+p', "Paste from system clipboard")
map("v", "p", '"_dP', "Paste without overwriting register")
