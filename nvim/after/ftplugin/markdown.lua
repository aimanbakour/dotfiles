pcall(require, "lspconfig")
require("quarto").activate()
vim.opt_local.spell = false
vim.opt_local.showbreak = "NONE"
vim.opt_local.colorcolumn = ""
-- Wrapped paragraphs are one logical line: highlight only the visual row under the cursor
vim.opt_local.cursorlineopt = "screenline,number"
