--- Keymaps that don't depend on plugins
---
--- Author: @lararosekelley
--- Last Modified: November 29th, 2026

local map = require("utils").map
local spelling = require("utils.spelling")

-- leader key
map("", ",", "<Nop>")
vim.g.mapleader = ","
vim.g.maplocalleader = "\\"

-- mode guide
--   insert = "i"
--   normal = "n"
--   visual = "v"
--   select = "s"
--   term = "t"
--   command = "c"
--   terminal = "t"
--   lang = "l"
--   operator pending = "o"
--   visual and select = "x"
------------------

-- normal mode
------------

-- show command line with space bar
map("n", "<Space>", function()
  vim.api.nvim_feedkeys(":", "n", false)
end, { nowait = true })

-- jump to next/prev diagnostic
map("n", "<C-d>", "<Cmd>lua vim.diagnostic.goto_next({ buffer = 0 })<CR>", { desc = "Go to next diagnostic" })
map("n", "<C-S-D>", "<Cmd>lua vim.diagnostic.goto_prev({ buffer = 0 })<CR>", { desc = "Go to prev diagnostic" })

-- re-orient splits
map("n", "<leader>Tk", "<C-w>t<C-w>K", { desc = "Make split horizontal" })
map("n", "<leader>Th", "<C-w>t<C-w>H", { desc = "Make split vertical" })

-- reload neovim config
map("n", "<leader>\\", ":so % | echo 'Reloaded Neovim configuration.'<CR>", { desc = "Reload config" })

-- use arrow keys to navigate jump list
map("n", "<Left>", "<C-o>") -- go back
map("n", "<Right>", "<C-i>") -- go forward

-- resizing with arrows
map("n", "<C-Up>", ":resize -2<CR>")
map("n", "<C-Down>", ":resize +2<CR>")
map("n", "<C-Left>", ":vertical resize -2<CR>")
map("n", "<C-Right>", ":vertical resize +2<CR>")

-- splits
map("n", "<leader>v", ":vnew<CR>", { desc = "New vertical split" })
map("n", "<leader>h", "<C-w>n", { desc = "New horizontal split" })

-- tab navigation
map("n", "<S-u>", "gT")
map("n", "<S-i>", "gt")

-- clear search highlighting with escape, leaving enter to its default and to jot.nvim's notes
map("n", "<Esc>", "<Cmd>nohlsearch<CR><Esc>", { desc = "Clear search highlighting" })

-- close tabs to the right
map("n", "<leader>X", ":.+1,$tabdo :q<CR>", { desc = "Close all tabs to the right" })

-- copy and paste
map("n", "<leader>A", "ggVG", { desc = "Select all" })
map("n", "<leader>y", 'gg"*yG``', { desc = "Copy all contents to clipboard" })

-- toggle fold
map("n", "<leader>,", "za", { desc = "Toggle fold" })

-- toggle spellcheck in current buffer
map("n", "<leader>us", function()
  vim.opt_local.spell = not vim.opt_local.spell:get()
end, { desc = "Toggle spellcheck" })

-- regenerate en.utf-8.add.spl from en.utf-8.add
map("n", "<leader>ug", spelling.regenerate_custom_spellfile, { desc = "Regenerate custom spellfile" })

-- add word under cursor to LTEX dictionary
map("n", "<leader>ua", spelling.add_word_to_ltex_dictionary, { desc = "Add word to LTEX dictionary" })

-- remove word under cursor from LTEX dictionary
map("n", "<leader>ur", spelling.remove_word_from_ltex_dictionary, { desc = "Remove word from LTEX dictionary" })

-- kubernetes
map("n", "<leader>kd", "<cmd>KubeDryRun<cr>", { desc = "Server-side dry run" })
map("n", "<leader>kc", "<cmd>KubeContext<cr>", { desc = "Pick context" })
map("n", "<leader>ks", "<cmd>KubeSyncSchemas<cr>", { desc = "Sync schemas from cluster" })
map("n", "<leader>kv", "<cmd>KubeSchemaVersion<cr>", { desc = "Pick schema version" })

-- find and replace under cursor
map("n", "<leader>S", ":%s/\\<<C-r><C-w>\\>/", { desc = "Find and replace under cursor" })

-- term mode
------------

-- tmux support
map("t", "<Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

-- visual mode
--------------

-- paste without yanking deleted text
map("v", "p", '"_dP', { desc = "Paste without yanking" })

-- indentation
map("v", "<Tab>", ">gv", { desc = "Indent right" })
map("v", "<S-Tab>", "<gv", { desc = "Indent left" })
