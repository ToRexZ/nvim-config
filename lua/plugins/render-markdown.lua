return {
  "MeanderingProgrammer/render-markdown.nvim",
  ft = { "markdown", "opencode_output" },
  opts = {
    file_types = { "markdown", "opencode_output" },
    heading = {
      enabled = true,
      sign = false,
    },
    code = {
      enabled = true,
      sign = false,
      width = "block",
    },
    bullet = {
      enabled = true,
    },
  },
}

-- return {
--   "OXY2DEV/markview.nvim",
--   lazy = false,
--   dependencies = {
--     "nvim-treesitter/nvim-treesitter",
--   },
--   ft = {"markdown", "opencode_output"},
--   opts = {
--     filetypes = {"markdown", "opencode_output"},
--     latex = { enabled = true },
--   }
-- }
