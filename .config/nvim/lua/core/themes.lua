local M = {}

local themes = { "minimal", "zek-monochrome", "poimandres", "aura-dark" }
local default_theme = "minimal"
local current_index = 1

local minimal_palette = {
  none = "NONE",
  fg = "#DFE0EA",
  fg_dim = "#9BA0B4",
  fg_muted = "#6E7380",
  fg_gutter = "#5C6378",
  fg_above = "#727894",
  fg_below = "#658877",
  comment = "#5C637A",
  dark = "#16181D",
  surface = "#1E2026",
  visual = "#2B2F3D",
  border = "#363B48",
  sep = "#2F3440",
  indent = "#2A2E39",
  scope = "#51596F",
  red = "#E85A84",
  err = "#D95555",
  green = "#94DD8E",
  blue = "#7EB7E6",
  orange = "#E0828D",
  warn = "#E39A65",
  pink = "#D895C7",
  yellow = "#E9D26C",
  punc = "#7B8192",
}

local zek_palette = {
  mode_norm = "#c27a7a",
  mode_ins = "#8aaa7a",
  mode_vis = "#9a7a9a",
  mode_cmd = "#c49a6c",
  mode_rep = "#b86060",
  user_pill = "#c27a7a",
  pos_pill = "#8aaa7a",
  dark = "#121218",
  fg = "#c5c0b8",
  sep = "#3a3a44",
  border = "#3a3a44",
  fg_gutter = "#555868",
  fg_above = "#7a6fa0",
  fg_below = "#6a9070",
  fg_bright = "#ffffff",
  fg_dim = "#8a8c8b",
  accent = "#c27a7a",
  inlay = "#636672",
  term_border = "#7a8a9a",
}

local function hl(group, opts)
  vim.api.nvim_set_hl(0, group, opts)
end

local function clear_bg(group)
  local ok, existing = pcall(vim.api.nvim_get_hl, 0, { name = group, link = false })
  if ok and type(existing) == "table" and not vim.tbl_isempty(existing) then
    existing.bg = nil
    existing.ctermbg = nil
    hl(group, existing)
  end
end

local function apply_common_transparency()
  local transparent_groups = {
    "Normal",
    "NormalNC",
    "SignColumn",
    "FoldColumn",
    "EndOfBuffer",
    "CursorLine",
    "CursorColumn",
    "CursorLineSign",
    "CursorLineFold",
    "ColorColumn",
    "StatusLine",
    "StatusLineNC",
    "StatusLineTerm",
    "StatusLineTermNC",
    "TabLine",
    "TabLineFill",
    "TabLineSel",
    "MsgArea",
    "MsgSeparator",
    "WinBar",
    "WinBarNC",
    "NeoTreeNormal",
    "NeoTreeNormalNC",
    "NeoTreeEndOfBuffer",
    "BufferLineFill",
    "BufferLineBackground",
    "BufferLineBuffer",
    "BufferLineBufferVisible",
    "BufferLineBufferSelected",
    "BufferLineTab",
    "BufferLineTabSelected",
    "BufferLineSeparator",
    "BufferLineSeparatorSelected",
    "BufferLineSeparatorVisible",
    "BufferLineModified",
    "BufferLineModifiedVisible",
    "BufferLineModifiedSelected",
    "ToggleTermNormal",
    "ToggleTermBorder",
    "@none",
  }

  for _, group in ipairs(transparent_groups) do
    clear_bg(group)
  end

  for _, group in ipairs({
    "DiagnosticSignError",
    "DiagnosticSignWarn",
    "DiagnosticSignInfo",
    "DiagnosticSignHint",
    "GitSignsAdd",
    "GitSignsChange",
    "GitSignsDelete",
    "GitSignsChangedelete",
    "GitSignsTopdelete",
    "GitSignsUntracked",
  }) do
    clear_bg(group)
  end

  for _, name in ipairs(vim.fn.getcompletion("BufferLineDevIcon", "highlight")) do
    clear_bg(name)
  end
end

local function apply_minimal_polish()
  local p = minimal_palette

  hl("Normal", { fg = p.fg, bg = p.none })
  hl("NormalNC", { fg = p.fg, bg = p.none })
  hl("SignColumn", { bg = p.none })
  hl("FoldColumn", { fg = p.fg_gutter, bg = p.none })
  hl("Folded", { fg = p.fg_muted, bg = p.none, italic = true })
  hl("EndOfBuffer", { fg = p.none, bg = p.none })
  hl("CursorLine", { bg = p.none })
  hl("CursorColumn", { bg = p.none })
  hl("CursorLineSign", { bg = p.none })
  hl("CursorLineFold", { bg = p.none })
  hl("ColorColumn", { bg = p.none })

  hl("LineNr", { fg = p.fg_gutter, bg = p.none })
  hl("LineNrAbove", { fg = p.fg_above, bg = p.none })
  hl("LineNrBelow", { fg = p.fg_below, bg = p.none })
  hl("CursorLineNr", { fg = p.fg, bg = p.none, bold = true })

  hl("WinSeparator", { fg = p.sep, bg = p.none })
  hl("VertSplit", { fg = p.sep, bg = p.none })
  hl("StatusLine", { fg = p.fg_dim, bg = p.none })
  hl("StatusLineNC", { fg = p.fg_gutter, bg = p.none })
  hl("StatusLineTerm", { fg = p.fg_dim, bg = p.none })
  hl("StatusLineTermNC", { fg = p.fg_gutter, bg = p.none })
  hl("TabLine", { fg = p.fg_muted, bg = p.none })
  hl("TabLineFill", { fg = p.fg_muted, bg = p.none })
  hl("TabLineSel", { fg = p.fg, bg = p.none, bold = true })
  hl("WinBar", { fg = p.fg_dim, bg = p.none })
  hl("WinBarNC", { fg = p.fg_gutter, bg = p.none })
  hl("MsgArea", { fg = p.fg, bg = p.none })
  hl("MsgSeparator", { fg = p.none, bg = p.none })

  hl("NonText", { fg = p.indent, bg = p.none })
  hl("SpecialKey", { fg = p.indent, bg = p.none })
  hl("Whitespace", { fg = p.indent, bg = p.none })
  hl("Conceal", { fg = p.fg_muted, bg = p.none })

  hl("NormalFloat", { fg = p.fg, bg = p.dark })
  hl("FloatBorder", { fg = p.border, bg = p.dark })
  hl("FloatTitle", { fg = p.fg, bg = p.dark, bold = true })
  hl("Pmenu", { fg = p.fg, bg = p.dark })
  hl("PmenuSel", { fg = p.fg, bg = p.visual, bold = true })
  hl("PmenuSbar", { bg = p.dark })
  hl("PmenuThumb", { bg = p.border })
  hl("WildMenu", { fg = p.fg, bg = p.visual, bold = true })

  hl("Visual", { bg = p.visual })
  hl("VisualNOS", { bg = p.visual })
  hl("Search", { fg = p.dark, bg = p.yellow, bold = true })
  hl("IncSearch", { fg = p.dark, bg = p.red, bold = true })
  hl("CurSearch", { fg = p.dark, bg = p.red, bold = true })
  hl("Substitute", { fg = p.dark, bg = p.orange, bold = true })
  hl("MatchParen", { fg = p.yellow, bg = p.surface, bold = true, underline = true })

  hl("Comment", { fg = p.comment, italic = true })
  hl("Delimiter", { fg = p.punc })
  hl("Operator", { fg = p.fg_dim })
  hl("Error", { fg = p.err, bg = p.none, bold = true })
  hl("ErrorMsg", { fg = p.err, bg = p.none, bold = true })
  hl("WarningMsg", { fg = p.warn, bg = p.none })
  hl("Todo", { fg = p.yellow, bg = p.none, bold = true })
  hl("Title", { fg = p.fg, bold = true })
  hl("Directory", { fg = p.blue, bold = true })
  hl("Question", { fg = p.green })
  hl("MoreMsg", { fg = p.green })

  hl("@none", { bg = p.none })
  hl("@error", { fg = p.err, bg = p.none })
  hl("@comment", { link = "Comment" })
  hl("@comment.documentation", { fg = p.comment, italic = true })
  hl("@comment.todo", { fg = p.dark, bg = p.yellow, bold = true })
  hl("@comment.note", { fg = p.dark, bg = p.blue, bold = true })
  hl("@comment.warning", { fg = p.dark, bg = p.warn, bold = true })
  hl("@comment.error", { fg = p.dark, bg = p.err, bold = true })

  hl("@variable", { fg = p.fg })
  hl("@variable.builtin", { fg = p.pink })
  hl("@variable.parameter", { fg = p.fg_dim, italic = true })
  hl("@variable.member", { fg = p.fg })

  hl("@constant", { fg = p.pink })
  hl("@constant.builtin", { fg = p.orange })
  hl("@constant.macro", { fg = p.blue })
  hl("@module", { fg = p.blue })
  hl("@module.builtin", { fg = p.blue, italic = true })
  hl("@label", { fg = p.red })

  hl("@string", { fg = p.yellow, bg = p.none })
  hl("@string.documentation", { fg = p.yellow, bg = p.none })
  hl("@string.regexp", { fg = p.yellow, bg = p.none })
  hl("@string.escape", { fg = p.green, bg = p.none })
  hl("@string.special", { fg = p.orange, bg = p.none })
  hl("@string.special.url", { fg = p.blue, underline = true })
  hl("@character", { fg = p.yellow, bg = p.none })
  hl("@character.special", { fg = p.orange, bg = p.none })

  hl("@boolean", { fg = p.orange })
  hl("@number", { fg = p.orange })
  hl("@number.float", { fg = p.orange })

  hl("@type", { fg = p.blue })
  hl("@type.builtin", { fg = p.blue, italic = true })
  hl("@type.definition", { fg = p.blue })
  hl("@attribute", { fg = p.yellow })
  hl("@attribute.builtin", { fg = p.pink })
  hl("@property", { fg = p.fg_dim })

  hl("@function", { fg = p.green })
  hl("@function.builtin", { fg = p.green, italic = true })
  hl("@function.call", { fg = p.green })
  hl("@function.macro", { fg = p.blue })
  hl("@function.method", { fg = p.green })
  hl("@function.method.call", { fg = p.green })
  hl("@constructor", { fg = p.blue })

  hl("@operator", { fg = p.fg_dim })
  hl("@keyword", { fg = p.red })
  hl("@keyword.coroutine", { fg = p.red })
  hl("@keyword.function", { fg = p.red })
  hl("@keyword.operator", { fg = p.red })
  hl("@keyword.import", { fg = p.blue })
  hl("@keyword.type", { fg = p.red })
  hl("@keyword.modifier", { fg = p.red })
  hl("@keyword.repeat", { fg = p.red })
  hl("@keyword.return", { fg = p.red })
  hl("@keyword.exception", { fg = p.red })
  hl("@keyword.conditional", { fg = p.red })
  hl("@keyword.directive", { fg = p.blue })

  hl("@punctuation.delimiter", { fg = p.punc, bg = p.none })
  hl("@punctuation.bracket", { fg = p.punc, bg = p.none })
  hl("@punctuation.special", { fg = p.orange, bg = p.none })

  hl("@tag", { fg = p.red })
  hl("@tag.attribute", { fg = p.yellow, italic = true })
  hl("@tag.delimiter", { fg = p.punc })

  hl("@markup.heading", { fg = p.fg, bold = true })
  hl("@markup.italic", { italic = true })
  hl("@markup.strong", { bold = true })
  hl("@markup.strikethrough", { strikethrough = true })
  hl("@markup.underline", { underline = true })
  hl("@markup.link", { fg = p.blue, underline = true })
  hl("@markup.link.label", { fg = p.pink })
  hl("@markup.link.url", { fg = p.blue, underline = true })
  hl("@markup.raw", { fg = p.yellow })
  hl("@markup.list", { fg = p.red })

  hl("@lsp.type.namespace", { link = "@module" })
  hl("@lsp.type.type", { link = "@type" })
  hl("@lsp.type.class", { link = "@type" })
  hl("@lsp.type.enum", { link = "@type" })
  hl("@lsp.type.interface", { link = "@type" })
  hl("@lsp.type.struct", { link = "@type" })
  hl("@lsp.type.typeParameter", { fg = p.pink })
  hl("@lsp.type.parameter", { link = "@variable.parameter" })
  hl("@lsp.type.variable", { link = "@variable" })
  hl("@lsp.type.property", { link = "@property" })
  hl("@lsp.type.enumMember", { fg = p.orange })
  hl("@lsp.type.function", { link = "@function" })
  hl("@lsp.type.method", { link = "@function.method" })
  hl("@lsp.type.macro", { link = "@constant.macro" })
  hl("@lsp.type.decorator", { link = "@attribute" })
  hl("@lsp.type.keyword", { link = "@keyword" })
  hl("@lsp.type.string", { link = "@string" })
  hl("@lsp.mod.deprecated", { strikethrough = true })

  hl("DiagnosticError", { fg = p.err })
  hl("DiagnosticWarn", { fg = p.warn })
  hl("DiagnosticInfo", { fg = p.blue })
  hl("DiagnosticHint", { fg = p.green })
  hl("DiagnosticSignError", { fg = p.err, bg = p.none })
  hl("DiagnosticSignWarn", { fg = p.warn, bg = p.none })
  hl("DiagnosticSignInfo", { fg = p.blue, bg = p.none })
  hl("DiagnosticSignHint", { fg = p.green, bg = p.none })
  hl("DiagnosticFloatingError", { fg = p.err, bg = p.dark })
  hl("DiagnosticFloatingWarn", { fg = p.warn, bg = p.dark })
  hl("DiagnosticFloatingInfo", { fg = p.blue, bg = p.dark })
  hl("DiagnosticFloatingHint", { fg = p.green, bg = p.dark })
  hl("DiagnosticVirtualTextError", { fg = "#C86767", bg = p.none, italic = true })
  hl("DiagnosticVirtualTextWarn", { fg = "#C48A5A", bg = p.none, italic = true })
  hl("DiagnosticVirtualTextInfo", { fg = "#6E9BC2", bg = p.none, italic = true })
  hl("DiagnosticVirtualTextHint", { fg = "#74B070", bg = p.none, italic = true })
  hl("DiagnosticUnderlineError", { sp = p.err, undercurl = true })
  hl("DiagnosticUnderlineWarn", { sp = p.warn, undercurl = true })
  hl("DiagnosticUnderlineInfo", { sp = p.blue, undercurl = true })
  hl("DiagnosticUnderlineHint", { sp = p.green, undercurl = true })

  hl("LspInlayHint", { fg = p.comment, bg = p.none, italic = true })
  hl("LspCodeLens", { fg = p.comment, bg = p.none, italic = true })
  hl("LspCodeLensSeparator", { fg = p.border, bg = p.none })
  hl("LspSignatureActiveParameter", { fg = p.yellow, bold = true, underline = true })
  hl("LspReferenceText", { bg = "#232631" })
  hl("LspReferenceRead", { bg = "#232631" })
  hl("LspReferenceWrite", { bg = "#2A2430" })

  hl("GitSignsAdd", { fg = p.green, bg = p.none })
  hl("GitSignsChange", { fg = p.blue, bg = p.none })
  hl("GitSignsDelete", { fg = p.red, bg = p.none })
  hl("DiffAdd", { bg = "#1A291E" })
  hl("DiffChange", { bg = "#1B2330" })
  hl("DiffDelete", { fg = p.err, bg = "#2A1B20" })
  hl("DiffText", { bg = "#263347" })

  hl("IblIndent", { fg = p.indent, bg = p.none })
  hl("IblScope", { fg = p.scope, bg = p.none })

  hl("NeoTreeNormal", { fg = p.fg, bg = p.none })
  hl("NeoTreeNormalNC", { fg = p.fg_dim, bg = p.none })
  hl("NeoTreeEndOfBuffer", { fg = p.none, bg = p.none })
  hl("NeoTreeWinSeparator", { fg = p.sep, bg = p.none })
  hl("NeoTreeCursorLine", { bg = "#22252F" })
  hl("NeoTreeTabActive", { fg = p.fg, bg = p.surface, bold = true })
  hl("NeoTreeTabInactive", { fg = p.fg_muted, bg = p.none })
  hl("NeoTreeTabSeparatorActive", { fg = p.sep, bg = p.none })
  hl("NeoTreeTabSeparatorInactive", { fg = p.sep, bg = p.none })
  hl("NeoTreeRootName", { fg = p.fg, bold = true })
  hl("NeoTreeFileName", { fg = p.fg })
  hl("NeoTreeDirectoryName", { fg = p.blue, bold = true })
  hl("NeoTreeDirectoryIcon", { fg = p.blue })
  hl("NeoTreeGitAdded", { fg = p.green })
  hl("NeoTreeGitModified", { fg = p.warn })
  hl("NeoTreeGitDeleted", { fg = p.err })
  hl("NeoTreeGitUntracked", { fg = p.pink })
  hl("NeoTreeIndentMarker", { fg = p.indent })
  hl("NeoTreeExpander", { fg = p.fg_gutter })

  hl("BufferLineFill", { bg = p.none })
  hl("BufferLineBackground", { fg = p.fg_muted, bg = p.none })
  hl("BufferLineBuffer", { fg = p.fg_muted, bg = p.none })
  hl("BufferLineBufferVisible", { fg = p.fg_dim, bg = p.none })
  hl("BufferLineBufferSelected", { fg = p.fg, bg = p.none, bold = true })
  hl("BufferLineTab", { fg = p.fg_muted, bg = p.none })
  hl("BufferLineTabSelected", { fg = p.fg, bg = p.none, bold = true })
  hl("BufferLineTabClose", { fg = p.err, bg = p.none })
  hl("BufferLineIndicatorSelected", { fg = p.red, bg = p.none })
  hl("BufferLineIndicatorVisible", { fg = p.none, bg = p.none })
  hl("BufferLineModified", { fg = p.yellow, bg = p.none })
  hl("BufferLineModifiedVisible", { fg = p.yellow, bg = p.none })
  hl("BufferLineModifiedSelected", { fg = p.yellow, bg = p.none })
  hl("BufferLineSeparator", { fg = p.none, bg = p.none })
  hl("BufferLineSeparatorSelected", { fg = p.none, bg = p.none })
  hl("BufferLineSeparatorVisible", { fg = p.none, bg = p.none })
  hl("BufferLineOffsetSeparator", { fg = p.sep, bg = p.none })
  for _, name in ipairs(vim.fn.getcompletion("BufferLineDevIcon", "highlight")) do
    clear_bg(name)
  end

  hl("TelescopeNormal", { fg = p.fg, bg = p.dark })
  hl("TelescopeBorder", { fg = p.border, bg = p.dark })
  hl("TelescopeTitle", { fg = p.fg, bg = p.dark, bold = true })
  hl("TelescopePromptNormal", { fg = p.fg, bg = p.dark })
  hl("TelescopePromptBorder", { fg = p.border, bg = p.dark })
  hl("TelescopePromptTitle", { fg = p.red, bg = p.dark, bold = true })
  hl("TelescopePromptPrefix", { fg = p.red, bg = p.dark })
  hl("TelescopePromptCounter", { fg = p.fg_muted, bg = p.dark })
  hl("TelescopeResultsNormal", { fg = p.fg, bg = p.dark })
  hl("TelescopeResultsBorder", { fg = p.border, bg = p.dark })
  hl("TelescopeResultsTitle", { fg = p.fg_muted, bg = p.dark })
  hl("TelescopePreviewNormal", { fg = p.fg, bg = p.dark })
  hl("TelescopePreviewBorder", { fg = p.border, bg = p.dark })
  hl("TelescopePreviewTitle", { fg = p.green, bg = p.dark, bold = true })
  hl("TelescopeSelection", { fg = p.fg, bg = p.visual, bold = true })
  hl("TelescopeSelectionCaret", { fg = p.red, bg = p.visual })
  hl("TelescopeMultiSelection", { fg = p.yellow })
  hl("TelescopeMultiIcon", { fg = p.red })
  hl("TelescopeMatching", { fg = p.yellow, bold = true })

  hl("WhichKey", { fg = p.red })
  hl("WhichKeyGroup", { fg = p.blue })
  hl("WhichKeyDesc", { fg = p.fg })
  hl("WhichKeySeparator", { fg = p.fg_gutter })
  hl("WhichKeyValue", { fg = p.fg_muted })
  hl("WhichKeyNormal", { fg = p.fg, bg = p.dark })
  hl("WhichKeyFloat", { bg = p.dark })
  hl("WhichKeyBorder", { fg = p.border, bg = p.dark })

  hl("CmpItemAbbr", { fg = p.fg })
  hl("CmpItemAbbrDeprecated", { fg = p.fg_gutter, strikethrough = true })
  hl("CmpItemAbbrMatch", { fg = p.blue, bold = true })
  hl("CmpItemAbbrMatchFuzzy", { fg = p.blue })
  hl("CmpItemMenu", { fg = p.fg_muted, italic = true })
  hl("CmpItemKindText", { fg = p.fg_muted })
  hl("CmpItemKindMethod", { fg = p.green })
  hl("CmpItemKindFunction", { fg = p.green })
  hl("CmpItemKindConstructor", { fg = p.blue })
  hl("CmpItemKindField", { fg = p.fg_dim })
  hl("CmpItemKindVariable", { fg = p.pink })
  hl("CmpItemKindClass", { fg = p.blue })
  hl("CmpItemKindInterface", { fg = p.blue })
  hl("CmpItemKindModule", { fg = p.blue })
  hl("CmpItemKindProperty", { fg = p.fg_dim })
  hl("CmpItemKindUnit", { fg = p.orange })
  hl("CmpItemKindValue", { fg = p.orange })
  hl("CmpItemKindEnum", { fg = p.blue })
  hl("CmpItemKindKeyword", { fg = p.red })
  hl("CmpItemKindSnippet", { fg = p.pink })
  hl("CmpItemKindColor", { fg = p.orange })
  hl("CmpItemKindFile", { fg = p.blue })
  hl("CmpItemKindReference", { fg = p.pink })
  hl("CmpItemKindFolder", { fg = p.blue })
  hl("CmpItemKindEnumMember", { fg = p.orange })
  hl("CmpItemKindConstant", { fg = p.pink })
  hl("CmpItemKindStruct", { fg = p.blue })
  hl("CmpItemKindEvent", { fg = p.pink })
  hl("CmpItemKindOperator", { fg = p.fg_dim })
  hl("CmpItemKindTypeParameter", { fg = p.pink })

  hl("NoiceCmdline", { fg = p.fg, bg = p.dark })
  hl("NoiceCmdlinePopup", { fg = p.fg, bg = p.dark })
  hl("NoiceCmdlinePopupBorder", { fg = p.border, bg = p.dark })
  hl("NoiceCmdlinePopupTitle", { fg = p.yellow, bg = p.dark, bold = true })
  hl("NoiceCmdlineIcon", { fg = p.red })
  hl("NoiceCmdlineIconSearch", { fg = p.yellow })
  hl("NoicePopup", { fg = p.fg, bg = p.dark })
  hl("NoicePopupBorder", { fg = p.border, bg = p.dark })
  hl("NoiceConfirm", { fg = p.fg, bg = p.dark })
  hl("NoiceConfirmBorder", { fg = p.border, bg = p.dark })
  hl("NoiceMini", { fg = p.fg, bg = p.dark })
  hl("NoiceFormatProgressDone", { fg = p.dark, bg = p.green })
  hl("NoiceFormatProgressTodo", { fg = p.fg_muted, bg = p.surface })
  hl("NoiceLspProgressTitle", { fg = p.fg })
  hl("NoiceLspProgressClient", { fg = p.green })
  hl("NoiceLspProgressSpinner", { fg = p.red })

  hl("NotifyBackground", { bg = p.dark })
  hl("NotifyERRORBorder", { fg = "#5C2C32", bg = p.dark })
  hl("NotifyERRORIcon", { fg = p.err, bg = p.dark })
  hl("NotifyERRORTitle", { fg = p.err, bg = p.dark, bold = true })
  hl("NotifyERRORBody", { fg = p.fg, bg = p.dark })
  hl("NotifyWARNBorder", { fg = "#59432F", bg = p.dark })
  hl("NotifyWARNIcon", { fg = p.warn, bg = p.dark })
  hl("NotifyWARNTitle", { fg = p.warn, bg = p.dark, bold = true })
  hl("NotifyWARNBody", { fg = p.fg, bg = p.dark })
  hl("NotifyINFOBorder", { fg = "#2F4559", bg = p.dark })
  hl("NotifyINFOIcon", { fg = p.blue, bg = p.dark })
  hl("NotifyINFOTitle", { fg = p.blue, bg = p.dark, bold = true })
  hl("NotifyINFOBody", { fg = p.fg, bg = p.dark })
  hl("NotifyDEBUGBorder", { fg = p.border, bg = p.dark })
  hl("NotifyDEBUGIcon", { fg = p.fg_muted, bg = p.dark })
  hl("NotifyDEBUGTitle", { fg = p.fg_muted, bg = p.dark, bold = true })
  hl("NotifyDEBUGBody", { fg = p.fg, bg = p.dark })
  hl("NotifyTRACEBorder", { fg = "#4E3852", bg = p.dark })
  hl("NotifyTRACEIcon", { fg = p.pink, bg = p.dark })
  hl("NotifyTRACETitle", { fg = p.pink, bg = p.dark, bold = true })
  hl("NotifyTRACEBody", { fg = p.fg, bg = p.dark })

  hl("LazyNormal", { fg = p.fg, bg = p.dark })
  hl("LazyButton", { fg = p.fg, bg = p.surface })
  hl("LazyButtonActive", { fg = p.fg, bg = p.visual, bold = true })
  hl("LazyH1", { fg = p.dark, bg = p.red, bold = true })
  hl("LazyH2", { fg = p.green, bold = true })

  hl("MasonNormal", { fg = p.fg, bg = p.dark })
  hl("MasonHeader", { fg = p.dark, bg = p.red, bold = true })
  hl("MasonHeaderSecondary", { fg = p.dark, bg = p.green, bold = true })
  hl("MasonHighlight", { fg = p.green })
  hl("MasonHighlightBlock", { fg = p.dark, bg = p.green })
  hl("MasonHighlightBlockBold", { fg = p.dark, bg = p.green, bold = true })
  hl("MasonMuted", { fg = p.fg_muted })
  hl("MasonMutedBlock", { fg = p.fg_muted, bg = p.surface })

  hl("ToggleTermNormal", { fg = p.fg, bg = p.none })
  hl("ToggleTermBorder", { fg = p.scope, bg = p.none })
  hl("ScrollbarHandle", { bg = p.border })
end

local function apply_other_theme_polish()
  local z = zek_palette
  hl("LineNr", { fg = z.fg_gutter, bg = "NONE" })
  hl("LineNrAbove", { fg = z.fg_above, bg = "NONE" })
  hl("LineNrBelow", { fg = z.fg_below, bg = "NONE" })
  hl("CursorLineNr", { fg = z.fg_bright, bg = "NONE", bold = true })
  hl("WinSeparator", { fg = z.border, bg = "NONE" })
  hl("VertSplit", { fg = z.border, bg = "NONE" })
  hl("BufferLineBackground", { fg = z.fg_dim, bg = "NONE" })
  hl("BufferLineBufferSelected", { fg = z.fg_bright, bg = "NONE", bold = true })
  hl("BufferLineBufferVisible", { fg = z.fg_dim, bg = "NONE" })
  hl("BufferLineIndicatorSelected", { fg = z.accent, bg = "NONE" })
  hl("NeoTreeWinSeparator", { fg = z.border, bg = "NONE" })
  hl("ToggleTermBorder", { fg = z.term_border, bg = "NONE" })
  hl("LspInlayHint", { fg = z.inlay, bg = "NONE", italic = true })
  hl("ScrollbarHandle", { bg = z.border })
end

function M.apply_highlights()
  local name = vim.g.colors_name
  if name == "minimal" or name == "minimal-base16" then
    apply_minimal_polish()
  else
    apply_common_transparency()
    apply_other_theme_polish()
  end
  hl("TypingPop", { fg = "#ffffff", bold = false })
end

function M.lualine_palette()
  local name = vim.g.colors_name
  if name == "zek-monochrome" then
    return zek_palette
  end
  local p = minimal_palette
  return {
    dark = p.dark,
    fg = p.fg,
    mode_norm = p.blue,
    mode_ins = p.green,
    mode_vis = p.pink,
    mode_cmd = p.yellow,
    mode_rep = p.err,
    user_pill = p.red,
    pos_pill = p.green,
  }
end

function M.set(name, silent)
  for index, theme in ipairs(themes) do
    if theme == name then
      current_index = index
      break
    end
  end

  if name == "minimal" or name == "minimal-base16" then
    vim.g.minimal_transparent_background = true
    vim.g.minimal_italic_comments = true
  end

  local ok, err = pcall(vim.cmd.colorscheme, name)
  if not ok then
    if not silent then
      vim.notify("Theme error: " .. err, vim.log.levels.ERROR, { title = "Colorscheme" })
    end
    return
  end

  if name == "minimal" or name == "minimal-base16" then
    vim.g.colors_name = name
  end

  M.apply_highlights()

  if not silent then
    vim.notify("Theme: " .. name, vim.log.levels.INFO, { title = "Colorscheme" })
  end
end

function M.cycle()
  current_index = (current_index % #themes) + 1
  M.set(themes[current_index], false)
end

function M.select()
  vim.ui.select(themes, {
    prompt = "Select Colorscheme:",
  }, function(choice)
    if choice then
      M.set(choice, false)
    end
  end)
end

function M.apply_default()
  M.set(default_theme, true)
end

return M
