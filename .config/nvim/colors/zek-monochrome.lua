vim.cmd("hi clear")
if vim.fn.exists("syntax_on") == 1 then
  vim.cmd("syntax reset")
end
vim.g.colors_name = "zek-monochrome"
vim.o.background = "dark"

local hl = function(group, opts)
  vim.api.nvim_set_hl(0, group, opts)
end

local c = {
  none      = "NONE",

  fg        = "#c5c0b8",
  fg_dim    = "#8a8c8b",
  fg_bright = "#ffffff",
  fg_gutter = "#a4a8b8",
  fg_dark   = "#55524e",
  comment   = "#686560",

  rose      = "#c27a7a",
  salmon    = "#d4967a",
  peach     = "#c49a6c",
  sand      = "#b0a070",
  olive     = "#8aaa7a",
  sage      = "#7ab0a0",
  steel     = "#7a8a9a",
  lavender  = "#9a7a9a",
  mauve     = "#8a6a8a",

  yellow    = "#c4a060",
  red       = "#b86060",
  green     = "#7aa87a",
  blue      = "#7a9ab8",

  border    = "#3a3a44",
  bg_float  = "#14141a",
  bg_popup  = "#14141a",
  bg_visual = "#282834",
}

vim.g.terminal_color_0  = "#14141a"
vim.g.terminal_color_1  = c.rose
vim.g.terminal_color_2  = c.olive
vim.g.terminal_color_3  = c.peach
vim.g.terminal_color_4  = c.blue
vim.g.terminal_color_5  = c.lavender
vim.g.terminal_color_6  = c.sage
vim.g.terminal_color_7  = c.fg
vim.g.terminal_color_8  = c.fg_dark
vim.g.terminal_color_9  = c.red
vim.g.terminal_color_10 = c.green
vim.g.terminal_color_11 = c.yellow
vim.g.terminal_color_12 = c.steel
vim.g.terminal_color_13 = c.mauve
vim.g.terminal_color_14 = c.sage
vim.g.terminal_color_15 = c.fg_bright

hl("Normal",         { fg = c.fg, bg = c.none, ctermbg = c.none })
hl("NormalNC",       { fg = c.fg, bg = c.none, ctermbg = c.none })
hl("NormalFloat",    { fg = c.fg, bg = c.bg_float })
hl("FloatBorder",    { fg = c.border, bg = c.bg_float })
hl("FloatTitle",     { fg = c.fg_bright, bg = c.bg_float, bold = true })

hl("CursorLine",     { bg = c.none })
hl("CursorColumn",   { bg = c.none })

hl("LineNr",         { fg = c.fg_gutter, bg = c.none })
hl("CursorLineNr",   { fg = c.fg_bright, bg = c.none, bold = true })
hl("CursorLineSign", { bg = c.none })
hl("CursorLineFold", { bg = c.none })
hl("SignColumn",     { bg = c.none })
hl("FoldColumn",     { fg = c.fg_gutter, bg = c.none })
hl("Folded",         { fg = c.fg_dim, bg = c.none })
hl("ColorColumn",    { bg = c.none })

hl("WinSeparator",   { fg = c.border, bg = c.none })
hl("VertSplit",      { fg = c.border, bg = c.none })
hl("EndOfBuffer",    { fg = c.none, bg = c.none })

hl("StatusLine",     { bg = c.none })
hl("StatusLineNC",   { bg = c.none })
hl("TabLine",        { bg = c.none })
hl("TabLineFill",    { bg = c.none })
hl("TabLineSel",     { fg = c.fg_bright, bg = c.none })

hl("Visual",         { bg = c.bg_visual })
hl("VisualNOS",      { bg = c.bg_visual })
hl("Search",         { fg = "#0e0e12", bg = c.peach })
hl("IncSearch",      { fg = "#0e0e12", bg = c.salmon })
hl("CurSearch",      { fg = "#0e0e12", bg = c.salmon, bold = true })

hl("Pmenu",          { fg = c.fg, bg = c.bg_float })
hl("PmenuSel",       { fg = c.fg_bright, bg = c.bg_visual, bold = true })
hl("PmenuSbar",      { bg = c.bg_float })
hl("PmenuThumb",     { bg = "#525264" })
hl("WildMenu",       { fg = c.fg_bright, bg = c.bg_visual })

hl("Directory",      { fg = c.steel })
hl("Title",          { fg = c.fg_bright, bold = true })
hl("ErrorMsg",       { fg = c.red })
hl("WarningMsg",     { fg = c.yellow })
hl("MatchParen",     { fg = c.salmon, bold = true, underline = true })

hl("Comment",        { fg = c.comment, italic = true })
hl("Constant",       { fg = c.peach })
hl("String",         { fg = c.sand })
hl("Character",      { fg = c.sand })
hl("Number",         { fg = c.peach })
hl("Boolean",        { fg = c.peach })
hl("Float",          { fg = c.peach })

hl("Identifier",     { fg = c.fg })
hl("Function",       { fg = c.olive })

hl("Statement",      { fg = c.rose })
hl("Conditional",    { fg = c.rose })
hl("Repeat",         { fg = c.rose })
hl("Label",          { fg = c.rose })
hl("Operator",       { fg = c.fg_dim })
hl("Keyword",        { fg = c.rose })
hl("Exception",      { fg = c.red })

hl("PreProc",        { fg = c.mauve })
hl("Include",        { fg = c.mauve })
hl("Define",         { fg = c.mauve })
hl("Macro",          { fg = c.mauve })

hl("Type",           { fg = c.sage })
hl("StorageClass",   { fg = c.rose })
hl("Structure",      { fg = c.sage })
hl("Typedef",        { fg = c.sage })

hl("Special",        { fg = c.lavender })
hl("SpecialChar",    { fg = c.lavender })
hl("Tag",            { fg = c.rose })
hl("Delimiter",      { fg = c.fg_dim })

hl("@comment",               { link = "Comment" })
hl("@variable",              { fg = c.fg })
hl("@variable.builtin",      { fg = c.salmon })
hl("@variable.parameter",    { fg = c.fg, italic = true })
hl("@variable.member",       { fg = c.fg })
hl("@constant",              { fg = c.peach })
hl("@constant.builtin",      { fg = c.peach })
hl("@module",                { fg = c.steel })
hl("@string",                { fg = c.sand })
hl("@string.escape",         { fg = c.lavender })
hl("@number",                { fg = c.peach })
hl("@boolean",               { fg = c.peach })
hl("@function",              { fg = c.olive })
hl("@function.builtin",      { fg = c.olive, italic = true })
hl("@function.call",         { fg = c.olive })
hl("@method",                { fg = c.olive })
hl("@method.call",           { fg = c.olive })
hl("@constructor",           { fg = c.sage })
hl("@keyword",               { fg = c.rose })
hl("@keyword.function",      { fg = c.rose })
hl("@keyword.operator",      { fg = c.rose })
hl("@keyword.return",        { fg = c.rose })
hl("@keyword.import",        { fg = c.mauve })
hl("@conditional",           { fg = c.rose })
hl("@repeat",                { fg = c.rose })
hl("@operator",              { fg = c.fg_dim })
hl("@type",                  { fg = c.sage })
hl("@type.builtin",          { fg = c.sage, italic = true })
hl("@property",              { fg = c.fg })
hl("@field",                 { fg = c.fg })
hl("@punctuation.bracket",   { fg = c.fg_dim })
hl("@punctuation.delimiter", { fg = c.fg_dim })

hl("DiagnosticError",            { fg = c.red })
hl("DiagnosticWarn",             { fg = c.yellow })
hl("DiagnosticInfo",             { fg = c.blue })
hl("DiagnosticHint",             { fg = c.sage })

hl("DiagnosticSignError",        { fg = c.red, bg = c.none })
hl("DiagnosticSignWarn",         { fg = c.yellow, bg = c.none })
hl("DiagnosticSignInfo",         { fg = c.blue, bg = c.none })
hl("DiagnosticSignHint",         { fg = c.sage, bg = c.none })

hl("DiagnosticVirtualTextError", { fg = "#b46d6d", bg = "#22171a", italic = true })
hl("DiagnosticVirtualTextWarn",  { fg = "#b48e5c", bg = "#221e15", italic = true })
hl("DiagnosticVirtualTextInfo",  { fg = "#6d869b", bg = "#161d24", italic = true })
hl("DiagnosticVirtualTextHint",  { fg = "#659084", bg = "#15201c", italic = true })

hl("DiagnosticFloatingError",    { fg = c.red })
hl("DiagnosticFloatingWarn",     { fg = c.yellow })
hl("DiagnosticFloatingInfo",     { fg = c.blue })
hl("DiagnosticFloatingHint",     { fg = c.sage })

hl("LspInlayHint",               { fg = "#636672", bg = c.none, italic = true })
hl("LspCodeLens",                { fg = "#5a5d68", bg = c.none, italic = true })
hl("LspCodeLensSeparator",       { fg = "#3a3a44", bg = c.none })
hl("LspSignatureActiveParameter",{ fg = c.peach, bold = true, underline = true })

hl("LspReferenceText",           { bg = "#22222e" })
hl("LspReferenceRead",           { bg = "#22222e" })
hl("LspReferenceWrite",          { bg = "#282028" })

hl("GitSignsAdd",    { fg = c.green, bg = c.none })
hl("GitSignsChange", { fg = c.yellow, bg = c.none })
hl("GitSignsDelete", { fg = c.red, bg = c.none })

hl("NeoTreeNormal",                { fg = c.fg, bg = c.none })
hl("NeoTreeNormalNC",              { fg = c.fg_dim, bg = c.none })
hl("NeoTreeEndOfBuffer",           { fg = c.none, bg = c.none })
hl("NeoTreeWinSeparator",          { fg = c.border, bg = c.none })
hl("NeoTreeCursorLine",            { bg = "#20202a" })
hl("NeoTreeTabActive",             { fg = c.fg_bright, bg = "#181820", bold = true })
hl("NeoTreeTabInactive",           { fg = c.fg_dim, bg = c.none })
hl("NeoTreeTabSeparatorActive",    { fg = c.border, bg = c.none })
hl("NeoTreeTabSeparatorInactive",  { fg = c.border, bg = c.none })
hl("NeoTreeRootName",              { fg = c.fg_bright, bold = true })
hl("NeoTreeFileName",              { fg = c.fg })
hl("NeoTreeDirectoryName",         { fg = c.steel, bold = true })
hl("NeoTreeDirectoryIcon",         { fg = c.steel })
hl("NeoTreeGitAdded",              { fg = c.green })
hl("NeoTreeGitModified",           { fg = c.yellow })
hl("NeoTreeGitDeleted",            { fg = c.red })
hl("NeoTreeGitUntracked",          { fg = c.lavender })
hl("NeoTreeIndentMarker",          { fg = "#2a2a34" })
hl("NeoTreeExpander",              { fg = c.fg_dark })

hl("IblIndent", { fg = "#2a2a34" })
hl("IblScope",  { fg = "#48485a" })

hl("DiffAdd",     { bg = "#1a2a1a" })
hl("DiffChange",  { bg = "#1a1a2a" })
hl("DiffDelete",  { fg = c.red, bg = "#2a1a1a" })
hl("DiffText",    { bg = "#2a2a3a" })

hl("DiagnosticUnderlineError", { sp = c.red, undercurl = true })
hl("DiagnosticUnderlineWarn",  { sp = c.yellow, undercurl = true })
hl("DiagnosticUnderlineInfo",  { sp = c.blue, undercurl = true })
hl("DiagnosticUnderlineHint",  { sp = c.sage, undercurl = true })

hl("NonText",       { fg = "#2a2a32" })
hl("SpecialKey",    { fg = "#2a2a32" })
hl("Whitespace",    { fg = "#2a2a32" })
hl("Conceal",       { fg = c.fg_dim })
hl("WinBar",        { fg = c.fg, bg = c.none })
hl("WinBarNC",      { fg = c.fg_dim, bg = c.none })
hl("MsgArea",       { fg = c.fg, bg = c.none })
hl("MsgSeparator",  { fg = c.none, bg = c.none })
hl("MoreMsg",       { fg = c.olive })
hl("Question",      { fg = c.olive })
hl("Substitute",    { fg = "#0e0e12", bg = c.salmon })
hl("TermCursor",    { reverse = true })
hl("TermCursorNC",  { fg = c.fg_dim })

hl("SpellBad",   { sp = c.red, undercurl = true })
hl("SpellCap",   { sp = c.yellow, undercurl = true })
hl("SpellRare",  { sp = c.lavender, undercurl = true })
hl("SpellLocal", { sp = c.sage, undercurl = true })

hl("TelescopeNormal",          { fg = c.fg, bg = c.bg_float })
hl("TelescopeBorder",          { fg = c.border, bg = c.bg_float })
hl("TelescopeTitle",           { fg = c.fg_bright, bg = c.bg_float, bold = true })
hl("TelescopePromptNormal",    { fg = c.fg, bg = c.bg_popup })
hl("TelescopePromptBorder",    { fg = c.border, bg = c.bg_popup })
hl("TelescopePromptTitle",     { fg = c.rose, bg = c.bg_popup, bold = true })
hl("TelescopePromptPrefix",    { fg = c.rose, bg = c.bg_popup })
hl("TelescopePromptCounter",   { fg = c.fg_dim, bg = c.bg_popup })
hl("TelescopeResultsNormal",   { fg = c.fg, bg = c.bg_float })
hl("TelescopeResultsBorder",   { fg = c.border, bg = c.bg_float })
hl("TelescopeResultsTitle",    { fg = c.fg_dim, bg = c.bg_float })
hl("TelescopePreviewNormal",   { fg = c.fg, bg = c.bg_float })
hl("TelescopePreviewBorder",   { fg = c.border, bg = c.bg_float })
hl("TelescopePreviewTitle",    { fg = c.olive, bg = c.bg_float, bold = true })
hl("TelescopeSelection",       { fg = c.fg_bright, bg = "#24242e" })
hl("TelescopeSelectionCaret",  { fg = c.rose, bg = "#24242e" })
hl("TelescopeMultiSelection",  { fg = c.peach })
hl("TelescopeMultiIcon",       { fg = c.rose })
hl("TelescopeMatching",        { fg = c.salmon, bold = true })

hl("WhichKey",          { fg = c.rose })
hl("WhichKeyGroup",     { fg = c.olive })
hl("WhichKeyDesc",      { fg = c.fg })
hl("WhichKeySeparator", { fg = c.fg_dark })
hl("WhichKeyValue",     { fg = c.fg_dim })
hl("WhichKeyFloat",     { bg = c.bg_float })
hl("WhichKeyBorder",    { fg = c.border, bg = c.bg_float })
hl("WhichKeyNormal",    { fg = c.fg, bg = c.bg_float })

hl("CmpItemAbbr",              { fg = c.fg })
hl("CmpItemAbbrDeprecated",    { fg = c.fg_dark, strikethrough = true })
hl("CmpItemAbbrMatch",         { fg = c.salmon, bold = true })
hl("CmpItemAbbrMatchFuzzy",    { fg = c.salmon })
hl("CmpItemMenu",              { fg = c.fg_dim, italic = true })
hl("CmpItemKindText",          { fg = c.fg_dim })
hl("CmpItemKindMethod",        { fg = c.olive })
hl("CmpItemKindFunction",      { fg = c.olive })
hl("CmpItemKindConstructor",   { fg = c.sage })
hl("CmpItemKindField",         { fg = c.steel })
hl("CmpItemKindVariable",      { fg = c.salmon })
hl("CmpItemKindClass",         { fg = c.sage })
hl("CmpItemKindInterface",     { fg = c.sage })
hl("CmpItemKindModule",        { fg = c.steel })
hl("CmpItemKindProperty",      { fg = c.steel })
hl("CmpItemKindUnit",          { fg = c.peach })
hl("CmpItemKindValue",         { fg = c.peach })
hl("CmpItemKindEnum",          { fg = c.sage })
hl("CmpItemKindKeyword",       { fg = c.rose })
hl("CmpItemKindSnippet",       { fg = c.lavender })
hl("CmpItemKindColor",         { fg = c.peach })
hl("CmpItemKindFile",          { fg = c.steel })
hl("CmpItemKindReference",     { fg = c.salmon })
hl("CmpItemKindFolder",        { fg = c.steel })
hl("CmpItemKindEnumMember",    { fg = c.sage })
hl("CmpItemKindConstant",      { fg = c.peach })
hl("CmpItemKindStruct",        { fg = c.sage })
hl("CmpItemKindEvent",         { fg = c.lavender })
hl("CmpItemKindOperator",      { fg = c.fg_dim })
hl("CmpItemKindTypeParameter", { fg = c.sage })

hl("BufferLineFill",               { bg = c.none })
hl("BufferLineBackground",         { fg = c.fg_dim, bg = c.none })
hl("BufferLineBuffer",             { fg = c.fg_dim, bg = c.none })
hl("BufferLineBufferSelected",     { fg = c.fg_bright, bg = c.none, bold = true })
hl("BufferLineBufferVisible",      { fg = c.fg_dim, bg = c.none })
hl("BufferLineTab",                { fg = c.fg_dim, bg = c.none })
hl("BufferLineTabSelected",        { fg = c.fg_bright, bg = c.none, bold = true })
hl("BufferLineTabClose",           { fg = c.red, bg = c.none })
hl("BufferLineIndicatorSelected",  { fg = c.rose, bg = c.none })
hl("BufferLineIndicatorVisible",   { fg = c.none, bg = c.none })
hl("BufferLineModified",           { fg = c.peach, bg = c.none })
hl("BufferLineModifiedVisible",    { fg = c.peach, bg = c.none })
hl("BufferLineModifiedSelected",   { fg = c.peach, bg = c.none })
hl("BufferLineSeparator",          { fg = c.none, bg = c.none })
hl("BufferLineSeparatorSelected",  { fg = c.none, bg = c.none })
hl("BufferLineSeparatorVisible",   { fg = c.none, bg = c.none })
hl("BufferLineOffsetSeparator",    { fg = c.border, bg = c.none })

hl("NoiceCmdline",            { fg = c.fg, bg = c.bg_float })
hl("NoiceCmdlinePopup",       { fg = c.fg, bg = c.bg_float })
hl("NoiceCmdlinePopupBorder", { fg = c.border, bg = c.bg_float })
hl("NoiceCmdlinePopupTitle",  { fg = c.peach, bg = c.bg_float, bold = true })
hl("NoiceCmdlineIcon",        { fg = c.rose })
hl("NoiceCmdlineIconSearch",  { fg = c.peach })
hl("NoicePopup",              { fg = c.fg, bg = c.bg_float })
hl("NoicePopupBorder",        { fg = c.border, bg = c.bg_float })
hl("NoiceConfirm",            { fg = c.fg, bg = c.bg_float })
hl("NoiceConfirmBorder",      { fg = c.border, bg = c.bg_float })
hl("NoiceMini",               { fg = c.fg, bg = c.bg_float })
hl("NoiceFormatProgressDone", { fg = c.bg_float, bg = c.olive })
hl("NoiceFormatProgressTodo", { fg = c.fg_dim, bg = c.bg_popup })
hl("NoiceLspProgressTitle",   { fg = c.fg })
hl("NoiceLspProgressClient",  { fg = c.olive })
hl("NoiceLspProgressSpinner", { fg = c.rose })

hl("NotifyBackground",  { bg = c.bg_float })
hl("NotifyERRORBorder",  { fg = "#4a2a2a" })
hl("NotifyERRORIcon",    { fg = c.red })
hl("NotifyERRORTitle",   { fg = c.red, bold = true })
hl("NotifyERRORBody",    { fg = c.fg })
hl("NotifyWARNBorder",   { fg = "#4a3a2a" })
hl("NotifyWARNIcon",     { fg = c.yellow })
hl("NotifyWARNTitle",    { fg = c.yellow, bold = true })
hl("NotifyWARNBody",     { fg = c.fg })
hl("NotifyINFOBorder",   { fg = "#2a3a4a" })
hl("NotifyINFOIcon",     { fg = c.blue })
hl("NotifyINFOTitle",    { fg = c.blue, bold = true })
hl("NotifyINFOBody",     { fg = c.fg })
hl("NotifyDEBUGBorder",  { fg = "#3a3a3a" })
hl("NotifyDEBUGIcon",    { fg = c.fg_dim })
hl("NotifyDEBUGTitle",   { fg = c.fg_dim, bold = true })
hl("NotifyDEBUGBody",    { fg = c.fg })
hl("NotifyTRACEBorder",  { fg = "#3a2a3a" })
hl("NotifyTRACEIcon",    { fg = c.lavender })
hl("NotifyTRACETitle",   { fg = c.lavender, bold = true })
hl("NotifyTRACEBody",    { fg = c.fg })

hl("@tag",                  { fg = c.rose })
hl("@tag.attribute",        { fg = c.salmon, italic = true })
hl("@tag.delimiter",        { fg = c.fg_dim })
hl("@namespace",            { fg = c.steel })
hl("@include",              { fg = c.mauve })
hl("@punctuation.special",  { fg = c.lavender })
hl("@text.title",           { fg = c.fg_bright, bold = true })
hl("@text.literal",         { fg = c.sand })
hl("@text.emphasis",        { italic = true })
hl("@text.strong",          { bold = true })
hl("@text.uri",             { fg = c.blue, underline = true })
hl("@text.underline",       { underline = true })
hl("@text.todo",            { fg = c.bg_float, bg = c.yellow, bold = true })
hl("@text.note",            { fg = c.bg_float, bg = c.blue, bold = true })
hl("@text.warning",         { fg = c.bg_float, bg = c.yellow, bold = true })
hl("@text.danger",          { fg = c.bg_float, bg = c.red, bold = true })

hl("@markup.heading",       { fg = c.fg_bright, bold = true })
hl("@markup.italic",        { italic = true })
hl("@markup.strong",        { bold = true })
hl("@markup.strikethrough", { strikethrough = true })
hl("@markup.link",          { fg = c.blue, underline = true })
hl("@markup.link.label",    { fg = c.salmon })
hl("@markup.link.url",      { fg = c.blue, underline = true })
hl("@markup.raw",           { fg = c.sand })
hl("@markup.list",          { fg = c.rose })

hl("LazyNormal",        { fg = c.fg, bg = c.bg_float })
hl("LazyButton",        { fg = c.fg, bg = c.bg_popup })
hl("LazyButtonActive",  { fg = c.fg_bright, bg = c.bg_visual, bold = true })
hl("LazyH1",            { fg = c.bg_float, bg = c.rose, bold = true })
hl("LazyH2",            { fg = c.olive, bold = true })
hl("LazyComment",       { fg = c.comment })
hl("LazySpecial",       { fg = c.salmon })
hl("LazyReasonPlugin",  { fg = c.olive })
hl("LazyReasonEvent",   { fg = c.peach })
hl("LazyReasonKeys",    { fg = c.rose })
hl("LazyReasonStart",   { fg = c.salmon })
hl("LazyReasonFt",      { fg = c.sage })
hl("LazyReasonCmd",     { fg = c.steel })
hl("LazyReasonImport",  { fg = c.mauve })
hl("LazyReasonSource",  { fg = c.fg_dim })

hl("MasonNormal",              { fg = c.fg, bg = c.bg_float })
hl("MasonHeader",              { fg = c.bg_float, bg = c.rose, bold = true })
hl("MasonHeaderSecondary",     { fg = c.bg_float, bg = c.olive, bold = true })
hl("MasonHighlight",           { fg = c.olive })
hl("MasonHighlightBlock",      { fg = c.bg_float, bg = c.olive })
hl("MasonHighlightBlockBold",  { fg = c.bg_float, bg = c.olive, bold = true })
hl("MasonMuted",               { fg = c.fg_dim })
hl("MasonMutedBlock",          { fg = c.fg_dim, bg = c.bg_popup })

hl("ToggleTermNormal", { fg = c.fg, bg = c.none })
hl("ToggleTermBorder", { fg = c.steel, bg = c.none })
