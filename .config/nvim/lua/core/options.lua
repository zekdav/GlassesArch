local opt = vim.opt

opt.termguicolors = true

opt.guicursor = table.concat({
  "n-v-c:block",
  "i-ci:ver25-blinkwait600-blinkon500-blinkoff400",
  "r-cr:hor20-blinkwait600-blinkon500-blinkoff400",
  "o:hor50",
  "sm:block-blinkwait175-blinkoff150-blinkon175",
}, ",")

opt.number = true
opt.relativenumber = true
opt.numberwidth = 4
opt.cmdheight = 0
opt.laststatus = 3
opt.cursorline = true
opt.cursorlineopt = "number"
opt.signcolumn = "yes"
opt.colorcolumn = ""
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.smoothscroll = true
opt.wrap = false
opt.showmode = false
opt.pumheight = 10
opt.conceallevel = 0
opt.pumblend = 0
opt.winblend = 0

opt.fillchars = {
  eob = " ",
  vert = " ",
  vertleft = " ",
  vertright = " ",
  verthoriz = " ",
  horiz = " ",
  horizup = " ",
  horizdown = " ",
  diff = "╱",
  fold = " ",
  foldopen = "v",
  foldclose = ">",
  foldsep = " ",
  msgsep = " ",
  stl = " ",
  stlnc = " ",
}

opt.shortmess:append("sIWFc")

opt.tabstop = 4
opt.shiftwidth = 4
opt.softtabstop = 4
opt.expandtab = true
opt.autoindent = true
opt.smartindent = true

opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = true
opt.incsearch = true
opt.inccommand = "split"

opt.updatetime = 250
opt.timeoutlen = 400
opt.lazyredraw = false
opt.confirm = true
opt.jumpoptions = "view"

opt.completeopt = { "menu", "menuone", "noselect" }

opt.encoding = "utf-8"
opt.fileencoding = "utf-8"
opt.swapfile = false
opt.backup = false
opt.writebackup = false
opt.undofile = true

opt.splitright = true
opt.splitbelow = true
opt.mouse = "a"

opt.clipboard = "unnamedplus"

if vim.fn.has("wsl") == 1 or vim.env.WAYLAND_DISPLAY then
  vim.g.clipboard = {
    name = "wl-clipboard",
    copy = {
      ["+"] = "wl-copy --foreground --type text/plain",
      ["*"] = "wl-copy --foreground --type text/plain --primary",
    },
    paste = {
      ["+"] = function()
        return vim.fn.systemlist("wl-paste --no-newline 2>/dev/null || true")
      end,
      ["*"] = function()
        return vim.fn.systemlist("wl-paste --no-newline --primary 2>/dev/null || true")
      end,
    },
    cache_enabled = true,
  }
end
