return {
  "MeanderingProgrammer/render-markdown.nvim",
  -- Trying markview.nvim instead; flip this (and disable markview) to switch back.
  enabled = false,
  dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
  ft = { "markdown" },
  opts = {},
  keys = {
    { "<leader>tm", "<cmd>RenderMarkdown toggle<cr>", desc = "Toggle markdown render" },
  },
}
