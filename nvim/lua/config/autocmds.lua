-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
-- Add any additional autocmds here

-- Clean prose display in markdown (override LazyVim's wrap_spell & global showbreak/colorcolumn)
vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("markdown_prose_display", { clear = true }),
	pattern = { "markdown" },
	callback = function()
		vim.opt_local.spell = false
		vim.opt_local.showbreak = "NONE"
		vim.opt_local.colorcolumn = ""
	end,
})
