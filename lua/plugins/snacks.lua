return {
  {
    "folke/snacks.nvim",
    opts = function(_, opts)
      opts = opts or {}
      opts.picker = opts.picker or {}
      opts.picker.sources = opts.picker.sources or {}
      opts.picker.sources.projects = opts.picker.sources.projects or {}

      opts.picker.sources.projects.dirs = {
        "/workspace",
        "/workspace/monorepo",
        "~/dev",
      }
      opts.picker.sources.projects.patterns = { ".git" }

      return opts
    end,
  },
}
