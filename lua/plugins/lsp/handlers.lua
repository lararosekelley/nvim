--- Utility functions and handlers for LSP servers
---
--- Author: @lararosekelley
--- Last Modified: November 29th, 2026

local icons = require("config.icons").icons

local M = {}

local status_cmp_ok, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
if not status_cmp_ok then
  return
end

M.capabilities = vim.lsp.protocol.make_client_capabilities()
M.capabilities.textDocument.completion.completionItem.snippetSupport = true
M.capabilities = cmp_nvim_lsp.default_capabilities(M.capabilities)

-- the unwrapped vim.lsp.buf functions, so rerunning setup does not wrap twice
local lsp_floats = {}

M.setup = function()
  vim.diagnostic.config({
    virtual_text = false, -- show in-line diagnostics
    signs = {
      -- per-severity icons in the sign column
      text = {
        [vim.diagnostic.severity.ERROR] = icons.diagnostics.Error,
        [vim.diagnostic.severity.WARN] = icons.diagnostics.Warn,
        [vim.diagnostic.severity.HINT] = icons.diagnostics.Hint,
        [vim.diagnostic.severity.INFO] = icons.diagnostics.Info,
      },
      -- OPTIONAL: keep number-column highlights similar to old texthl groups
      numhl = {
        [vim.diagnostic.severity.ERROR] = "DiagnosticSignError",
        [vim.diagnostic.severity.WARN] = "DiagnosticSignWarn",
        [vim.diagnostic.severity.HINT] = "DiagnosticSignHint",
        [vim.diagnostic.severity.INFO] = "DiagnosticSignInfo",
      },
      -- You can also add linehl = { [sev] = "YourLineHLGroup", ... } if you want.
    },
    update_in_insert = true,
    underline = true,
    severity_sort = true,
    float = {
      focusable = false, -- set true to disable auto-close
      style = "minimal",
      border = "rounded",
      source = "always",
      header = "",
      prefix = "",
    },
  })

  -- rounded borders on the hover and signature help floats only
  for _, name in ipairs({ "hover", "signature_help" }) do
    lsp_floats[name] = lsp_floats[name] or vim.lsp.buf[name]

    vim.lsp.buf[name] = function(config)
      return lsp_floats[name](vim.tbl_extend("keep", config or {}, { border = "rounded" }))
    end
  end
end

M.on_attach = function(client, _)
  local disable_formatting_clients = { ts_ls = true, lua_ls = true }

  if disable_formatting_clients[client.name] then
    client.server_capabilities.document_formatting = false
  end

  local status_ok, illuminate = pcall(require, "illuminate")
  if not status_ok then
    return
  end

  illuminate.on_attach(client)
end

return M
