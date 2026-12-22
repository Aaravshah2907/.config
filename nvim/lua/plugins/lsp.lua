-- =============================================================================
-- LSP: Language Server Protocol — Your Code Intelligence Engine
-- =============================================================================
-- LSP is what gives you IDE-like features:
--   • Go to definition (gd)
--   • Find all references (gr)
--   • Hover documentation (K)
--   • Code actions like "auto import" (Space+ca)
--   • Rename across files (Space+rn)
--   • Error diagnostics (the squiggly underlines!)
--
-- Mason automatically downloads and installs the language servers you need.
-- =============================================================================

return {
	{
		"neovim/nvim-lspconfig",
		event = { "BufReadPre", "BufNewFile" }, -- Load when opening a file
		dependencies = {
			-- Mason: auto-installs LSP servers
			"williamboman/mason.nvim",
			"williamboman/mason-lspconfig.nvim",
			{ "folke/lazydev.nvim", ft = "lua", opts = {} },
			{ "antosha417/nvim-lsp-file-operations", config = true },
		},

		config = function()
			-- ── Capabilities ────────────────────────────────────────────────
			-- Tell LSP servers what our editor can do (e.g., snippet support).
			-- nvim-cmp adds extra capabilities for better completions.
			local capabilities = vim.lsp.protocol.make_client_capabilities()
			local ok, cmp_lsp = pcall(require, "cmp_nvim_lsp")
			if ok then
				capabilities = cmp_lsp.default_capabilities(capabilities)
			end

			-- ── on_attach: Keymaps That Activate When LSP Connects ────────
			-- These keymaps ONLY work in files where an LSP server is running.
			-- This prevents errors in files that don't have LSP support.
			vim.api.nvim_create_autocmd("LspAttach", {
				group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),
				callback = function(ev)
					local client = vim.lsp.get_client_by_id(ev.data.client_id)
					if client and client.name == "ruff" then
						-- Disable hover so pyright handles documentation
						client.server_capabilities.hoverProvider = false
					end

					local bufnr = ev.buf
					local map = function(keys, func, desc)
						vim.keymap.set("n", keys, func, { buffer = bufnr, desc = "LSP: " .. desc })
					end

					-- Navigation
					map("gd", function()
						require("telescope.builtin").lsp_definitions()
					end, "[G]oto [D]efinition")
					map("gD", vim.lsp.buf.declaration, "[G]oto [D]eclaration")
					map("gi", function()
						require("telescope.builtin").lsp_implementations()
					end, "[G]oto [I]mplementation")
					map("gr", function()
						require("telescope.builtin").lsp_references()
					end, "[G]oto [R]eferences")
					map("gt", function()
						require("telescope.builtin").lsp_type_definitions()
					end, "[G]oto [T]ype Definition")

					-- Information
					map("K", vim.lsp.buf.hover, "Hover Documentation")

					-- Actions
					map("<leader>ca", vim.lsp.buf.code_action, "[C]ode [A]ction")
					map("rn", vim.lsp.buf.rename, "[R]e[n]ame")

					-- Symbols
					map("<leader>ds", function()
						require("telescope.builtin").lsp_document_symbols()
					end, "[D]ocument [S]ymbols")
					map("<leader>ws", function()
						require("telescope.builtin").lsp_workspace_symbols()
					end, "[W]orkspace [S]ymbols")

					-- Diagnostics (errors/warnings)
					map("[d", vim.diagnostic.goto_prev, "Previous diagnostic")
					map("]d", vim.diagnostic.goto_next, "Next diagnostic")
					map("<leader>dl", vim.diagnostic.open_float, "Show [D]iagnostic [L]engthy details")
				end,
			})

			-- ── Configure Individual Servers (vim.lsp.config API) ────────────
			vim.lsp.config("*", {
				capabilities = capabilities,
			})

			vim.lsp.config("lua_ls", {
				settings = {
					Lua = {
						diagnostics = {
							globals = { "vim" },
						},
						workspace = {
							checkThirdParty = false,
							library = vim.api.nvim_get_runtime_file("", true),
						},
						telemetry = { enable = false },
					},
				},
			})

			vim.lsp.config("clangd", {
				cmd = {
					"clangd",
					"--background-index",
					"--clang-tidy",
					"--completion-style=detailed",
					"--fallback-style=llvm",
					"--header-insertion=iwyu",
					"--header-insertion-decorators",
					"--all-scopes-completion",
					"--pch-storage=memory",
					"--function-arg-placeholders=true",
				},
			})

			vim.lsp.config("texlab", {
				settings = {
					texlab = {
						build = {
							executable = "latexmk",
							args = { "-pdf", "-interaction=nonstopmode", "-synctex=1", "%f" },
							onSave = true,
						},
						forwardSearch = {
							executable = "/Applications/Skim.app/Contents/SharedSupport/displayline",
							args = { "%l", "%p", "%f" },
						},
						chktex = {
							onOpenAndSave = true,
						},
						diagnostics = {
							ignoredPatterns = { "^Overfull", "^Underfull" },
						},
					},
				},
			})

			vim.lsp.config("bashls", {
				filetypes = { "sh", "bash", "zsh" },
				settings = {
					bashIde = {
						globPattern = "*@(.sh|.inc|.bash|.command|.zsh)",
					},
				},
			})

			vim.lsp.config("rust_analyzer", {
				settings = {
					["rust-analyzer"] = {
						check = {
							command = "clippy",
						},
					},
				},
			})

			require("mason-lspconfig").setup({
				ensure_installed = {
					"html", -- HTML
					"cssls", -- CSS
					"ts_ls", -- JavaScript & TypeScript
					"jdtls", -- Java
					"lua_ls", -- Lua
					"marksman", -- Markdown
					"pyright", -- Python
					"ruff", -- Python linter & code action helper
					"clangd", -- C/C++
					"texlab", -- LaTeX LSP
					"bashls", -- Bash/Shell Scripting LSP
					"rust_analyzer", -- Rust LSP
				},
				automatic_enable = true,
			})

			-- Enable rust_analyzer if available on PATH (e.g. via rustup) outside Mason
			if vim.fn.executable("rust-analyzer") == 1 then
				vim.lsp.enable("rust_analyzer")
			end

			-- ── Diagnostic Display Settings ──────────────────────────────────
			-- How errors/warnings appear in the editor
			vim.diagnostic.config({
				virtual_text = {
					prefix = "●", -- Dot icon before inline error text
					spacing = 4,
				},
				signs = true, -- Show icons in the sign column
				underline = true, -- Underline the problematic code
				update_in_insert = false, -- Don't update diagnostics while typing
				severity_sort = true, -- Show errors before warnings
				float = {
					border = "rounded",
					source = true, -- Show which LSP server reported the error
				},
			})

			-- Custom icons for diagnostics in the sign column
			local signs = { Error = " ", Warn = " ", Hint = "󰌵 ", Info = " " }
			for type, icon in pairs(signs) do
				local hl = "DiagnosticSign" .. type
				vim.fn.sign_define(hl, { text = icon, texthl = hl, numhl = hl })
			end
		end,
	},
}
