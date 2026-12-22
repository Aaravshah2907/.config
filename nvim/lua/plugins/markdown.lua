return {
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown", "Avante" },
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
    opts = {
      latex = {
        -- Disabled to avoid requiring utftex/latex2text and the latex treesitter parser.
        enabled = false,
      },
      heading = {
        enabled = true,
        icons = { "◆ ", "◇ ", "◈ ", "▸ ", "▹ ", "▪ " },
      },
      bullet = {
        enabled = true,
        icons = { "●", "○", "◆", "◇" },
      },
      checkbox = {
        enabled = true,
        unchecked = { icon = "☐ " },
        checked = { icon = "☑ " },
      },
      code = {
        enabled = true,
        sign = true,
        style = "full",
      },
    },
  },
}
