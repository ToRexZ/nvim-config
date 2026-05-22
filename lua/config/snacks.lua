require("snacks").setup({
  picker = {
    sources = {
      projects = {
        dirs = {
          "/workspace",
          "~/dev",
        },
        patterns = { ".git" },
      },
    },
  },
})
