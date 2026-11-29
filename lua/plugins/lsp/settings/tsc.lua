--- TypeScript 7's native language server
---
--- Takes over from ts_ls wherever the project's typescript has no `lib/tsserver.js`
--- for ts_ls to spawn: TypeScript 7 installs, the `@typescript/typescript6` alias,
--- and projects with no local typescript at all.

local lsp = require("utils.lsp")

-- nvim-lspconfig's markers: any lock file, else .git
local root_markers = { { "package-lock.json", "yarn.lock", "pnpm-lock.yaml", "bun.lockb", "bun.lock" }, { ".git" } }

return {
  cmd = function(dispatchers, config)
    local bin = lsp.ts_native_bin((config or {}).root_dir) or "tsc"

    return vim.lsp.rpc.start({ bin, "--lsp", "--stdio" }, dispatchers)
  end,
  -- nvim-lspconfig's root_dir runs each candidate's `--version` and waits on it;
  -- ts_native_bin reads the version from package.json instead
  root_dir = function(bufnr, on_dir)
    local project = vim.fs.root(bufnr, root_markers)
    local deno = vim.fs.root(bufnr, { "deno.json", "deno.jsonc" })
    local deno_lock = vim.fs.root(bufnr, { "deno.lock" })

    -- a Deno project closer than the package manager's belongs to denols
    if (deno_lock and (not project or #deno_lock > #project)) or (deno and (not project or #deno >= #project)) then
      return
    end

    local root = project or vim.fn.getcwd()

    if not lsp.has_legacy_tsserver(root) and lsp.ts_native_bin(root) then
      on_dir(root)
    end
  end,
}
