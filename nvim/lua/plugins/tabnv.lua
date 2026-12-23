-- =============================================================================
-- Tabnv: Neovim-native Workspace & Terminal Multiplexer
-- =============================================================================
-- Workspaces & tabs live under <leader>W (Shift-W) to avoid clashing with
-- AeroSpace (Alt), smart-splits (<C-h/j/k/l>), tuxedo (<leader>t*), and Save (<leader>w).
-- =============================================================================

return {
	{
		"thiru/tabnv.nvim",
		event = "VeryLazy",
		config = function()
			local tabnv = require("tabnv")
			tabnv.setup({
				default_keymaps_enabled = false,
				lualine_enabled = false,
				os_notifications = true,
				terminal_options = {
					hide_cursorline = true,
					reset_scrolloff = true,
					hide_number = true,
					hide_relativenumber = true,
					hide_signcolumn = true,
				},
				ssh = {
					auto_reconnect = true,
					auto_rename_tab = true,
					password_detection = {
						enabled = true,
						patterns = {
							"password:$",
							"^Enter passphrase for key.*:$",
						},
					},
				},
			})

			local actions = tabnv.actions
			local map = vim.keymap.set

			-- Workspaces (<leader>W1..0, n/p/l/R, m1..0)
			for i = 1, 10 do
				local key = i == 10 and "0" or tostring(i)
				map("n", "<leader>W" .. key, function()
					actions.go_to_workspace(i)
				end, { desc = "Tabnv: Workspace " .. i })
				map("n", "<leader>Wm" .. key, function()
					actions.move_tab_to_workspace(i)
				end, { desc = "Tabnv: Move tab to workspace " .. i })
				map("n", "<leader>Wg" .. key, function()
					actions.go_to_tab(i)
				end, { desc = "Tabnv: Go to tab " .. i })
			end
			map("n", "<leader>Wn", actions.next_workspace, { desc = "Tabnv: Next workspace" })
			map("n", "<leader>Wp", actions.previous_workspace, { desc = "Tabnv: Previous workspace" })
			map("n", "<leader>Wl", actions.last_active_workspace, { desc = "Tabnv: Last workspace" })
			map("n", "<leader>WR", actions.rename_workspace, { desc = "Tabnv: Rename workspace" })

			-- Tabs & Terminals
			map("n", "<leader>Wt", actions.new_buffer_tab, { desc = "Tabnv: New buffer tab" })
			map("n", "<leader>WT", actions.new_terminal_tab, { desc = "Tabnv: New terminal tab" })
			map("n", "<leader>Wv", actions.new_vertical_split_terminal, { desc = "Tabnv: Vertical terminal" })
			map("n", "<leader>Wh", actions.new_horizontal_split_terminal, { desc = "Tabnv: Horizontal terminal" })
			map("n", "<leader>Wf", actions.new_floating_terminal, { desc = "Tabnv: Floating terminal" })
			map("n", "<leader>Wq", actions.close_tab, { desc = "Tabnv: Close tab" })
			map("n", "<leader>WQ", actions.force_exit, { desc = "Tabnv: Force exit" })
			map("n", "<leader>Wr", actions.rename_tab, { desc = "Tabnv: Rename tab" })
			map("n", "<leader>WP", actions.set_window_prefix, { desc = "Tabnv: Set window title prefix" })
			map("n", "<leader>W<", actions.move_tab_left, { desc = "Tabnv: Move tab left" })
			map("n", "<leader>W>", actions.move_tab_right, { desc = "Tabnv: Move tab right" })
			map({ "n", "t" }, "<C-S-h>", actions.previous_tab, { desc = "Tabnv: Previous tab" })
			map({ "n", "t" }, "<C-S-l>", actions.next_tab, { desc = "Tabnv: Next tab" })

			-- SSH Picker
			map("n", "<leader>Ws", actions.open_ssh_picker, { desc = "Tabnv: SSH picker" })

			-- Terminal ergonomics (replaces toggleterm mappings)
			map("t", "<Esc>", [[<C-\><C-n>]], { desc = "Exit terminal mode" })
			map("t", "jk", [[<C-\><C-n>]], { desc = "Exit terminal mode" })
			map("t", "<C-v>", actions.paste_system_clipboard, { desc = "Terminal: Paste clipboard" })
			map("t", "<C-S-v>", [[<C-\><C-n>pi]], { desc = "Terminal: Paste default register" })

			-- Sync terminal OSC 7 cwd into term:// buffer name so lualine git branch updates
			vim.api.nvim_create_autocmd("TermRequest", {
				group = vim.api.nvim_create_augroup("tabnv_osc7_lualine", { clear = true }),
				callback = function(ev)
					local buf = ev.buf
					if vim.bo[buf].buftype ~= "terminal" then return end
					local uri = ev.data and ev.data.sequence and ev.data.sequence:match("\027%]7;(.*)")
					if not uri then return end
					uri = uri:gsub("\007$", ""):gsub("\027\\$", "")
					local path = uri:match("^file://[^/]*(/.*)$")
					if not path then return end
					local ok, cwd = pcall(vim.uri.to_fname, "file://" .. path)
					if not ok or vim.fn.isdirectory(cwd) ~= 1 then return end
					local name = vim.api.nvim_buf_get_name(buf)
					local suffix = name:match("^term://.-(//.*)$")
					if not suffix then return end
					local new_name = "term://" .. cwd .. suffix
					if new_name == name then return end
					vim.api.nvim_buf_set_name(buf, new_name)
					if vim.api.nvim_get_current_buf() == buf then
						local branch_ok, branch = pcall(require, "lualine.components.branch.git_branch")
						if branch_ok then branch.find_git_dir() end
						local ll_ok, lualine = pcall(require, "lualine")
						if ll_ok then lualine.refresh() end
					end
				end,
			})
		end,
	},
}
