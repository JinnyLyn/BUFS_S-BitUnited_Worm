-- Read the docs: https://www.lunarvim.org/docs/cnfiguration
-- example configs: https://github.com/lunarvim/starter.lvim

vim.g.copilot_no_tab_map = true
vim.g.copilot_assume_mapped = true


-- =============================================================================
-- 1. GLOBAL EDITOR SETTINGS
-- =============================================================================
vim.o.mouse = "a"
vim.o.relativenumber = true
vim.opt.shiftwidth = 2
vim.opt.softtabstop = 2
vim.opt.tabstop = 8
vim.opt.expandtab = true

-- DO NOT set smartindent or autoindent.
-- They are obsolete and conflict with LunarVim's LSP/Treesitter indentation.

-- =============================================================================
-- 2. LANGUAGE-SPECIFIC INDENTATION OVERRIDES
-- =============================================================================

-- We create a group to hold all our indentation rules.
local indent_group = vim.api.nvim_create_augroup("LanguageSpecificIndents", { clear = true })

-- Python, Rust, Java (require 4 spaces)
vim.api.nvim_create_autocmd("FileType", {
  group = indent_group,
  pattern = "python,rust,java",
  callback = function()
    vim.bo.shiftwidth = 4
    vim.bo.softtabstop = 4
    vim.bo.tabstop = 4
    vim.bo.expandtab = true
  end,
})

-- Assembly (often uses literal 8-space tabs)
vim.api.nvim_create_autocmd("FileType", {
  group = indent_group,
  pattern = "asm",
  callback = function()
    vim.bo.shiftwidth = 8
    vim.bo.softtabstop = 8
    vim.bo.tabstop = 8
    vim.bo.expandtab = false
  end,
})




-- =============================================================================
-- (Your existing config continues below)
-- =============================================================================

-- disable cmp tab / s-tab so tabout.nvim can take them
pcall(function()
  if lvim and lvim.builtin and lvim.builtin.cmp and lvim.builtin.cmp.mapping then
    lvim.builtin.cmp.mapping["<tab>"] = nil
    lvim.builtin.cmp.mapping["<s-tab>"] = nil
  end
end)


lvim.keys.normal_mode["H"] = ":BufferLineCyclePrev<CR>"
lvim.keys.normal_mode["L"] = ":BufferLineCycleNext<CR>"
lvim.keys.normal_mode["W"] = ":BufferKill<CR>"

-- For opening explorer (nvim-tree) on startup
-- local function open_nvim_tree()
--   require("nvim-tree.api").tree.open()
-- end
-- vim.api.nvim_create_autocmd({ "VimEnter" }, { callback = open_nvim_tree })

-- Ctrl u, Ctrl o to move end or home
vim.keymap.set("i", "<C-u>", "<Esc>I", { noremap = true, silent = true })
vim.keymap.set("i", "<C-o>", "<Esc>A", { noremap = true, silent = true })

local function tab_win_closed(winnr)
  local api = require "nvim-tree.api"
  local tabnr = vim.api.nvim_win_get_tabpage(winnr)
  local bufnr = vim.api.nvim_win_get_buf(winnr)
  local buf_info = vim.fn.getbufinfo(bufnr)[1]
  local tab_wins = vim.tbl_filter(function(w) return w ~= winnr end, vim.api.nvim_tabpage_list_wins(tabnr))
  local tab_bufs = vim.tbl_map(vim.api.nvim_win_get_buf, tab_wins)
  if buf_info.name:match(".*NvimTree_%d*$") then -- close buffer was nvim tree
    -- Close all nvim tree on :q
    if not vim.tbl_isempty(tab_bufs) then        -- and was not the last window (not closed automatically by code below)
      api.tree.close()
    end
  else                                                    -- else closed buffer was normal buffer
    if #tab_bufs == 1 then                                -- if there is only 1 buffer left in the tab
      local last_buf_info = vim.fn.getbufinfo(tab_bufs[1])[1]
      if last_buf_info.name:match(".*NvimTree_%d*$") then -- and that buffer is nvim tree
        vim.schedule(function()
          if #vim.api.nvim_list_wins() == 1 then          -- if its the last buffer in vim
            vim.cmd "quit"                                -- then close all of vim
          else                                            -- else there are more tabs open
            vim.api.nvim_win_close(tab_wins[1], true)     -- then close only the tab
          end
        end)
      end
    end
  end
end


-- Storage for { buffer_number = pane_id }
local runner_panes = {}

-- Helper function to check if a tmux pane ID is still valid
local function is_pane_valid(pane_id)
  if not pane_id then return false end
  -- List all pane IDs and check if ours is present
  local check_cmd = "tmux list-panes -F '#{pane_id}'"
  local existing_panes = vim.fn.system(check_cmd)
  -- Use string.find with explicit boundaries to avoid partial matches
  return existing_panes:find(pane_id .. "\n", 1, true) ~= nil
end

-- Helper function to send command to a specific pane
local function send_cmd_to_pane(pane_id, cmd)
  -- Clear the pane first, then send the actual command + Enter
  local clear_cmd = vim.fn.shellescape("clear")
  local escaped_cmd = vim.fn.shellescape(cmd) -- cmd includes '; zsh'
  local send_keys_clear = string.format("tmux send-keys -t %s %s Enter", pane_id, clear_cmd)
  local send_keys_actual = string.format("tmux send-keys -t %s %s Enter", pane_id, escaped_cmd)

  vim.fn.system(send_keys_clear) -- Send clear
  if vim.v.shell_error ~= 0 then
    vim.notify("Failed to send clear command to tmux pane " .. pane_id, vim.log.levels.WARN)
    -- Don't return, try sending the actual command anyway
  end
  vim.fn.system(send_keys_actual) -- Send actual command
  if vim.v.shell_error ~= 0 then
    vim.notify("Failed to send command to tmux pane " .. pane_id, vim.log.levels.ERROR)
    return false -- Indicate failure
  end
  return true    -- Indicate success
end


-- function to compile and run code in a tmux pane
local function compile_and_run()
  -- Save the current file before running
  vim.cmd('write')
  -- Get buffer info BEFORE prompting for args
  local bufnr = vim.api.nvim_get_current_buf()
  local fullpath = vim.api.nvim_buf_get_name(bufnr)
  local dir = vim.fn.fnamemodify(fullpath, ':h')
  local exe = vim.fn.fnamemodify(fullpath, ':r') -- Full path without extension
  local filetype = vim.bo.filetype
  -- Prompt for arguments
  local args = vim.fn.input("Enter arguments (optional): ")
  -- Build the command string (without 'clear &&' now)
  local cmd_core -- Renamed from 'cmd' to avoid confusion later
  if filetype == 'c' then
    cmd_core = "gcc " .. fullpath .. " -o " .. exe .. " && " .. exe .. " " .. args
  elseif filetype == 'cpp' then
    cmd_core = "g++ " .. fullpath .. " -o " .. exe .. " && " .. exe .. " " .. args
  elseif filetype == 'rust' then
    local cargo_args = ""
    if args ~= "" then cargo_args = " -- " .. args end
    cmd_core = "cargo run" .. cargo_args
  elseif filetype == 'go' then
    cmd_core = "go run " .. fullpath .. " " .. args
  elseif filetype == 'sh' then
    cmd_core = "sh " .. fullpath .. " " .. args
  elseif filetype == 'python' then
    cmd_core = "python " .. fullpath .. " " .. args
  else
    vim.notify("No compile/run command for filetype: " .. filetype, vim.log.levels.WARN)
    return
  end
  -- Final command includes '; zsh' to keep pane open
  local cmd_final = cmd_core
  -- Check if a valid pane already exists for this buffer
  local target_pane_id = runner_panes[bufnr]
  if is_pane_valid(target_pane_id) then
    -- Reuse existing pane
    if not send_cmd_to_pane(target_pane_id, cmd_final) then
      -- If sending failed, clear the stored ID so we create a new pane next time
      runner_panes[bufnr] = nil
    end
  else
    -- Create a new pane
    local current_pane = os.getenv('TMUX_PANE')
    if not current_pane then
      vim.notify("Not running inside tmux?", vim.log.levels.WARN)
      -- Fallback to basic vimux if not in tmux
      vim.fn.VimuxRunCommand(vim.fn.shellescape(cmd_final))
      return
    end
    local escaped_dir = vim.fn.shellescape(dir)
    -- Command to create pane in dir, targeting current pane, returning new ID
    -- Choose vertical (-v) or horizontal (-h)
    local create_cmd = string.format('tmux split-window -P -F "#{pane_id}" -v -p 20 -t %s -c %s', current_pane,
      escaped_dir)
    -- local create_cmd = string.format('tmux split-window -P -F "#{pane_id}" -h -p 20 -t %s -c %s', current_pane, escaped_dir)
    local new_pane_id = vim.fn.trim(vim.fn.system(create_cmd))
    if vim.v.shell_error ~= 0 or new_pane_id == "" then
      vim.notify("Failed to create tmux pane. Output: " .. new_pane_id, vim.log.levels.ERROR)
      runner_panes[bufnr] = nil -- Ensure we don't store a bad ID
      return
    end
    -- Store the new ID and send the command
    runner_panes[bufnr] = new_pane_id
    if not send_cmd_to_pane(new_pane_id, cmd_final) then
      runner_panes[bufnr] = nil -- Clear if sending failed
    end
  end
end


-- Add autocommand to clean up panes when Neovim exits
vim.api.nvim_create_autocmd("VimLeavePre", {
  pattern = "*",
  callback = function()
    -- Check if we are inside tmux first
    if os.getenv('TMUX_PANE') then
      print("Cleaning up runner panes...")
      for bufnr, pane_id in pairs(runner_panes) do
        if is_pane_valid(pane_id) then
          print("Killing pane: " .. pane_id)
          local kill_cmd = string.format("tmux kill-pane -t %s", pane_id)
          vim.fn.system(kill_cmd)
        end
      end
      -- Clear the table for the next session
      runner_panes = {}
    end
  end,
})


vim.api.nvim_create_autocmd("WinClosed", {
  callback = function()
    local winnr = tonumber(vim.fn.expand("<amatch>"))
    if winnr and vim.api.nvim_win_is_valid(winnr) then
      tab_win_closed(winnr)
    end
  end,
  nested = true,
})

-- disable cmp Tab / S-Tab so tabout.nvim can take them
pcall(function()
  if lvim and lvim.builtin and lvim.builtin.cmp and lvim.builtin.cmp.mapping then
    local cmp = require("cmp")
    local luasnip = require("luasnip")

    lvim.builtin.cmp.mapping["<Tab>"] = nil
    lvim.builtin.cmp.mapping["<S-Tab>"] = nil
  end
end)


lvim.plugins = {
  { "preservim/vimux" },
  { "lambdalisue/suda.vim" },
  { "rktjmp/lush.nvim" },
  { "christoomey/vim-tmux-navigator" },
  { "rafamadriz/friendly-snippets" },
  { "saadparwaiz1/cmp_luasnip" },
  { "L3MON4D3/LuaSnip" },
  { "tpope/vim-surround" },
  { "tpope/vim-repeat" },
  { "tpope/vim-commentary" },

  {
    "lewis6991/gitsigns.nvim",
    config = function()
      require("gitsigns").setup()
    end
  },

  {
    "folke/lsp-colors.nvim",
    event = "BufRead",
  },

  {
    "vim-test/vim-test",
    dependencies = { "preservim/vimux" },
    config = function()
      vim.keymap.set('n', '<leader>t', ':TestNearest<CR>')
      vim.keymap.set('n', '<leader>T', ':TestFile<CR>')
      vim.keymap.set('n', '<leader>a', ':TestSuite<CR>')
      vim.keymap.set('n', '<leader>l', ':TestLast<CR>')
      vim.keymap.set('n', '<leader>g', ':TestVisit<CR>')
      vim.cmd("let test#strategy = 'vimux'")
    end
  },
  {
    "abecodes/tabout.nvim",
    config = function()
      require("tabout").setup({
        tabkey = "<Tab>",
        backwards_tabkey = "<S-Tab>",
        act_as_tab = true,
        act_as_shift_tab = false,
        enable_backwards = true,
        completion = true,
        ignore_beginning = true,
        -- REMOVED "tabouts = {...}" 
        -- By removing it, we use the defaults which include [] and work correctly.
        exclude = {},
      })
    end,
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "hrsh7th/nvim-cmp",
    },
  },
  {
    "github/copilot.vim",
    config = function()
      -- 1. Accept Word: Alt + l
      vim.keymap.set('i', '<M-l>', 'copilot#AcceptWord()', { expr = true, replace_keycodes = false })

      -- 2. Accept Line: Alt + ;
      vim.keymap.set('i', '<M-;>', 'copilot#AcceptLine()', { expr = true, replace_keycodes = false })

      -- 3. Accept All: Alt + ' (Single Quote)
      vim.keymap.set('i', '<M-\'>', 'copilot#Accept("<CR>")', { expr = true, replace_keycodes = false })

      vim.g.copilot_enabled = 1
      vim.cmd('autocmd InsertLeave * :call copilot#Clear()')
    end
  },
}

lvim.keys.normal_mode["<leader>r"] = compile_and_run
