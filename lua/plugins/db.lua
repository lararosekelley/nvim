--- Database browsing and editing
---
--- Author: @lararosekelley
--- Last Modified: November 29th, 2026

--- Connections from $VIM_DB_CONNECTIONS, a JSON list of `{ name, url }` objects,
--- in the vim-dadbod-ui `g:dbs` format that dadbod-grip reads
---
--- @return table[]|nil
local function env_connections()
  local json = os.getenv("VIM_DB_CONNECTIONS")

  if not json or json == "" then
    return nil
  end

  local ok, connections = pcall(vim.json.decode, json)

  if not ok or type(connections) ~= "table" then
    vim.notify("VIM_DB_CONNECTIONS is not a JSON list of connections", vim.log.levels.WARN)
    return nil
  end

  return vim.tbl_map(function(c)
    return { name = c.name, url = c.url }
  end, connections)
end

return {
  {
    "joryeugene/dadbod-grip.nvim",
    init = function()
      -- grip copies g:dbs, passwords included, into ~/.grip/connections.json
      local grip_dir = vim.fn.expand("~/.grip")

      if vim.fn.isdirectory(grip_dir) == 0 then
        vim.fn.mkdir(grip_dir, "p", tonumber("700", 8))
      end

      vim.g.dbs = env_connections()
    end,
    opts = {},
    keys = {
      { "<leader>D", "<cmd>GripConnect<cr>", desc = "Connect to Database" },
    },
  },
}
