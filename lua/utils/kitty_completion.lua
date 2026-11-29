local M = {}

function M.enabled()
  return not vim.env.TMUX
    and vim.env.KITTY_WINDOW_ID ~= nil
    and vim.env.KITTY_WINDOW_ID ~= ""
    and vim.env.KITTY_LISTEN_ON ~= nil
    and vim.env.KITTY_LISTEN_ON ~= ""
    and vim.fn.executable("kitty") == 1
end

-- Keep the workaround in our config: lazy.nvim replaces the plugin checkout on updates.
function M.attach(kitty)
  local socket, failures, retry_at, warned = nil, 0, 0, false

  local function reset()
    socket, failures, retry_at = vim.env.KITTY_LISTEN_ON, 0, 0
  end

  local function available()
    if socket ~= vim.env.KITTY_LISTEN_ON then
      reset()
    end
    return kitty.config.enabled ~= false and M.enabled() and vim.uv.hrtime() / 1e6 >= retry_at
  end

  kitty.is_available = available
  kitty.build_kitty_command = function(_, command, args)
    local argv = { "kitty", "@", "--to", vim.env.KITTY_LISTEN_ON or "", command }
    vim.list_extend(argv, args or {})
    return argv
  end

  -- Validate a finished request, updating the backoff and warning once. `ok` is
  -- false when vim.system could not spawn, with the error in `result`.
  local function finish(argv, ok, result)
    -- Upstream's interactive commands assume strings, and update() JSON-decodes ls even on failure.
    local empty = argv[5] == "ls" and "[]" or ""
    local valid = ok and result.code == 0
    if valid and argv[5] == "ls" then
      local decoded, data = pcall(vim.json.decode, result.stdout or "")
      valid = decoded and type(data) == "table" and vim.islist(data)
    end

    if not valid then
      failures = math.min(failures + 1, 5)
      retry_at = vim.uv.hrtime() / 1e6 + math.min(5000 * 2 ^ (failures - 1), 60000)
      if not warned then
        warned = true
        local failed_socket = socket
        local reason = ok and (result.stderr or "") or tostring(result)
        reason = vim.trim(reason):sub(1, 200)
        if reason == "" then
          reason = "no valid response"
        end
        vim.schedule(function()
          vim.notify(
            "Kitty completion unavailable at "
              .. tostring(failed_socket)
              .. ": "
              .. reason
              .. "\nRetrying quietly; other completion sources still work."
              .. "\nAfter updating $KITTY_LISTEN_ON, use :CmpKittyReconnect to retry now.",
            vim.log.levels.WARN,
            { title = "cmp_kitty" }
          )
        end)
      end
      return empty
    end

    failures, retry_at = 0, 0
    return result.stdout or ""
  end

  local system_opts = { text = true, timeout = 250 }

  -- Upstream's user commands, such as select-window, need the answer inline.
  kitty.execute_kitty_command = function(_, argv)
    if not available() then
      return argv[5] == "ls" and "[]" or ""
    end

    local ok, result = pcall(function()
      return vim.system(argv, system_opts):wait()
    end)
    return finish(argv, ok, result)
  end

  -- The same request without blocking: `callback` gets the output on the main loop.
  local function execute_async(argv, callback)
    if not available() then
      callback(argv[5] == "ls" and "[]" or "")
      return
    end

    local ok, err = pcall(vim.system, argv, system_opts, function(result)
      vim.schedule(function()
        callback(finish(argv, true, result))
      end)
    end)
    if not ok then
      callback(finish(argv, false, err))
    end
  end

  -- Upstream's update() and get_text(), which run on every BufEnter and completion
  -- request, with their kitty calls made asynchronous.
  kitty.update = function(self)
    if not self:is_available() then
      return
    end
    self.update_hold = true

    execute_async(self:build_kitty_command("ls"), function(resp)
      local OSWindow = require("cmp_kitty.os_window")
      local ok, ls_data = pcall(vim.json.decode, resp)
      local counter = 0

      -- read one matching window per polling period
      for _, os_win_data in ipairs(ok and ls_data or {}) do
        local os_win = OSWindow.new(self.config, os_win_data)
        if os_win:match() then
          for tab in pairs(os_win.tabs.items) do
            if tab:match() then
              for window in pairs(tab.windows.items) do
                if window:match() then
                  counter = counter + 1
                  vim.defer_fn(function()
                    self:get_text(window.id)
                  end, self.config.window_polling_period * counter)
                end
              end
            end
          end
        end
      end

      self.items:check()
    end)

    vim.defer_fn(function()
      self.update_hold = false
    end, 1000 * self.config.min_update_restart_period)
  end

  kitty.get_text = function(self, wid)
    local argv = self:build_kitty_command("get-text", { "--match", "id:" .. wid, "--extent", self.config.extent })

    execute_async(argv, function(resp)
      local Completions = require("cmp_kitty.completions")
      local words = Completions.new()
      words:set_item_lifetime(self.config.completion_item_lifetime)

      for word in resp:gmatch("%S+") do
        words:add({ label = word })
      end

      for _, item in pairs(words.items) do
        local match = self.matcher:match(item.obj)
        if match ~= nil then
          self.items:add(match)
        end
      end
    end)
  end

  return reset
end

function M.setup()
  local source = require("cmp_kitty")
  local reset = M.attach(source.kitty)
  source:setup()
  vim.api.nvim_create_user_command("CmpKittyReconnect", function()
    reset()
    source.kitty.update_hold = false
    source.kitty:update()
  end, { desc = "Retry Kitty completion using the current KITTY_LISTEN_ON" })
end

return M
