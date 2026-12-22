-- =============================================================================
-- UI Plugins
-- =============================================================================
-- This file bundles all the visual/UI enhancement plugins together.
-- In lazy.nvim, returning a list of tables means each entry is a separate plugin.
-- =============================================================================

return {

	-- ---------------------------------------------------------------------------
	-- Lualine: Statusline at the bottom of the screen
	-- ---------------------------------------------------------------------------
	-- Think of it like the status bar in other editors — shows file name, git
	-- branch, errors, your position in the file, etc.
	{
		"nvim-lualine/lualine.nvim",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		event = "VeryLazy", -- Load after startup for speed

		config = function()
			local function build_lualine_theme()
				local tf = vim.g.theme_format
				if tf and tf.colors then
					local c = tf.colors
					local hi = tf.hi_fg or c.bg
					return {
						normal = {
							a = { fg = hi, bg = c.primary, gui = "bold" },
							b = { fg = c.fg, bg = c.overlay },
							c = { fg = c.fg, bg = c.surface },
							x = { fg = c.muted, bg = c.surface },
							y = { fg = c.fg, bg = c.overlay },
							z = { fg = hi, bg = c.blue, gui = "bold" },
						},
						insert = { a = { fg = c.bg, bg = c.green, gui = "bold" }, z = { fg = c.bg, bg = c.green, gui = "bold" } },
						visual = { a = { fg = c.bg, bg = c.magenta, gui = "bold" }, z = { fg = c.bg, bg = c.magenta, gui = "bold" } },
						replace = { a = { fg = c.bg, bg = c.red, gui = "bold" }, z = { fg = c.bg, bg = c.red, gui = "bold" } },
						command = { a = { fg = c.bg, bg = c.yellow, gui = "bold" }, z = { fg = c.bg, bg = c.yellow, gui = "bold" } },
						inactive = {
							a = { fg = c.muted, bg = c.bg_alt },
							b = { fg = c.muted, bg = c.bg_alt },
							c = { fg = c.muted, bg = c.bg_alt },
						},
					}
				end
				return "auto"
			end

			local function recording_macro()
				local reg = vim.fn.reg_recording()
				if reg == "" then return "" end
				return "recording @" .. reg
			end

			local function search_count()
				if vim.v.hlsearch == 0 then return "" end
				local ok, count = pcall(vim.fn.searchcount, { maxcount = 999, timeout = 120 })
				if not ok or count.total == 0 then return "" end
				return string.format("%d/%d", count.current, count.total)
			end

			local function file_progress()
				local current = vim.fn.line(".")
				local total = math.max(vim.fn.line("$"), 1)
				return string.format("%d%%%%", math.floor((current / total) * 100))
			end

			local function setup_lualine()
				require("lualine").setup({
					options = {
						theme = build_lualine_theme(),
					section_separators = { left = "", right = "" },
					component_separators = { left = "", right = "" },
					globalstatus = true,
					disabled_filetypes = {
						statusline = { "alpha", "dashboard", "snacks_dashboard" },
					},
				},
				-- Sections control what appears in each part of the statusline:
				--   a | b | c              x | y | z
				--  (left side)           (right side)
				sections = {
					lualine_a = { "mode" }, -- Current mode (NORMAL, INSERT, etc.)
					lualine_b = { "branch", "diff", "diagnostics" }, -- Git info + errors
					lualine_c = {
						{
							"filename",
							path = 1,
							symbols = {
								modified = " [+]",
								readonly = " [ro]",
								unnamed = "[No Name]",
								newfile = "[New]",
							},
						},
					},
					lualine_x = {
						{ recording_macro, color = { fg = "#FFD700", gui = "bold" } },
						{ search_count },
						{
							function()
								local clients = vim.lsp.get_clients({ bufnr = 0 })
								if #clients == 0 then return "" end
								local names = {}
								for _, c in ipairs(clients) do
									table.insert(names, c.name)
								end
								return "󰒋 " .. table.concat(names, ", ")
							end,
							cond = function()
								return #vim.lsp.get_clients({ bufnr = 0 }) > 0
							end,
						},
						"filetype",
					},
					lualine_y = { file_progress, "encoding" },
					lualine_z = { "location" }, -- Line:Column number
				},
					extensions = {
						"lazy",
						"mason",
						"nvim-tree",
						"quickfix",
						"trouble",
					},
				})
			end
			setup_lualine()
			vim.api.nvim_create_autocmd("ColorScheme", { callback = setup_lualine })
		end,
	},

	-- ---------------------------------------------------------------------------
	-- Incline: Compact floating winbar with file context
	-- ---------------------------------------------------------------------------
	{
		"b0o/incline.nvim",
		event = "BufReadPre",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		opts = {
			hide = {
				cursorline = true,
				focused_win = false,
				only_win = false,
			},
			window = {
				margin = {
					vertical = 0,
					horizontal = 1,
				},
				padding = 0,
				placement = {
					horizontal = "right",
					vertical = "top",
				},
				winhighlight = {
					active = {
						EndOfBuffer = "None",
						Normal = "InclineNormal",
						Search = "None",
					},
					inactive = {
						EndOfBuffer = "None",
						Normal = "InclineNormalNC",
						Search = "None",
					},
				},
			},
			ignore = {
				buftypes = "special",
				filetypes = {
					"aerial",
					"alpha",
					"dashboard",
					"lazy",
					"mason",
					"NvimTree",
					"snacks_dashboard",
					"toggleterm",
					"Trouble",
					"yazi",
				},
				unlisted_buffers = true,
			},
			render = function(props)
				local bufname = vim.api.nvim_buf_get_name(props.buf)
				local filename = vim.fn.fnamemodify(bufname, ":t")
				if filename == "" then filename = "[No Name]" end

				local devicons = require("nvim-web-devicons")
				local icon, icon_color = devicons.get_icon_color(filename)
				local modified = vim.bo[props.buf].modified and " +" or ""
				local readonly = vim.bo[props.buf].readonly and " ro" or ""
				local directory = vim.fn.fnamemodify(bufname, ":~:.:h")
				local label = {}

				if icon then
					table.insert(label, { " " .. icon .. " ", guifg = icon_color })
				end
				if directory ~= "." and directory ~= "" then
					table.insert(label, { directory .. "/", guifg = "#708090" })
				end
				table.insert(label, { filename, gui = "bold" })
				table.insert(label, { modified .. readonly .. " " })

				return label
			end,
		},
		config = function(_, opts)
			local function set_incline_highlights()
				local tf = vim.g.theme_format
				if tf and tf.colors then
					vim.api.nvim_set_hl(0, "InclineNormal", { fg = tf.colors.fg, bg = tf.colors.surface, bold = true })
					vim.api.nvim_set_hl(0, "InclineNormalNC", { fg = tf.colors.muted, bg = tf.colors.bg_alt })
				else
					vim.api.nvim_set_hl(0, "InclineNormal", { fg = "#C8E8F5", bg = "#001a33", bold = true })
					vim.api.nvim_set_hl(0, "InclineNormalNC", { fg = "#708090", bg = "#001122" })
				end
			end

			set_incline_highlights()
			vim.api.nvim_create_autocmd("ColorScheme", {
				callback = set_incline_highlights,
			})
			require("incline").setup(opts)
		end,
	},

	-- ---------------------------------------------------------------------------
	-- Bufferline: Tabs at the top of the screen
	-- ---------------------------------------------------------------------------
	-- Each open file gets a "tab" at the top, like browser tabs.
	-- Makes it easy to switch between open files.
	{
		"akinsho/bufferline.nvim",
		version = "*",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		event = "VeryLazy",

		config = function()
			require("bufferline").setup({
				options = {
					numbers = "ordinal", -- Show buffer numbers (1, 2, 3...)
					diagnostics = "nvim_lsp", -- Show error/warning counts on tabs
					diagnostics_indicator = function(count, level)
						local icon = level:match("error") and " " or " "
						return " " .. icon .. count
					end,
					separator_style = "slant", -- Angled tab separators
					show_buffer_close_icons = true,
					show_close_icon = false,
					always_show_bufferline = true, -- Show even with one file open
					indicator = {
						style = "underline",
					},
					offsets = {
						{
							filetype = "NvimTree",
							text = "Project",
							highlight = "Directory",
							text_align = "left",
							separator = true,
						},
					},
					hover = {
						enabled = true,
						delay = 200,
						reveal = { "close" },
					},
				},
			})
		end,
	},

	-- ---------------------------------------------------------------------------
	-- Indent Blankline: Subtle vertical indent guides
	-- ---------------------------------------------------------------------------
	-- Draws thin vertical lines at each indentation level so you can see
	-- which code belongs to which block (like matching braces visually).
	{
		"lukas-reineke/indent-blankline.nvim",
		main = "ibl", -- The module name is "ibl", not "indent_blankline"
		event = { "BufReadPost", "BufNewFile" }, -- Load when opening a file

		config = function()
			require("ibl").setup({
				indent = {
					char = "│", -- The character used for indent lines
				},
				scope = {
					enabled = true, -- Highlight the current scope's indent line
					show_start = false, -- Don't underline the scope start
					show_end = false, -- Don't underline the scope end
				},
				exclude = {
					filetypes = { "help", "alpha", "dashboard", "lazy", "mason" },
				},
			})
		end,
	},

	-- ---------------------------------------------------------------------------
	-- Web Devicons: File type icons
	-- ---------------------------------------------------------------------------
	-- Adds little icons next to file names (e.g., a JS icon for .js files).
	-- Many other plugins depend on this for their icons.
	{
		"nvim-tree/nvim-web-devicons",
		lazy = true, -- Loaded when other plugins need it
	},

	-- ---------------------------------------------------------------------------
	-- Alpha: Dashboard / Start screen
	-- ---------------------------------------------------------------------------
	-- The screen you see when you open Neovim without a file.
	-- Shows a cool ASCII art header and quick-access buttons.
	{
		"goolord/alpha-nvim",
		enabled = false, -- Disabled in favor of snacks.nvim dashboard for ANSI color support
		dependencies = { "nvim-tree/nvim-web-devicons" },
		event = "VimEnter", -- Show on startup

		config = function()
			local alpha = require("alpha")
			local dashboard = require("alpha.themes.dashboard")

			-- ASCII art header
			dashboard.section.header.val = {
				[[                                                                     ]],
				[[       ████ ██████           █████      ██                     ]],
				[[      ███████████             █████                             ]],
				[[      █████████ ███████████████████ ███   ███████████   ]],
				[[     █████████  ███    █████████████ █████ ██████████████   ]],
				[[    █████████ ██████████ █████████ █████ █████ ████ █████   ]],
				[[  ███████████ ███    ███ █████████ █████ █████ ████ █████  ]],
				[[ ██████  █████████████████████ ████ █████ █████ ████ ██████ ]],
				[[                                                                       ]],
			}

			-- Cosmere Stormlight Gradient (Deep Sapphire to Light Radiant Blue)
			local gradient = {
				"#001f3f", -- Deep dark sea
				"#003366",
				"#004080",
				"#0059b3", -- Windrunner blue
				"#0073e6",
				"#008cff",
				"#33a6ff",
				"#66c0ff",
				"#99d9ff", -- Radiant light
			}

			-- Create highlight groups and assign them to each line of the header
			local hl_table = {}
			for i, color in ipairs(gradient) do
				local hl_group = "AlphaHeaderGradient" .. i
				vim.api.nvim_set_hl(0, hl_group, { fg = color, bold = true })
				table.insert(hl_table, { { hl_group, 0, 200 } })
			end
			dashboard.section.header.opts.hl = hl_table

			vim.api.nvim_set_hl(0, "AlphaButtons", { fg = "#FFD700" }) -- Gold for buttons
			vim.api.nvim_set_hl(0, "AlphaShortcut", { fg = "#50fa7b", bold = true })
			vim.api.nvim_set_hl(0, "AlphaFooter", { fg = "#C3AEE8", italic = true }) -- Elsecaller Purple

			-- Quick-access buttons
			dashboard.section.buttons.val = {
				dashboard.button("n", "  New File", ":ene <BAR> startinsert <CR>"),
				dashboard.button("f", "  Find File", ":Telescope find_files <CR>"),
				dashboard.button("r", "  Recent Files", ":Telescope oldfiles <CR>"),
				dashboard.button("g", "  Find Word", ":Telescope live_grep <CR>"),
				dashboard.button("e", "  Open Yazi", ":Yazi <CR>"),
				dashboard.button("q", "  Quit", ":qa<CR>"),
			}

			-- Footer
			dashboard.section.footer.val =
				"Life before death. Strength before weakness. Journey before destination. ⚔️"
			dashboard.section.footer.opts.hl = "AlphaFooter"

			for _, button in ipairs(dashboard.section.buttons.val) do
				button.opts.hl = "AlphaButtons"
				button.opts.hl_shortcut = "AlphaShortcut"
			end

			-- Apply padding between sections
			dashboard.config.layout = {
				{ type = "padding", val = 2 },
				dashboard.section.header,
				{ type = "padding", val = 2 },
				dashboard.section.buttons,
				{ type = "padding", val = 1 },
				dashboard.section.footer,
			}

			alpha.setup(dashboard.config)

			-- Don't show the statusline on the dashboard
			vim.api.nvim_create_autocmd("FileType", {
				pattern = "alpha",
				callback = function()
					vim.opt_local.laststatus = 0
				end,
			})
		end,
	},

	-- ---------------------------------------------------------------------------
	-- Edgy: Keep sidebars, terminals, and diagnostics panels organized
	-- ---------------------------------------------------------------------------
	{
		"folke/edgy.nvim",
		event = "VeryLazy",
		init = function()
			vim.opt.splitkeep = "screen"
		end,
		opts = {
			animate = {
				enabled = false,
			},
			options = {
				left = { size = 34 },
				right = { size = 36 },
				bottom = { size = 12 },
			},
			left = {
				{
					title = "Project",
					ft = "NvimTree",
					pinned = true,
					open = "NvimTreeOpen",
				},
			},
			right = {
				{
					title = "Symbols",
					ft = "aerial",
					pinned = true,
					open = "AerialOpen",
				},
			},
			bottom = {
				{
					title = "Diagnostics",
					ft = "trouble",
					filter = function(_, win)
						return vim.w[win].trouble
					end,
				},
				{
					title = "Quickfix",
					ft = "qf",
				},
				{
					title = "Terminal",
					ft = "toggleterm",
					size = { height = 0.35 },
				},
			},
			keys = {
				["q"] = function(win)
					win:close()
				end,
				["<c-q>"] = false,
			},
		},
		keys = {
			{
				"<leader>ue",
				function()
					require("edgy").toggle()
				end,
				desc = "[U]I [E]dgy toggle",
			},
			{
				"<leader>uE",
				function()
					require("edgy").select()
				end,
				desc = "[U]I [E]dgy select window",
			},
		},
	},

	-- ---------------------------------------------------------------------------
	-- Which-key: Keymap popup menu
	-- ---------------------------------------------------------------------------
	-- Displays a popup with possible keybindings of the command you started typing
	{
		"folke/which-key.nvim",
		event = "VeryLazy",
		config = function()
			local wk = require("which-key")
			wk.setup({
				preset = "modern",
				win = {
					border = "single", -- Cosmere themed sharp borders
				},
				plugins = {
					spelling = { enabled = true },
				},
			})
			wk.add({
				{ "<leader>b", group = "Buffer" },
				{ "<leader>c", group = "Code" },
				{ "<leader>d", group = "Debug" },
				{ "<leader>f", group = "Find/File" },
				{ "<leader>g", group = "Git" },
				{ "<leader>n", group = "Notifications" },
				{ "<leader>o", group = "Obsidian" },
				{ "<leader>r", group = "Run" },
				{ "<leader>s", group = "Search/Sort" },
				{ "<leader>t", group = "Toggle/Terminal" },
				{ "<leader>u", group = "UI / Toggles" },
				{ "<leader>w", group = "Workspace" },
				{ "<leader>x", group = "Trouble" },
				{ "<leader>z", desc = "Zen Mode" },
				{ "<leader>c", group = "Code", mode = "v" },
				{ "<leader>d", group = "Debug", mode = "v" },
				{ "<leader>g", group = "Git", mode = "v" },
				{ "<leader>s", group = "Surround", mode = "v" },
				{ "<leader>p", desc = "Paste (keep clipboard)", mode = "v" },
				{
					"<leader>wk",
					function()
						require("which-key").show()
					end,
					desc = "Show All Keymaps (Which-Key)",
				},
			})
		end,
	},

	-- ---------------------------------------------------------------------------
	-- mini.animate: Smooth scrolling and window transitions
	-- ---------------------------------------------------------------------------
	{
		"echasnovski/mini.animate",
		version = "*",
		event = "VeryLazy",
		config = function()
			require("mini.animate").setup({
				cursor = { enable = false }, -- disable cursor animation as it can feel laggy
				scroll = { enable = true },  -- smooth scrolling
				window = { enable = true },  -- window opening/closing animations
			})
		end,
	},

	-- ---------------------------------------------------------------------------
	-- todo-comments.nvim: Highlight TODOs, FIXMEs, etc.
	-- ---------------------------------------------------------------------------
	{
		"folke/todo-comments.nvim",
		dependencies = { "nvim-lua/plenary.nvim" },
		event = { "BufReadPost", "BufNewFile" },
		keys = {
			{ "]t", function() require("todo-comments").jump_next() end, desc = "Next todo comment" },
			{ "[t", function() require("todo-comments").jump_prev() end, desc = "Previous todo comment" },
		},
		opts = {
			colors = {
				error = { "DiagnosticError", "ErrorMsg", "#DC2626" },
				warning = { "DiagnosticWarn", "WarningMsg", "#FBBF24" },
				info = { "DiagnosticInfo", "#2563EB" },
				hint = { "DiagnosticHint", "#10B981" },
				default = { "Identifier", "#C3AEE8" }, -- Elsecaller Purple for default
				test = { "Identifier", "#FF00FF" }
			},
		},
	},

	-- ---------------------------------------------------------------------------
	-- Colorizer: Show hex colors visually
	-- ---------------------------------------------------------------------------
	{
		"NvChad/nvim-colorizer.lua",
		event = { "BufReadPost", "BufNewFile" },
		opts = {
			user_default_options = {
				css = true,
				tailwind = true,
			},
		},
	},

	-- ---------------------------------------------------------------------------
	-- Noice: Better UI for messages, cmdline, and popups
	-- ---------------------------------------------------------------------------
	-- Replaces the default command line at the bottom with a centered popup,
	-- shows search results count, and makes notifications prettier.
	{
		"folke/noice.nvim",
		event = "VeryLazy",
		dependencies = {
			"MunifTanjim/nui.nvim", -- UI components library
			"rcarriga/nvim-notify", -- Pretty notification popups
		},

		config = function()
			require("noice").setup({
				lsp = {
					-- Use Noice for LSP hover/signature instead of defaults
					override = {
						["vim.lsp.util.convert_input_to_markdown_lines"] = true,
						["vim.lsp.util.stylize_markdown"] = true,
						["cmp.entry.get_documentation"] = true,
					},
				},
				presets = {
					bottom_search = true, -- Classic search at bottom
					command_palette = true, -- Centered command popup
					long_message_to_split = true, -- Long messages go to a split
					inc_rename = false, -- Don't use for rename
					lsp_doc_border = true, -- Add border to LSP hover docs
				},
				routes = {
					-- Skip "written" messages on save so they don't spam notifications
					{
						filter = {
							event = "msg_show",
							kind = "",
							find = "written",
						},
						opts = { skip = true },
					},
				},
			})
		end,
	},

	-- ---------------------------------------------------------------------------
	-- Dressing: Better vim.ui.select and vim.ui.input
	-- ---------------------------------------------------------------------------
	-- When Neovim asks you to pick something from a list or type input,
	-- this makes those popups look much nicer.
	{
		"stevearc/dressing.nvim",
		event = "VeryLazy",
		opts = {}, -- Use defaults — they're already great
	},

	-- ---------------------------------------------------------------------------
	-- Snacks.nvim: Quality of life and Dashboard (replaces Alpha)
	-- ---------------------------------------------------------------------------
	-- Using Snacks dashboard because it natively supports running terminal
	-- commands (like ascii-image-converter) to render 24-bit ANSI colors!
	{
		"folke/snacks.nvim",
		priority = 1000,
		lazy = false,
		opts = {
			dashboard = {
				width = 44,
				sections = {
					{
						padding = 1,
						text = {
							-- Sleek centered Windrunner Neovim text art
							{ [[               _   __               _                 ]].."\n", hl = "SnacksHeaderGradient1" },
							{ [[              / | / /__  ____ _   _(_)____ ___        ]].."\n", hl = "SnacksHeaderGradient2" },
							{ [[             /  |/ / _ \/ __ \ | / / / __ `__ \       ]].."\n", hl = "SnacksHeaderGradient3" },
							{ [[            / /|  /  __/ /_/ / |/ / / / / / / /       ]].."\n", hl = "SnacksHeaderGradient4" },
							{ [[           /_/ |_/\___/\____/|___/_/_/ /_/ /_/        ]].."\n", hl = "SnacksHeaderGradient5" },
							{ [[                      ⚡ Windrunner ⚡                 ]].."\n", hl = "SnacksHeaderGradient7" },
						},
					},
					{
						section = "keys",
						padding = 1,
					},
					{
						icon = " ",
						title = "Recent Files",
						section = "recent_files",
						indent = 1,
						padding = 1,
						limit = 6,
					},
					{
						padding = 1,
						align = "center",
						text = {
							{ "“Life before death. Strength before weakness. Journey before destination.” ⚔️", hl = "AlphaFooter" },
						},
					},
				},
				preset = {
					keys = {
						{ icon = " ", key = "f", desc = "Find File", action = ":lua Snacks.dashboard.pick('files')" },
						{ icon = " ", key = "g", desc = "Find Text", action = ":lua Snacks.dashboard.pick('live_grep')" },
						{ icon = " ", key = "n", desc = "New File", action = ":ene | startinsert" },
						{ icon = "󰙅 ", key = "t", desc = "File Tree", action = ":NvimTreeToggle" },
						{ icon = " ", key = "e", desc = "Yazi", action = ":Yazi cwd" },
						{ icon = "󰔎 ", key = "T", desc = "Themes", action = ":Themery" },
						{ icon = " ", key = "s", desc = "Session", action = ":lua require('persistence').load()" },
						{ icon = "󰒲 ", key = "L", desc = "Lazy", action = ":Lazy" },
						{ icon = " ", key = "q", desc = "Quit", action = ":qa" },
					},
				},
			},
			-- You can enable other snacks features here if you'd like
			picker = { enabled = true },
			notifier = { enabled = true },
			quickfile = { enabled = true },
			terminal = { enabled = true },
			lazygit = { enabled = true },
			gitbrowse = { enabled = true },
			words = { enabled = true },
			zen = { enabled = true },
			dim = { enabled = true },
			scratch = { enabled = true },
			rename = { enabled = true },
			bufdelete = { enabled = true },
		},
		keys = {
			-- Snacks specific keymaps
			{ "<leader>t", function() Snacks.terminal() end, desc = "[T]oggle Terminal" },
			{ "<leader>gg", function() Snacks.lazygit() end, desc = "[G]it [G]ui (Lazygit)" },
			{ "<leader>gb", function() Snacks.gitbrowse() end, desc = "[G]it [B]rowse" },
			{ "<leader>gl", function() Snacks.picker.git_log() end, desc = "[G]it [L]og" },
			{ "<leader>gS", function() Snacks.picker.git_status() end, desc = "[G]it [S]tatus" },
			{ "<leader>z", function() Snacks.zen() end, desc = "[Z]en Mode" },
			{ "<leader>d", function() Snacks.dim() end, desc = "[D]im Mode" },
			{ "<leader>.", function() Snacks.scratch() end, desc = "[.] Scratch Buffer" },
			{ "<leader>bd", function() Snacks.bufdelete() end, desc = "[B]uffer [D]elete" },
			{ "<leader>rn", function() Snacks.rename.rename_file() end, desc = "[R]e[N]ame File" },
			{ "<leader>nh", function() Snacks.notifier.show_history() end, desc = "[N]otification [H]istory" },
			
			-- Toggles
			{ "<leader>uw", function() Snacks.toggle.line_wrap():toggle() end, desc = "Toggle [W]rap" },
			{ "<leader>us", function() Snacks.toggle.spell():toggle() end, desc = "Toggle [S]pelling" },
			{ "<leader>ud", function() Snacks.toggle.diagnostics():toggle() end, desc = "Toggle [D]iagnostics" },
			{ "<leader>un", function() Snacks.toggle.line_number():toggle() end, desc = "Toggle Line [N]umber" },
		},
		config = function(_, opts)
			local gradient = {
				"#001f3f", "#003366", "#004080", "#0059b3", 
				"#0073e6", "#008cff", "#33a6ff", "#66c0ff"
			}
			local function apply_gradient()
				local tf = vim.g.theme_format
				if tf and tf.colors then
					local c = tf.colors
					local g = { c.blue, c.primary, c.cyan, c.secondary, c.magenta, c.cyan, c.yellow, c.primary }
					for i, color in ipairs(g) do
						vim.api.nvim_set_hl(0, "SnacksHeaderGradient" .. i, { fg = color, bold = true })
					end
					return
				end
				for i, color in ipairs(gradient) do
					vim.api.nvim_set_hl(0, "SnacksHeaderGradient" .. i, { fg = color, bold = true })
				end
			end
			-- Apply immediately
			apply_gradient()
			-- Re-apply when colorscheme changes
			vim.api.nvim_create_autocmd("ColorScheme", {
				callback = apply_gradient,
			})
			require("snacks").setup(opts)
		end,
	},
}
