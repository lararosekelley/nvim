--- Notes in a Jot vault: links, backlinks, daily notes and to-dos, on `jot lsp`
---
--- Author: @lararosekelley
--- Last Modified: November 29th, 2026

return {
  {
    "MeanderingProgrammer/render-markdown.nvim",
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "nvim-tree/nvim-web-devicons",
    },
    opts = {},
  },
  -- in a note, <CR> follows or makes a link, or ticks a to-do on its box; <BS> goes back and
  -- <Tab>/<S-Tab> move between links (see :help jot)
  {
    "greylocklabs/jot.nvim",
    ft = "markdown",
    cmd = "Jot",
    opts = {},
    keys = {
      { "<leader>ji", "<cmd>Jot index<cr>", desc = "Index" },
      { "<leader>jd", "<cmd>Jot today<cr>", desc = "Today's note" },
      { "<leader>jy", "<cmd>Jot yesterday<cr>", desc = "Yesterday's note" },
      { "<leader>jm", "<cmd>Jot tomorrow<cr>", desc = "Tomorrow's note" },
      { "<leader>jD", "<cmd>Jot diary<cr>", desc = "Diary" },
      { "<leader>jn", "<cmd>Jot new<cr>", desc = "New note" },
      { "<leader>jf", "<cmd>Jot find<cr>", desc = "Find a note" },
      { "<leader>js", "<cmd>Jot search<cr>", desc = "Search notes" },
      { "<leader>jl", "<cmd>Jot link<cr>", desc = "Insert a link" },
      { "<leader>jb", "<cmd>Jot backlinks<cr>", desc = "Backlinks" },
      { "<leader>jt", "<cmd>Jot todos<cr>", desc = "To-dos" },
      { "<leader>jT", "<cmd>Jot todos today<cr>", desc = "To-dos for today" },
      { "<leader>jg", "<cmd>Jot tags<cr>", desc = "Tags" },
      { "<leader>jr", "<cmd>Jot rename<cr>", desc = "Rename the note" },
      { "<leader>jo", "<cmd>Jot open<cr>", desc = "Open in the Jot app" },
      { "<leader>jS", "<cmd>Jot sync<cr>", desc = "Sync the vault" },
    },
  },
}
