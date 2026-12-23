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

			local function tabnv_highlights()
				local tf = vim.g.theme_format
				local c = (tf and tf.colors) or {
					bg = "#111216",
					bg_alt = "#181A21",
					surface = "#232630",
					fg = "#E4E9EF",
					muted = "#8B95A3",
					primary = "#6CB4D8",
					secondary = "#D9A760",
				}
				local hi = (tf and tf.hi_fg) or c.bg
				vim.api.nvim_set_hl(0, "TabnvTabSel", { fg = hi, bg = c.primary, bold = true })
				vim.api.nvim_set_hl(0, "TabnvTab", { fg = c.muted, bg = c.surface })
				vim.api.nvim_set_hl(0, "TabnvWsSel", { fg = hi, bg = c.secondary or c.primary, bold = true })
				vim.api.nvim_set_hl(0, "TabnvWs", { fg = c.muted, bg = c.bg_alt })
			end

			_G._tabnv_click_tab = function(idx)
				local ok, tabnv = pcall(require, "tabnv")
				if ok then
					tabnv.actions.go_to_tab(idx)
					vim.cmd("redrawtabline")
				end
			end

			local function tabnv_current_tabs()
				local ok_ws, ws = pcall(require, "tabnv.workspace")
				local ok_u, u = pcall(require, "tabnv.utils")
				if not ok_ws or not ok_u or not ws.state.active_workspace then return "" end

				local current_tab = vim.api.nvim_get_current_tabpage()
				local parts = {}
				local visible_idx = 0
				for _, tab in ipairs(ws.state.active_workspace.tabs or {}) do
					if vim.api.nvim_tabpage_is_valid(tab) then
						visible_idx = visible_idx + 1
						local ok_name, name = pcall(u.get_tab_name, tab)
						local label = (ok_name and name) or ""
						if label == "" or label == "[No Name]" then
							local tabnr = vim.api.nvim_tabpage_get_number(tab)
							label = vim.fn.fnamemodify(vim.fn.getcwd(-1, tabnr), ":t")
						end
						local icon = u.is_terminal_tab(tab) and "" or "󰈙"
						local agent_active, proc_running = false, false
						for _, win in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
							local b = vim.api.nvim_win_get_buf(win)
							if vim.b[b].tabnv_osc94_active then agent_active = true end
						end
						for _, b in ipairs(vim.api.nvim_list_bufs()) do
							if vim.b[b].tabnv_osc133_start_tab == tab then proc_running = true end
						end
						local indicator = agent_active and "✦ " or (proc_running and "◉ " or "")
						local hl = (tab == current_tab) and "%#TabnvTabSel#" or "%#TabnvTab#"
						local pill = string.format("%s %d %s %s%s %%*", hl, visible_idx, icon, indicator, label:gsub("%%", "%%%%"))
						table.insert(parts, string.format("%%%d@v:lua._tabnv_click_tab@%s%%T", visible_idx, pill))
					end
				end
				return table.concat(parts)
			end

			_G._tabnv_click_ws = function(id)
				local ok, ws = pcall(require, "tabnv.workspace")
				if ok then
					ws.go_to_workspace_by_index(id)
					vim.cmd("redrawtabline")
				end
			end

			local function tabnv_workspaces()
				local ok, ws = pcall(require, "tabnv.workspace")
				if not ok then return "" end
				local raw = ws.tabline_workspaces()
				if type(raw) ~= "string" or raw == "" then return "" end
				local styled = raw:gsub("%%#Directory#", "%%#TabnvWsSel#"):gsub("%%#Whitespace#", "%%#TabnvWs#")
				-- Wrap each workspace pill in a tabline click handler (%<id>@v:lua._tabnv_click_ws@...%T)
				return (styled:gsub("(%%#TabnvWs[Sel]*#%s*(%d+)[^%%]*%%%*)", function(seg, id)
					return string.format("%%%s@v:lua._tabnv_click_ws@%s%%T", id, seg)
				end))
			end

			local function tabnv_workspace_name()
				local ok, ws = pcall(require, "tabnv.workspace")
				if not ok then return "" end
				return ws.get_active_workspace_name() or ""
			end

			local function setup_lualine()
				tabnv_highlights()
				require("lualine").setup({
					options = {
						theme = build_lualine_theme(),
						always_show_tabline = true,
						section_separators = { left = "", right = "" },
						component_separators = { left = "", right = "" },
						globalstatus = true,
						disabled_filetypes = {
							statusline = { "alpha", "dashboard", "snacks_dashboard" },
						},
					},
					tabline = {
						lualine_a = {
							{ tabnv_current_tabs, padding = { left = 0, right = 0 } },
						},
						lualine_y = {
							{ tabnv_workspaces, padding = { left = 0, right = 0 } },
						},
						lualine_z = {
							tabnv_workspace_name,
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
				{ "<leader>Wg", group = "Go to Tab" },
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
