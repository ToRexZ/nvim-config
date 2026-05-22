return {
  "stevearc/overseer.nvim",
  cmd = {
    "OverseerRun",
    "OverseerToggle",
    "OverseerOpen",
    "OverseerClose",
    "OverseerQuickAction",
    "OverseerTaskAction",
  },
  opts = {
    dap = true,
    task_list = {
      direction = "bottom",
      min_height = 12,
      max_height = 20,
      default_detail = 1,
    },
  },
  keys = {
    { "<leader>rt", "<cmd>OverseerToggle<cr>", desc = "Overseer: toggle task list" },
    { "<leader>ro", "<cmd>OverseerOpen<cr>", desc = "Overseer: Open" },
    { "<leader>rc", "<cmd>OverseerClose<cr>", desc = "Overseer: Close" },
    { "<leader>rr", "<cmd>OverseerRun<cr>", desc = "Overseer: run task" },
    { "<leader>ra", "<cmd>OverseerQuickAction<cr>", desc = "Overseer: task action" },
  },
}
