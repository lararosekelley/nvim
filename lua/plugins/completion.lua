--- Autocompletion configuration for Neovim using nvim-cmp and various sources
---
--- Author: @lararosekelley
--- Last Modified: November 29th, 2026
---
--- Bugs: https://github.com/folke/noice.nvim/issues/1142

return {
  {
    "hrsh7th/nvim-cmp",
    event = { "InsertEnter", "CmdlineEnter" },
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-nvim-lua",
      "hrsh7th/cmp-path",
      "hrsh7th/cmp-emoji",
      "garyhurtz/cmp_kitty",
      "hrsh7th/cmp-cmdline",
      {
        "garymjr/nvim-snippets",
        opts = {
          friendly_snippets = true,
        },
        dependencies = { "rafamadriz/friendly-snippets" },
      },
    },
    opts = function()
      vim.api.nvim_set_hl(0, "CmpGhostText", { link = "Comment", default = true })

      local cmp = require("cmp")
      local defaults = require("cmp.config.default")()

      -- On the command line, the first Tab opens the menu and inserts the first
      -- match, like the native wildmenu; preselecting would only highlight it.
      local function cmdline_cycle(move)
        return function()
          if cmp.visible() then
            move()
          else
            cmp.complete()
            vim.schedule(function()
              if cmp.visible() then
                move()
              end
            end)
          end
        end
      end
      local cmdline = {
        preselect = cmp.PreselectMode.None,
        completion = { completeopt = "menu,menuone,noselect" },
        mapping = cmp.mapping.preset.cmdline({
          ["<Tab>"] = { c = cmdline_cycle(cmp.select_next_item) },
          ["<S-Tab>"] = { c = cmdline_cycle(cmp.select_prev_item) },
        }),
      }

      -- search and help
      cmp.setup.cmdline(
        { "/", "?" },
        vim.tbl_extend("force", cmdline, {
          sources = {
            { name = "buffer" },
          },
        })
      )

      -- vim command line
      cmp.setup.cmdline(
        ":",
        vim.tbl_extend("force", cmdline, {
          sources = cmp.config.sources({
            { name = "path" },
          }, {
            { name = "cmdline" },
          }),
        })
      )

      -- main setup
      return {
        -- https://github.com/hrsh7th/nvim-cmp/wiki/List-of-sources
        sources = {
          { name = "nvim_lsp" },
          { name = "nvim_lua" },
          { name = "snippets" },
          { name = "path" },
          { name = "emoji" },
          { name = "kitty" },
          { name = "buffer" },
          { name = "lazydev", group_index = 0 }, -- skip loading LuaLS completions
        },
        completion = {
          auto_brackets = true,
          completeopt = "menu,menuone,noinsert",
        },
        window = {
          documentation = cmp.config.window.bordered(),
          completion = cmp.config.window.bordered(),
        },
        snippet = {
          expand = function(item)
            vim.snippet.expand(item.body)
          end,
        },
        preselect = cmp.PreselectMode.Item or cmp.PreselectMode.None,
        mapping = cmp.mapping.preset.insert({
          ["<C-b>"] = cmp.mapping.scroll_docs(-4),
          ["<C-f>"] = cmp.mapping.scroll_docs(4),
          -- C-n both opens the menu and walks it: it used to only walk, with
          -- C-Space as the manual trigger, but herdr now takes ctrl+space
          -- (no prefix) for its session navigator and grabs it before the pane.
          ["<C-n>"] = cmp.mapping(function()
            if cmp.visible() then
              cmp.select_next_item({ behavior = cmp.SelectBehavior.Insert })
            else
              cmp.complete()
            end
          end, { "i", "s" }),
          ["<C-p>"] = cmp.mapping.select_prev_item({ behavior = cmp.SelectBehavior.Insert }),
          ["<S-CR>"] = cmp.mapping.confirm({ select = true }),
          ["<C-y>"] = cmp.mapping.confirm({ select = true }),
          ["<C-e>"] = cmp.mapping.abort(),
        }),
        experimental = {
          ghost_text = {
            hl_group = "CmpGhostText",
          },
        },
        sorting = defaults.sorting,
      }
    end,
  },
  {
    "garyhurtz/cmp_kitty",
    cond = function()
      return require("utils.kitty_completion").enabled()
    end,
    event = { "InsertEnter", "LspAttach" },
    config = function()
      require("utils.kitty_completion").setup()
    end,
  },
}
