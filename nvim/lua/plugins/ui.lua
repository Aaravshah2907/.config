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
						{
							recording_macro,
							color = function()
								local tf = vim.g.theme_format
								return { fg = (tf and tf.colors and tf.colors.yellow) or "#FFD700", gui = "bold" }
							end,
						},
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
						"quickfix",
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
					"lazy",
					"mason",
					"snacks_terminal",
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
					local tf = vim.g.theme_format
					table.insert(label, { directory .. "/", guifg = (tf and tf.colors and tf.colors.muted) or "#708090" })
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
	-- Bufferline: Tabs at the top of the screen + Tabnv workspaces on the right
	-- ---------------------------------------------------------------------------
	{
		"akinsho/bufferline.nvim",
		version = "*",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		event = "VeryLazy",

		config = function()
			local function theme_colors()
				local tf = vim.g.theme_format
				if tf and tf.colors then return tf.colors, tf.hi_fg or tf.colors.bg end
				return {
					bg = "#111216",
					bg_alt = "#181A21",
					surface = "#232630",
					fg = "#E4E9EF",
					muted = "#8B95A3",
					primary = "#6CB4D8",
					red = "#DE776E",
					yellow = "#E3C878",
				}, "#111216"
			end

			local function parse_tabnv_segments(raw, active_hl, inactive_hl)
				local out = {}
				if type(raw) ~= "string" or raw == "" then return out end
				for hl_group, text in raw:gmatch("%%#([%w_]+)#(.-)%%%*") do
					local clean = text:gsub("%%%%", "%%")
					if clean:match("%S") then
						local active = hl_group == "Directory" or hl_group == "TabLineSel"
						table.insert(out, {
							text = clean,
							link = active and active_hl or inactive_hl,
						})
					end
				end
				return out
			end

			local function setup_bufferline()
				local c, hi = theme_colors()
				-- Use dedicated linked highlight groups so bufferline's `default = true` never freezes stale active colors
				vim.api.nvim_set_hl(0, "TabnvWsActive", { fg = hi, bg = c.primary, bold = true })
				vim.api.nvim_set_hl(0, "TabnvWsInactive", { fg = c.muted, bg = c.bg_alt })
				vim.api.nvim_set_hl(0, "TabnvWsName", { fg = c.fg, bg = c.surface, bold = true })
				vim.api.nvim_set_hl(0, "TabnvTabActive", { fg = hi, bg = c.secondary or c.primary, bold = true })
				vim.api.nvim_set_hl(0, "TabnvTabInactive", { fg = c.subtext or c.muted, bg = c.bg_alt })

				require("bufferline").setup({
					options = {
						numbers = "ordinal",
						diagnostics = "nvim_lsp",
						diagnostics_indicator = function(count, level)
							local icon = level:match("error") and " " or " "
							return " " .. icon .. count
						end,
						separator_style = "thin",
						show_buffer_close_icons = true,
						show_close_icon = false,
						always_show_bufferline = true,
						indicator = { style = "underline" },
						hover = {
							enabled = true,
							delay = 200,
							reveal = { "close" },
						},
						custom_areas = {
							right = function()
								local ok, ws = pcall(require, "tabnv.workspace")
								if not ok then return {} end
								local items = parse_tabnv_segments(ws.tabline_workspaces(), "TabnvWsActive", "TabnvWsInactive")
								local ws_name = ws.get_active_workspace_name()
								if type(ws_name) == "string" and ws_name ~= "" then
									table.insert(items, { text = " " .. ws_name .. " ", link = "TabnvWsName" })
								end
								local tabs = parse_tabnv_segments(ws.tabline_tabs(), "TabnvTabActive", "TabnvTabInactive")
								for _, t in ipairs(tabs) do
									table.insert(items, t)
								end
								return items
							end,
						},
					},
					highlights = {
						fill = { bg = c.bg_alt },
						background = { fg = c.muted, bg = c.bg_alt },
						buffer_selected = { fg = c.fg, bg = c.surface, bold = true, italic = false },
						separator = { fg = c.bg_alt, bg = c.bg_alt },
						separator_selected = { fg = c.bg_alt, bg = c.surface },
						indicator_selected = { fg = c.primary, bg = c.surface },
					},
				})
			end

			setup_bufferline()
			vim.api.nvim_create_autocmd("ColorScheme", { callback = setup_bufferline })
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
				{ "<leader>w", group = "Save" },
				{ "<leader>W", group = "Workspaces (Tabnv)" },
				{ "<leader>Wm", group = "Move Tab to Workspace" },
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
		config = function()
			local function setup_todo()
				local tf = vim.g.theme_format
				local c = tf and tf.colors or {}
				require("todo-comments").setup({
					colors = {
						error = { "DiagnosticError", "ErrorMsg", c.red or "#DE776E" },
						warning = { "DiagnosticWarn", "WarningMsg", c.yellow or "#E3C878" },
						info = { "DiagnosticInfo", c.blue or "#749EC2" },
						hint = { "DiagnosticHint", c.cyan or "#89C4D9" },
						default = { "Identifier", c.magenta or "#B8A1D9" },
						test = { "Identifier", c.orange or "#CC8850" },
					},
				})
			end
			setup_todo()
			vim.api.nvim_create_autocmd("ColorScheme", { callback = setup_todo })
		end,
	},

	-- ---------------------------------------------------------------------------
	-- Snacks.nvim: Notifier, Input, Terminal, Lazygit, Zen, Scratch, Bufdelete
	-- ---------------------------------------------------------------------------
	{
		"folke/snacks.nvim",
		priority = 1000,
		lazy = false,
		opts = {
			dashboard = { enabled = false },
			picker = { enabled = false },
			notifier = { enabled = true },
			input = { enabled = true },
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
			{ "<C-\\>", function() Snacks.terminal() end, mode = { "n", "t" }, desc = "Toggle Terminal" },
			{ "<leader>gg", function() Snacks.lazygit() end, desc = "[G]it [G]ui (Lazygit)" },
			{ "<leader>gb", function() Snacks.gitbrowse() end, desc = "[G]it [B]rowse" },
			{ "<leader>z", function() Snacks.zen() end, desc = "[Z]en Mode" },
			{ "<leader>d", function() Snacks.dim() end, desc = "[D]im Mode" },
			{ "<leader>.", function() Snacks.scratch() end, desc = "[.] Scratch Buffer" },
			{ "<leader>bd", function() Snacks.bufdelete() end, desc = "[B]uffer [D]elete" },
			{ "<leader>fN", function() Snacks.rename.rename_file() end, desc = "[F]ile Re[N]ame" },
			{ "<leader>nh", function() Snacks.notifier.show_history() end, desc = "[N]otification [H]istory" },
			{ "<leader>uw", function() Snacks.toggle.line_wrap():toggle() end, desc = "Toggle [W]rap" },
			{ "<leader>us", function() Snacks.toggle.spell():toggle() end, desc = "Toggle [S]pelling" },
			{ "<leader>ud", function() Snacks.toggle.diagnostics():toggle() end, desc = "Toggle [D]iagnostics" },
			{ "<leader>un", function() Snacks.toggle.line_number():toggle() end, desc = "Toggle Line [N]umber" },
		},
	},
}
