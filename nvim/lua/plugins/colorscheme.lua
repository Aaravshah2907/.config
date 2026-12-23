-- Primary theme is loaded from ~/.local/share/theme-format/nvim.lua (managed by `theme` CLI).
-- Catppuccin is kept only as a fallback when theme-format has not been generated yet.
return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    lazy = false,
    config = function()
      if vim.fn.filereadable(vim.fn.expand("~/.local/share/theme-format/nvim.lua")) == 1 then
        vim.cmd.colorscheme("theme_format")
        return
      end

      require("catppuccin").setup({
        flavour = "mocha",
        transparent_background = true,
        integrations = {
          cmp = true,
          treesitter = true,
          telescope = { enabled = true },
          gitsigns = true,
          native_lsp = { enabled = true },
          indent_blankline = { enabled = true },
          which_key = true,
        },
      })
      vim.cmd.colorscheme("catppuccin-mocha")
    end,
  },
}
