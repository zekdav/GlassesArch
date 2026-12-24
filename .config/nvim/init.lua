vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0

local mason_bin = vim.fn.stdpath("data") .. "/mason/bin"
if vim.uv.fs_stat(mason_bin) and not (vim.env.PATH or ""):find(mason_bin, 1, true) then
  vim.env.PATH = mason_bin .. ":" .. (vim.env.PATH or "")
end

vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("core.options")
require("core.lazy")
require("core.keymaps")
require("core.autocmds")
