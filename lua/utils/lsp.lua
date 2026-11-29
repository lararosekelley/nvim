--- LSP-specific utility functions for Neovim configuration
---
--- Author: @lararosekelley
--- Last Modified: November 29th, 2026

local M = {}

---@type table<string>
M.lsp_servers = {
  "bashls",
  "clangd",
  "cssmodules_ls",
  "dockerls",
  "eslint",
  "gopls",
  "graphql",
  "helm_ls",
  "html",
  "jdtls",
  "jsonls",
  "ltex_plus",
  "perlnavigator",
  "prismals",
  "pyright",
  "solargraph",
  "sqlls",
  "lua_ls",
  "neocmake",
  "oxlint",
  "stylelint_lsp",
  "svelte",
  "taplo",
  "tailwindcss",
  "terraformls",
  "ts_ls",
  "tsc",
  "vimls",
  "yamlls",
}

---@type integer
M.lsp_augroup = vim.api.nvim_create_augroup("LspFormatOnSave", {})

--- Read a server's config as nvim-lspconfig ships it, before any of ours is merged in
---
--- `vim.lsp.config[name]` returns the merged config, so reading it to wrap an
--- upstream default would wrap our own wrapper the second time the plugin's
--- config function runs. Reading the file keeps that idempotent.
---
--- @param server string
--- @return table
M.lspconfig_defaults = function(server)
  local file = vim.api.nvim_get_runtime_file("lsp/" .. server .. ".lua", false)[1]

  if not file then
    return {}
  end

  local ok, config = pcall(dofile, file)

  return (ok and type(config) == "table") and config or {}
end

--- Major version of the typescript package a `node_modules/.bin` entry resolves to
---
--- @param bin string
--- @return integer
local function ts_bin_major(bin)
  local real = vim.uv.fs_realpath(bin)

  if not real then
    return 0
  end

  -- <pkg>/bin/<name> -> <pkg>/package.json
  local manifest = vim.fs.joinpath(vim.fs.dirname(vim.fs.dirname(real)), "package.json")
  local ok, lines = pcall(vim.fn.readfile, manifest)

  if not ok then
    return 0
  end

  local decoded, json = pcall(vim.json.decode, table.concat(lines, "\n"))

  return (decoded and tonumber(tostring(json.version):match("^(%d+)"))) or 0
end

--- Does a project's typescript still ship the `lib/tsserver.js` that ts_ls spawns?
---
--- TypeScript 7 is a native binary and ships no JS libs at all, and the
--- `@typescript/typescript6` alias package drops tsserver.js too. ts_ls exits with
--- "Could not find a valid TypeScript installation" against either, so it is only
--- worth starting where the legacy entrypoint exists.
---
--- @param root string|nil
--- @return boolean
M.has_legacy_tsserver = function(root)
  if not root then
    return false
  end

  local tsserver = vim.fs.joinpath(root, "node_modules", "typescript", "lib", "tsserver.js")

  return vim.uv.fs_stat(tsserver) ~= nil
end

--- Path to a binary that can serve TypeScript 7's native LSP over `--lsp --stdio`
---
--- Prefers the project's own copy, since a repo pins its compiler: the released
--- `typescript` package publishes it as `tsc`, `@typescript/native-preview` as
--- `tsgo`. Falls back to the first TypeScript 7 `tsc` or `tsgo` on the PATH, such as
--- the ones mason installs.
---
--- @param root string|nil
--- @return string|nil
M.ts_native_bin = function(root)
  if root then
    for _, name in ipairs({ "tsgo", "tsc" }) do
      local bin = vim.fs.joinpath(root, "node_modules", ".bin", name)

      if vim.fn.executable(bin) == 1 and ts_bin_major(bin) >= 7 then
        return bin
      end
    end
  end

  for _, name in ipairs({ "tsc", "tsgo" }) do
    local bin = vim.fn.exepath(name)

    if bin ~= "" and ts_bin_major(bin) >= 7 then
      return bin
    end
  end

  return nil
end

--- Filetypes Neovim can assign, the same set `:checkhealth vim.lsp` checks against
---
--- @return table<string, true>
local function known_filetypes()
  local known = {}

  local function add(value)
    local ft = type(value) == "table" and value[1] or value

    if type(ft) == "string" then
      known[ft] = true
    end
  end

  for _, ft in ipairs(vim.fn.getcompletion("", "filetype")) do
    known[ft] = true
  end

  local registry = vim.filetype.inspect()

  for _, value in pairs(registry.extension) do
    add(value)
  end

  for _, value in pairs(registry.filename) do
    add(value)
  end

  for _, mappings in pairs(registry.pattern) do
    for _, value in pairs(mappings) do
      add(value)
    end
  end

  return known
end

--- Remove filetypes Neovim never assigns from the given servers' configs
---
--- nvim-lspconfig's defaults list filetypes from other editors, such as `erb` or
--- `yaml.gitlab`, which can never match a buffer.
---
--- @param servers string[]
--- @return nil
M.drop_unknown_filetypes = function(servers)
  local known = known_filetypes()

  for _, server in ipairs(servers) do
    local config = vim.lsp.config[server]

    if config and config.filetypes then
      local filetypes = vim.tbl_filter(function(ft)
        return known[ft]
      end, config.filetypes)

      if #filetypes < #config.filetypes then
        vim.lsp.config(server, { filetypes = filetypes })
      end
    end
  end
end

--- Only format with none-ls
---
--- @return nil
M.lsp_format = function()
  vim.lsp.buf.format({
    filter = function(client)
      return client.name == "null-ls"
    end,
    async = false,
  })
end

return M
