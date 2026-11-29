--- Browse and search help docs, keymaps, LSP symbols, diagnostics, git, files, and more
---
--- Author: @lararosekelley
--- Last Modified: November 29th, 2026

local Snacks = require("snacks")
local icons = require("config.icons").icons.whichkey
local plugin_enabled = require("utils").plugin_enabled

return {
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts_extend = { "spec" },
    opts = {
      preset = "helix",
      defaults = {},
      spec = {
        {
          mode = { "n", "v" },
          { "<leader>a", group = "Avante (AI)", icon = { icon = icons.ai, color = "pink" } },
          { "<leader>c", group = "Code Actions" },
          { "<leader>d", group = "Diagnostics / Debug", icon = { icon = icons.diagnostics, color = "green" } },
          { "<leader>f", group = "Find", icon = { icon = icons.find, color = "green" } },
          { "<leader>g", group = "Git" },
          { "<leader>k", group = "Kubernetes", icon = { icon = icons.kubernetes, color = "blue" } },
          { "<leader>l", group = "LSP", icon = { icon = icons.lsp, color = "purple" } },
          { "<leader>s", group = "Search", icon = { icon = icons.search, color = "green" } },
          { "<leader>u", group = "Spelling & Grammar", icon = { icon = icons.ui, color = "cyan" } },
          { "<leader>q", group = "Session", icon = { icon = icons.session, color = "orange" } },
          { "<leader>S", group = "Scratch", icon = { icon = icons.scratch, color = "pink" } },
          { "<leader>t", group = "Terminal", icon = { icon = icons.terminal, color = "green" } },
          { "<leader>T", group = "Splits", icon = { icon = icons.splits, color = "cyan" } },
          { "<leader>W", group = "Wiki", icon = { icon = icons.wiki, color = "orange" } },
          { "d", group = "Delete", icon = { icon = icons.delete, color = "red" } },
          { "[", group = "Prev", icon = { icon = icons.prev, color = "blue" } },
          { "]", group = "Next", icon = { icon = icons.next, color = "blue" } },
          { "g", group = "Goto", icon = { icon = icons.go, color = "yellow" } },
          { "gx", desc = "Open with system app" }, -- add better description
          { "z", group = "Fold", icon = { icon = icons.fold, color = "orange" } },
          {
            "<leader>b",
            group = "Buffer",
            expand = function()
              return require("which-key.extras").expand.buf()
            end,
          },
          {
            "<leader>w",
            group = "Windows",
            proxy = "<c-w>",
            expand = function()
              return require("which-key.extras").expand.win()
            end,
          },
        },
      },
    },
    keys = {
      {
        "<leader>?",
        function()
          require("which-key").show({ global = false })
        end,
        desc = "Buffer Local Keymaps (which-key)",
      },
      {
        "<c-w><space>",
        function()
          require("which-key").show({ keys = "<c-w>", loop = true })
        end,
        desc = "Persist Until ESC Key Hit (which-key)",
      },
    },
  },
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    opts = {
      bigfile = { enabled = true },
      dashboard = { enabled = true },
      explorer = { enabled = true },
      -- render-markdown renders LaTeX math itself
      image = { enabled = true, math = { enabled = false } },
      indent = { enabled = true },
      input = { enabled = true },
      notifier = {
        enabled = true,
        timeout = 3000,
      },
      picker = { enabled = true },
      quickfile = { enabled = true },
      scope = { enabled = true },
      scroll = { enabled = true },
      statuscolumn = { enabled = true },
      words = { enabled = true },
      styles = {
        notification = {
          { wrap = true },
        },
      },
    },
    config = function(_, opts)
      local notify = vim.notify
      require("snacks").setup(opts)
      -- HACK: restore vim.notify after snacks setup and let noice.nvim take
      -- over
      -- this is needed to have early notifications show up in noice history
      if plugin_enabled("noice.nvim") then
        vim.notify = notify
      end
    end,
    keys = {
      -- buffers
      {
        "<leader>bd",
        function()
          Snacks.bufdelete()
        end,
        desc = "Delete Buffer",
      },
      -- find
      {
        "<leader>fa",
        function()
          Snacks.picker.autocmds()
        end,
        desc = "Autocmds",
      },
      {
        "<leader>fb",
        function()
          Snacks.picker.buffers()
        end,
        desc = "Buffers",
      },
      {
        "<leader>fc",
        function()
          Snacks.picker.commands()
        end,
        desc = "Commands",
      },
      {
        "<leader>fC",
        function()
          Snacks.picker.command_history()
        end,
        desc = "Command History",
      },
      {
        "<leader>fd",
        function()
          Snacks.picker.diagnostics()
        end,
        desc = "Diagnostics",
      },
      {
        "<leader>fD",
        function()
          Snacks.picker.diagnostics_buffer()
        end,
        desc = "Buffer Diagnostics",
      },
      {
        "<leader>ff",
        function()
          Snacks.picker.files({ hidden = true, exclude = { ".home" } })
        end,
        desc = "Files",
      },
      {
        "<leader>fg",
        function()
          Snacks.picker.git_files()
        end,
        desc = "Git Files",
      },
      {
        "<leader>fh",
        function()
          Snacks.picker.help()
        end,
        desc = "Help Pages",
      },
      {
        "<leader>fH",
        function()
          Snacks.picker.highlights()
        end,
        desc = "Highlights",
      },
      {
        "<leader>fi",
        function()
          Snacks.picker.icons()
        end,
        desc = "Icons",
      },
      {
        "<leader>fk",
        function()
          Snacks.picker.keymaps()
        end,
        desc = "Keymaps",
      },
      {
        "<leader>fj",
        function()
          Snacks.picker.jumps()
        end,
        desc = "Jumps",
      },
      {
        "<leader>fl",
        function()
          Snacks.picker.loclist()
        end,
        desc = "Location List",
      },
      {
        "<leader>fm",
        function()
          Snacks.picker.man()
        end,
        desc = "Man Pages",
      },
      {
        "<leader>fM",
        function()
          Snacks.picker.marks()
        end,
        desc = "Marks",
      },
      {
        "<leader>fn",
        function()
          Snacks.picker.notifications()
        end,
        desc = "Notification History",
      },
      {
        "<leader>fp",
        function()
          Snacks.picker.projects()
        end,
        desc = "Projects",
      },
      {
        "<leader>fP",
        function()
          Snacks.picker.lazy()
        end,
        desc = "Plugin Spec",
      },
      {
        "<leader>fq",
        function()
          Snacks.picker.qflist()
        end,
        desc = "Quickfix List",
      },
      {
        "<leader>fr",
        function()
          Snacks.picker.recent({ hidden = true, exclude = { ".home" } })
        end,
        desc = "Recent Files",
      },
      {
        "<leader>fR",
        function()
          Snacks.picker.registers()
        end,
        desc = "Registers",
      },
      {
        "<leader>fs",
        function()
          Snacks.picker.search_history()
        end,
        desc = "Search History",
      },
      {
        "<leader>fS",
        function()
          Snacks.picker.smart({ hidden = true, exclude = { ".home" } })
        end,
        desc = "Smart Find Files",
      },
      {
        "<leader>ft",
        function()
          Snacks.picker.colorschemes()
        end,
        desc = "Themes",
      },
      {
        "<leader>fu",
        function()
          Snacks.picker.undo()
        end,
        desc = "Undo History",
      },
      -- git
      {
        "<leader>gb",
        function()
          Snacks.picker.git_branches()
        end,
        desc = "Git Branches",
      },
      {
        "<leader>gB",
        function()
          Snacks.gitbrowse()
        end,
        desc = "Git Browse",
        mode = { "n", "v" },
      },
      {
        "<leader>gd",
        function()
          Snacks.picker.git_diff()
        end,
        desc = "Git Diff",
      },
      {
        "<leader>gf",
        function()
          Snacks.picker.git_log_file()
        end,
        desc = "Git Log File",
      },
      {
        "<leader>gu",
        function()
          Snacks.lazygit()
        end,
        desc = "Git UI",
      },
      {
        "<leader>gl",
        function()
          Snacks.picker.git_log()
        end,
        desc = "Git Log",
      },
      {
        "<leader>gL",
        function()
          Snacks.picker.git_log_line()
        end,
        desc = "Git Log Line",
      },
      {
        "<leader>gs",
        function()
          Snacks.picker.git_status()
        end,
        desc = "Git Status",
      },
      {
        "<leader>gS",
        function()
          Snacks.picker.git_stash()
        end,
        desc = "Git Stash",
      },
      {
        "<leader>gy",
        function()
          Snacks.gitbrowse.open({
            open = function(url)
              vim.fn.setreg("+", url)
              Snacks.notify("Copied link to clipboard")
            end,
          })
        end,
        desc = "Copy Git Link to Clipboard",
        mode = { "n", "v" },
      },
      -- LSP "goto" commands (under "g" prefix)
      {
        "gd",
        function()
          Snacks.picker.lsp_definitions()
        end,
        desc = "Goto Definition",
      },
      {
        "gD",
        function()
          Snacks.picker.lsp_declarations()
        end,
        desc = "Goto Declaration",
      },
      {
        "gR",
        function()
          Snacks.picker.lsp_references()
        end,
        desc = "References",
      },
      {
        "gs",
        function()
          Snacks.win({
            on_win = function()
              Snacks.picker.lsp_definitions()
            end,
            position = "right",
            width = 0.5,
            height = 0.5,
          })
        end,
        desc = "Goto Definition (vsplit)",
      },
      {
        "gS",
        function()
          Snacks.win({
            on_win = function()
              Snacks.picker.lsp_definitions()
            end,
            position = "bottom",
            width = 0.5,
            height = 0.5,
          })
        end,
        desc = "Goto Definition (split)",
      },
      {
        "gI",
        function()
          Snacks.picker.lsp_implementations()
        end,
        desc = "Goto Implementation",
      },
      {
        "gy",
        function()
          Snacks.picker.lsp_type_definitions()
        end,
        desc = "Goto T[y]pe Definition",
      },
      {
        "K",
        function()
          vim.lsp.buf.hover()
        end,
        desc = "Show Definition",
      },
      -- LSP leader commands
      {
        "<leader>ls",
        function()
          Snacks.picker.lsp_symbols()
        end,
        desc = "LSP Symbols",
      },
      {
        "<leader>lS",
        function()
          Snacks.picker.lsp_workspace_symbols()
        end,
        desc = "LSP Workspace Symbols",
      },
      -- search (grep)
      {
        "<leader>sB",
        function()
          Snacks.picker.grep_buffers({ hidden = true })
        end,
        desc = "Grep Open Buffers",
      },
      {
        "<leader>sg",
        function()
          Snacks.picker.grep({ hidden = true })
        end,
        desc = "Grep Project",
      },
      {
        "<leader>sG",
        function()
          Snacks.picker.grep({ hidden = true, ignored = true, exclude = { ".git", "build", "node_modules", "tmp" } })
        end,
        desc = "Grep All Files (including ignored)",
      },
      {
        "<leader>sw",
        function()
          Snacks.picker.grep_word({ hidden = true })
        end,
        desc = "Grep Selection or Word",
        mode = { "n", "x" },
      },
      -- terminal
      {
        "<leader>tt",
        function()
          Snacks.terminal.toggle()
        end,
        desc = "Toggle Terminal",
      },
      {
        "<leader>tl",
        function()
          Snacks.terminal.list()
        end,
        desc = "Terminal List",
      },
      -- other
      { "<leader>L", ":Lazy<CR>", desc = "Lazy" },
      {
        "<leader>C",
        function()
          Snacks.picker.files({ cwd = vim.fn.stdpath("config") })
        end,
        desc = "Edit Config",
      },
      {
        "<leader>e",
        function()
          Snacks.explorer()
        end,
        desc = "File Explorer",
      },
      {
        "<leader>z",
        function()
          Snacks.zen()
        end,
        desc = "Toggle Zen Mode",
      },
      {
        "<leader>Z",
        function()
          Snacks.zen.zoom()
        end,
        desc = "Toggle Zoom",
      },
      {
        "<leader>So",
        function()
          Snacks.scratch()
        end,
        desc = "Toggle Scratch Buffer",
      },
      {
        "<leader>Ss",
        function()
          Snacks.scratch.select()
        end,
        desc = "Select Scratch Buffer",
      },
      {
        "<leader>cR",
        function()
          Snacks.rename.rename_file()
        end,
        desc = "Rename File",
      },
      {
        "<leader>N",
        desc = "Neovim News",
        function()
          Snacks.win({
            file = vim.api.nvim_get_runtime_file("doc/news.txt", false)[1],
            width = 0.6,
            height = 0.6,
            wo = {
              spell = false,
              wrap = false,
              signcolumn = "yes",
              statuscolumn = " ",
              conceallevel = 3,
            },
          })
        end,
      },
    },
  },
}
