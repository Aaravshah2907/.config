return {
	"zaldih/themery.nvim",
	lazy = false,
	keys = {
		{
			"<leader>ut",
			function()
				local themery = require("themery")
				local current = themery.getCurrentTheme()
				local current_name = current and current.name or ""
				if current_name == "Cosmere" then
					themery.setThemeByName("Silverlight", true)
				else
					themery.setThemeByName("Cosmere", true)
				end
			end,
			desc = "[U]I [T]heme toggle",
		},
		{ "<leader>uT", "<cmd>Themery<cr>", desc = "[U]I [T]hemery picker" },
	},
	config = function()
		require("themery").setup({
			themes = {
				{
					name = "Theme Format (Active)",
					colorscheme = "theme_format",
				},
				{
					name = "Cosmere",
					colorscheme = "catppuccin-mocha",
					before = [[
						vim.opt.background = "dark"
					]],
				},
				{
					name = "Catppuccin Latte",
					colorscheme = "catppuccin-latte",
					before = [[
						vim.opt.background = "light"
					]],
				},
				{
					name = "Tokyo Night",
					colorscheme = "tokyonight-night",
					before = [[
						vim.opt.background = "dark"
					]],
				},
				{
					name = "Tokyo Day",
					colorscheme = "tokyonight-day",
					before = [[
						vim.opt.background = "light"
					]],
				},
				{
					name = "Gruvbox Dark",
					colorscheme = "gruvbox",
					before = [[
						vim.opt.background = "dark"
					]],
				},
				{
					name = "Gruvbox Light",
					colorscheme = "gruvbox",
					before = [[
						vim.opt.background = "light"
					]],
				},
				{
					name = "Kanagawa Dragon",
					colorscheme = "kanagawa-dragon",
					before = [[
						vim.opt.background = "dark"
					]],
				},
				{
					name = "Kanagawa Lotus",
					colorscheme = "kanagawa-lotus",
					before = [[
						vim.opt.background = "light"
					]],
				},
				{
					name = "Rose Pine Moon",
					colorscheme = "rose-pine-moon",
					before = [[
						vim.opt.background = "dark"
					]],
				},
				{
					name = "Rose Pine Dawn",
					colorscheme = "rose-pine-dawn",
					before = [[
						vim.opt.background = "light"
					]],
				},
				{
					name = "Roshar Highstorm",
					colorscheme = "duskfox",
					before = [[
						vim.opt.background = "dark"
					]],
				},
				{
					name = "Scadrial Ashfall",
					colorscheme = "carbonfox",
					before = [[
						vim.opt.background = "dark"
					]],
				},
				{
					name = "Taldain Dayside",
					colorscheme = "dayfox",
					before = [[
						vim.opt.background = "light"
					]],
				},
				{
					name = "Shadesmar",
					colorscheme = "terafox",
					before = [[
						vim.opt.background = "dark"
					]],
				},
				{
					name = "Elantris Glow",
					colorscheme = "dawnfox",
					before = [[
						vim.opt.background = "light"
					]],
				},
				{
					name = "Nalthis BioChromatic",
					colorscheme = "material",
					before = [[
						vim.opt.background = "dark"
						vim.g.material_style = "deep ocean"
					]],
				},
				{
					name = "Selish Dor",
					colorscheme = "everforest",
					before = [[
						vim.opt.background = "dark"
						vim.g.everforest_background = "hard"
					]],
				},
				{
					name = "Silverlight",
					colorscheme = "onelight",
					before = [[
						vim.opt.background = "light"
					]],
				},
				{
					name = "Sylphrena",
					colorscheme = "sylphrena",
					before = [[
						vim.opt.background = "dark"
					]],
				},
			},
			livePreview = true,
		})
	end,
}
