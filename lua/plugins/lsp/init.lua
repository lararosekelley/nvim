--- LSP configuration
---
--- Author: @lararosekelley
--- Last Modified: November 29th, 2026

local icons = require("config.icons").icons
local lsp_format = require("utils.lsp").lsp_format
local lsp_augroup = require("utils.lsp").lsp_augroup
local lsp_servers = require("utils.lsp").lsp_servers
local lspconfig_defaults = require("utils.lsp").lspconfig_defaults

return {
  -- lsp and diagnostics
  {
    "nvimtools/none-ls.nvim",
    event = "VeryLazy",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvimtools/none-ls-extras.nvim",
      "neovim/nvim-lspconfig",
      "RRethy/vim-illuminate", -- highlight other uses of word under cursor
    },
    config = function()
      local nls = require("null-ls")
      local handlers = require("plugins.lsp.handlers")
      local eslint_code_actions = require("none-ls.code_actions.eslint")
      local flake8_diagnostics = require("none-ls.diagnostics.flake8")
      local has_extra_vale, vale_diagnostics = pcall(require, "none-ls.diagnostics.vale")

      local formatting = nls.builtins.formatting
      local diagnostics = nls.builtins.diagnostics
      local vale = nil

      if has_extra_vale then
        vale = vale_diagnostics
      elseif diagnostics.vale then
        vale = diagnostics.vale
      end

      local sources = {
        -- code actions
        eslint_code_actions.with({
          prefer_local = "node_modules/.bin",
        }),
        -- diagnostics
        flake8_diagnostics.with({
          prefer_local = ".venv/bin",
        }),
        require("utils.kubernetes").kube_linter_source(),
        diagnostics.markdownlint_cli2.with({
          extra_filetypes = { "vimwiki" },
        }),
        diagnostics.sqlfluff.with({
          extra_args = { "--dialect", "postgres" }, -- prefer postgresql
        }),
        -- formatting
        -- the system clang-format, which matches what Fedora-based CI runs
        formatting.clang_format,
        formatting.black.with({
          extra_args = { "--fast" },
          prefer_local = ".venv/bin",
        }),
        formatting.google_java_format,
        formatting.prettierd.with({
          -- not toml: prettier has no TOML parser without a plugin; taplo checks it instead
          extra_filetypes = { "vimwiki" },
        }),
        -- Qt installs qmlformat outside PATH on Fedora
        formatting.qmlformat.with({
          command = vim.fn.exepath("qmlformat") ~= "" and "qmlformat" or "/usr/lib64/qt6/bin/qmlformat",
        }),
        formatting.stylua,
      }

      if vale then
        table.insert(
          sources,
          vale.with({
            filetypes = { "markdown", "text", "gitcommit", "rst", "asciidoc" },
            extra_args = function(params)
              local root = params.root or ((vim.uv or vim.loop).cwd()) or vim.fn.getcwd()
              local local_config = nil

              if vim.fn.filereadable(root .. "/.vale.ini") == 1 then
                local_config = root .. "/.vale.ini"
              elseif vim.fn.filereadable(root .. "/_vale.ini") == 1 then
                local_config = root .. "/_vale.ini"
              end

              return { "--config", local_config or (vim.fn.stdpath("config") .. "/.vale.ini") }
            end,
          })
        )
      end

      handlers.setup()

      nls.setup({
        -- flip to true to debug
        debug = false,
        sources = sources,
        on_attach = function(client, bufnr)
          -- https://github.com/nvimtools/none-ls.nvim/wiki/Avoiding-LSP-formatting-conflicts
          if client:supports_method("textDocument/formatting") then
            vim.api.nvim_clear_autocmds({ group = lsp_augroup, buffer = bufnr })
            vim.api.nvim_create_autocmd("BufWritePre", {
              group = lsp_augroup,
              buffer = bufnr,
              callback = lsp_format,
            })
          end
        end,
      })
    end,
  },
  -- non-LSP tool installer
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    event = "VeryLazy",
    dependencies = { "mason-org/mason.nvim" },
    opts = {
      ensure_installed = {
        "black",
        "flake8",
        "google-java-format",
        "kube-linter",
        "markdownlint-cli2",
        "vale",
        "prettierd",
        "rust-analyzer",
        "sqlfluff",
        "stylua",
      },
    },
    config = function(_, opts)
      local installer = require("mason-tool-installer")

      installer.setup(opts)
      -- the plugin starts installing on VimEnter, which has passed by VeryLazy
      installer.run_on_start()
    end,
  },
  -- language server installer
  {
    "mason-org/mason-lspconfig.nvim",
    event = "VeryLazy",
    dependencies = {
      "mason-org/mason.nvim",
      "neovim/nvim-lspconfig",
      "b0o/SchemaStore.nvim",
      "cenk1cenk2/schema-companion.nvim",
    },
    keys = {
      { "<leader>M", "<cmd>Mason<cr>", desc = "Mason" },
    },
    config = function()
      local mason = require("mason")
      local mason_lspconfig = require("mason-lspconfig")
      local handlers = require("plugins.lsp.handlers")

      mason.setup({
        ui = {
          check_outdated_packages_on_open = true,
          icons = icons.mason,
        },
      })

      -- configure servers before mason-lspconfig auto-enables them, or buffers already
      -- open at startup attach a client that only has nvim-lspconfig's defaults
      for _, server in pairs(lsp_servers) do
        -- servers register their own buffer commands from on_attach, so run theirs
        -- too rather than replacing it (ts_ls loses :LspTypescriptSourceAction and
        -- :LspTypescriptGoToSourceDefinition otherwise)
        local defaults = lspconfig_defaults(server)

        -- settings for all language servers
        local opts = {
          on_attach = function(client, bufnr)
            if defaults.on_attach then
              defaults.on_attach(client, bufnr)
            end

            handlers.on_attach(client, bufnr)
          end,
          capabilities = handlers.capabilities,
        }

        local server_exists, server_opts = pcall(require, "plugins.lsp.settings." .. server)
        if not server_exists then
          server_opts = {}
        end

        -- a settings module may be a function that wraps the finished config,
        -- for plugins that hook on_attach themselves
        if type(server_opts) == "function" then
          opts = server_opts(opts)
        else
          opts = vim.tbl_deep_extend("force", server_opts, opts)
        end

        vim.lsp.config(server, opts)
        vim.lsp.enable(server)
      end

      mason_lspconfig.setup({
        automatic_installation = true,
        ensure_installed = lsp_servers,
        -- rust-analyzer is managed by rustaceanvim; without this, mason-lspconfig
        -- auto-enables nvim-lspconfig's rust_analyzer too, spawning a second client
        -- and doubling every diagnostic. See lua/plugins/rust.lua.
        -- ltex is the unmaintained predecessor of ltex_plus and must not run beside it
        automatic_enable = {
          exclude = { "rust_analyzer", "ltex" },
        },
      })

      -- qmlls ships with Qt rather than mason; a project's build writes the
      -- .qmlls.ini it needs to find its QML modules
      if vim.fn.executable("qmlls") == 1 then
        vim.lsp.config("qmlls", {
          on_attach = handlers.on_attach,
          capabilities = handlers.capabilities,
        })
        vim.lsp.enable("qmlls")
      end

      require("utils.lsp").drop_unknown_filetypes(
        vim.list_extend(vim.list_extend({ "qmlls" }, lsp_servers), mason_lspconfig.get_installed_servers())
      )
    end,
  },
  -- SchemaStore catalog for jsonls and yamlls
  {
    "b0o/SchemaStore.nvim",
    lazy = true,
  },
  -- picks yaml schemas from file content, e.g. kubernetes kind/apiVersion and CRDs
  {
    "cenk1cenk2/schema-companion.nvim",
    lazy = true,
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {},
    keys = {
      {
        "<leader>lj",
        function()
          require("schema-companion").select_matching_schema()
        end,
        desc = "Select Matching Schema",
      },
      {
        "<leader>lJ",
        function()
          require("schema-companion").select_schema()
        end,
        desc = "Select Any Schema",
      },
    },
  },
  -- helm filetypes, template conceal and block highlighting for helm_ls
  {
    "qvalentin/helm-ls.nvim",
    ft = "helm",
    opts = {},
  },
  -- better lua lsp performance
  {
    "folke/lazydev.nvim",
    ft = "lua",
    opts = {
      library = {
        -- Load luvit types when the `vim.uv` word is found
        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
      },
    },
  },
}
