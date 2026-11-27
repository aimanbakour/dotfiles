-- Markdown plugins
return {
	{
		"OXY2DEV/markview.nvim",
		lazy = false,
		dependencies = {
			"saghen/blink.cmp",
		},
		init = function()
			-- Match dark terminal background for subtle dynamic highlight blending
			vim.g.markview_dark_bg = "#18181b"
			vim.g.markview_code_alpha = 0.06
			vim.g.markview_inline_code_alpha = 0.08
		end,
		keys = {
			{
				"<leader>um",
				ft = "markdown",
				"<cmd>Markview toggle<cr>",
				desc = "Toggle Markview",
			},
			{
				"<leader>uM",
				ft = "markdown",
				"<cmd>Markview splitToggle<cr>",
				desc = "Toggle Markview Split",
			},
		},
		config = function(_, opts)
			local function set_heading_hls()
				for i = 1, 6 do
					local base = vim.api.nvim_get_hl(0, {
						name = ("@markup.heading.%d.markdown"):format(i),
						link = false,
					})
					vim.api.nvim_set_hl(0, ("MarkviewObsidianH%d"):format(i), {
						fg = base.fg,
						bold = true,
					})
				end
			end

			set_heading_hls()
			vim.api.nvim_create_autocmd("ColorScheme", {
				group = vim.api.nvim_create_augroup("markview_obsidian_hls", { clear = true }),
				callback = set_heading_hls,
			})

			require("markview").setup(opts)
		end,
		opts = function()
			local presets = require("markview.presets")
			return {
				preview = {
					icon_provider = "mini",
					modes = { "n", "no", "c", "i" },
					hybrid_modes = { "n", "i" },
					linewise_hybrid_mode = true,
				},
				markdown = {
					headings = {
						shift_width = 0,
						heading_1 = {
							style = "icon",
							sign = "",
							icon = "",
							hl = "MarkviewObsidianH1",
						},
						heading_2 = {
							style = "icon",
							sign = "",
							icon = "",
							hl = "MarkviewObsidianH2",
						},
						heading_3 = {
							style = "icon",
							sign = "",
							icon = "",
							hl = "MarkviewObsidianH3",
						},
						heading_4 = {
							style = "icon",
							sign = "",
							icon = "",
							hl = "MarkviewObsidianH4",
						},
						heading_5 = {
							style = "icon",
							sign = "",
							icon = "",
							hl = "MarkviewObsidianH5",
						},
						heading_6 = {
							style = "icon",
							sign = "",
							icon = "",
							hl = "MarkviewObsidianH6",
						},
					},
					block_quotes = {
						default = {
							border = "▎",
							hl = "MarkviewBlockQuoteDefault",
						},
					},
					code_blocks = {
						sign = false,
					},
					list_items = {
						shift_width = 2,
						marker_minus = {
							add_padding = true,
							conceal_on_checkboxes = true,
							text = "•",
							hl = "MarkviewListItemMinus",
						},
					},
					horizontal_rules = presets.horizontal_rules.thin,
					tables = presets.tables.rounded,
				},
				markdown_inline = {
					inline_codes = {
						padding_left = "",
						padding_right = "",
					},
				},
			}
		end,
	},
	{
		"iamcco/markdown-preview.nvim",
		cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
		build = function()
			require("lazy").load({ plugins = { "markdown-preview.nvim" } })
			vim.fn["mkdp#util#install_sync"]()
		end,
		keys = {
			{
				"<leader>cp",
				ft = "markdown",
				"<cmd>MarkdownPreviewToggle<cr>",
				desc = "Markdown Preview",
			},
		},
		config = function()
			vim.cmd([[do FileType]])
		end,
	},
}

