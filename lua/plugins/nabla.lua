return {
  "jbyuki/nabla.nvim",
  ft = { "markdown", "opencode_output" },
  config = function()
    vim.keymap.set("n", "<leader>um", function()
      require("nabla").toggle_virt()
    end, { desc = "Toggle LaTeX math rendering" })
  end,
}
