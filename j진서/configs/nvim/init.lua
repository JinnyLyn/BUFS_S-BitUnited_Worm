-- =============================================================================
-- KICKSTART.NVIM (Migrated User Config)
-- =============================================================================

-- Set <space> as the leader key
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
vim.g.have_nerd_font = true

-- =============================================================================
-- 1. LAZY.NVIM BOOTSTRAP
-- =============================================================================
local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system {
    'git', 'clone', '--filter=blob:none',
    'https://github.com/folke/lazy.nvim.git',
    '--branch=stable', lazypath,
  }
end
vim.opt.rtp:prepend(lazypath)

-- =============================================================================
-- 2. PLUGINS
-- =============================================================================
require('lazy').setup({
  -- Smart Buffer Closing (keeps split open)
  { 'moll/vim-bbye' },

  -- Autopairs (Required for Tabout)
  {
    'windwp/nvim-autopairs',
    event = "InsertEnter",
    config = true
  },

  -- Bufferline (Visual Tabs)
  {
    'akinsho/bufferline.nvim',
    version = "*",
    dependencies = 'nvim-tree/nvim-web-devicons',
    config = function()
      require("bufferline").setup{
        options = {
          mode = "buffers",
          separator_style = "thin",
          indicator = { style = 'icon', icon = '▎' },
          show_buffer_close_icons = false,
          show_close_icon = false,
        }
      }
    end,
  },

  -- Copilot (Vimscript version)
  {
    "github/copilot.vim",
    -- Init runs BEFORE plugin loads (Critical for mapping)
    init = function()
      vim.g.copilot_no_tab_map = true
      vim.g.copilot_assume_mapped = true
    end,
    config = function()
      vim.g.copilot_enabled = 1
      vim.keymap.set('i', '<M-l>', 'copilot#AcceptWord()', { expr = true, replace_keycodes = false })
      vim.keymap.set('i', '<M-;>', 'copilot#AcceptLine()', { expr = true, replace_keycodes = false })
      vim.keymap.set('i', '<M-\'>', 'copilot#Accept("<CR>")', { expr = true, replace_keycodes = false })
      vim.cmd('autocmd InsertLeave * :call copilot#Clear()')
    end
  },

  -- Tabout (Tab out of quotes/brackets)
  {
    "abecodes/tabout.nvim",
    lazy = false,
    priority = 1000, 
    dependencies = { 
      "nvim-treesitter/nvim-treesitter", 
      "hrsh7th/nvim-cmp", 
      "windwp/nvim-autopairs" 
    },
    config = function()
      require("tabout").setup({
        tabkey = "<Tab>",
        backwards_tabkey = "<S-Tab>",
        act_as_tab = true,
        act_as_shift_tab = false,
        enable_backwards = true,
        completion = true, 
        ignore_beginning = true,
        exclude = {},
      })
    end,
  },

  -- Git related plugins
  'tpope/vim-fugitive',
  'tpope/vim-rhubarb',

  -- Detect tabstop and shiftwidth automatically
  'tpope/vim-sleuth',

  -- Standard Kickstart LSP/Completion bundle
  {
    'neovim/nvim-lspconfig',
    dependencies = {
      'williamboman/mason.nvim',
      'williamboman/mason-lspconfig.nvim',
      'j-hui/fidget.nvim',
    },
  },

  {
    'hrsh7th/nvim-cmp',
    dependencies = {
      'L3MON4D3/LuaSnip',
      'saadparwaiz1/cmp_luasnip',
      'hrsh7th/cmp-nvim-lsp',
      'rafamadriz/friendly-snippets',
    },
  },

  -- Treesitter (Highlighting & Parsing - Vital for Tabout)
  {
    'nvim-treesitter/nvim-treesitter',
    dependencies = {
      'nvim-treesitter/nvim-treesitter-textobjects',
    },
    build = ':TSUpdate',
    config = function()
      require('nvim-treesitter.configs').setup {
        ensure_installed = { 'c', 'cpp', 'go', 'lua', 'python', 'rust', 'vimdoc', 'vim', 'bash' },
        auto_install = false,
        highlight = { enable = true }, -- REQUIRED for Tabout
        indent = { enable = true },
      }
    end,
  },

  -- Legacy Utilities
  { 'preservim/vimux' },
  { 'lambdalisue/suda.vim' },
  { 'tpope/vim-surround' },
  { 'tpope/vim-repeat' },
  { 'tpope/vim-commentary' },
  { 'folke/lsp-colors.nvim', event = "BufRead" },

  -- Tmux Navigator
  {
    'christoomey/vim-tmux-navigator',
    cmd = { "TmuxNavigateLeft", "TmuxNavigateDown", "TmuxNavigateUp", "TmuxNavigateRight" },
    keys = {
      { "<c-h>", "<cmd><C-U>TmuxNavigateLeft<cr>" },
      { "<c-j>", "<cmd><C-U>TmuxNavigateDown<cr>" },
      { "<c-k>", "<cmd><C-U>TmuxNavigateUp<cr>" },
      { "<c-l>", "<cmd><C-U>TmuxNavigateRight<cr>" },
      { "<c-\\>", "<cmd><C-U>TmuxNavigatePrevious<cr>" },
    }
  },

  -- Nvim-Tree
  {
    "nvim-tree/nvim-tree.lua",
    version = "*",
    lazy = false,
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("nvim-tree").setup({
        sync_root_with_cwd = true,
        respect_buf_cwd = true,
        update_focused_file = { enable = true, update_root = true },
      })
    end,
  },

  -- Telescope
  {
    'nvim-telescope/telescope.nvim',
    branch = '0.1.x',
    dependencies = { 'nvim-lua/plenary.nvim' },
  },

  -- Theme
  {
    'folke/tokyonight.nvim',
    priority = 1000,
    config = function() vim.cmd.colorscheme 'tokyonight-night' end
  },

  -- Statusline
  {
    'nvim-lualine/lualine.nvim',
    opts = {
      options = {
        icons_enabled = true,
        theme = 'tokyonight',
        component_separators = '|',
        section_separators = '',
      },
    },
  },
})

-- =============================================================================
-- 3. OPTIONS & SETTINGS
-- =============================================================================
vim.o.mouse = "a"
vim.o.number = true
vim.o.relativenumber = true
vim.opt.breakindent = true
vim.opt.undofile = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.updatetime = 250
vim.opt.timeoutlen = 300
vim.opt.completeopt = 'menuone,noselect'
vim.opt.termguicolors = true

-- Indentation (User Config)
vim.opt.shiftwidth = 2
vim.opt.softtabstop = 2
vim.opt.tabstop = 8
vim.opt.expandtab = true

-- =============================================================================
-- 4. KEYMAPS
-- =============================================================================
vim.keymap.set({ 'n', 'v' }, '<Space>', '<Nop>', { silent = true })

-- Buffer Navigation (Bufferline + Bbye)
vim.keymap.set("n", "H", ":BufferLineCyclePrev<CR>", { desc = "Prev Buffer" })
vim.keymap.set("n", "L", ":BufferLineCycleNext<CR>", { desc = "Next Buffer" })
vim.keymap.set("n", "W", ":Bdelete!<CR>", { desc = "Close Buffer" })

-- Insert Mode Helpers
vim.keymap.set("i", "<C-u>", "<Esc>I", { noremap = true, silent = true })
vim.keymap.set("i", "<C-o>", "<Esc>A", { noremap = true, silent = true })

-- File Explorer
vim.keymap.set("n", "<leader>e", ":NvimTreeToggle<CR>", { desc = "Toggle NvimTree" })

-- =============================================================================
-- 5. AUTOCOMMANDS (INDENTATION)
-- =============================================================================
local indent_group = vim.api.nvim_create_augroup("LanguageSpecificIndents", { clear = true })

vim.api.nvim_create_autocmd("FileType", {
  group = indent_group,
  pattern = { "python", "rust", "java" },
  callback = function()
    vim.bo.shiftwidth = 4
    vim.bo.softtabstop = 4
    vim.bo.tabstop = 4
    vim.bo.expandtab = true
  end,
})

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
-- 6. USER CUSTOM SCRIPTS
-- =============================================================================

-- --- Script 1: NvimTree Auto-Close ---
local function tab_win_closed(winnr)
  local api = require "nvim-tree.api"
  local tabnr = vim.api.nvim_win_get_tabpage(winnr)
  local bufnr = vim.api.nvim_win_get_buf(winnr)
  local buf_info = vim.fn.getbufinfo(bufnr)[1]
  local tab_wins = vim.tbl_filter(function(w) return w ~= winnr end, vim.api.nvim_tabpage_list_wins(tabnr))
  local tab_bufs = vim.tbl_map(vim.api.nvim_win_get_buf, tab_wins)
  if buf_info.name:match(".*NvimTree_%d*$") then
    if not vim.tbl_isempty(tab_bufs) then
      api.tree.close()
    end
  else
    if #tab_bufs == 1 then
      local last_buf_info = vim.fn.getbufinfo(tab_bufs[1])[1]
      if last_buf_info.name:match(".*NvimTree_%d*$") then
        vim.schedule(function()
          if #vim.api.nvim_list_wins() == 1 then
            vim.cmd "quit"
          else
            vim.api.nvim_win_close(tab_wins[1], true)
          end
        end)
      end
    end
  end
end

vim.api.nvim_create_autocmd("WinClosed", {
  callback = function()
    local winnr = tonumber(vim.fn.expand("<amatch>"))
    if winnr and vim.api.nvim_win_is_valid(winnr) then
      tab_win_closed(winnr)
    end
  end,
  nested = true,
})


-- --- Script 2: Tmux Runner ---
_G.runner_panes = {}

local function is_pane_valid(pane_id)
  if not pane_id then return false end
  local check_cmd = "tmux list-panes -F '#{pane_id}'"
  local existing_panes = vim.fn.system(check_cmd)
  return existing_panes:find(pane_id .. "\n", 1, true) ~= nil
end

local function send_cmd_to_pane(pane_id, cmd)
  local clear_cmd = vim.fn.shellescape("clear")
  local escaped_cmd = vim.fn.shellescape(cmd)
  local send_keys_clear = string.format("tmux send-keys -t %s %s Enter", pane_id, clear_cmd)
  local send_keys_actual = string.format("tmux send-keys -t %s %s Enter", pane_id, escaped_cmd)

  vim.fn.system(send_keys_clear)
  vim.fn.system(send_keys_actual)
  if vim.v.shell_error ~= 0 then
    vim.notify("Failed to send command to tmux pane " .. pane_id, vim.log.levels.ERROR)
    return false
  end
  return true
end

local function compile_and_run()
  vim.cmd('write')
  local bufnr = vim.api.nvim_get_current_buf()
  local fullpath = vim.api.nvim_buf_get_name(bufnr)
  local dir = vim.fn.fnamemodify(fullpath, ':h')
  local exe = vim.fn.fnamemodify(fullpath, ':r')
  local filetype = vim.bo.filetype
  local args = vim.fn.input("Enter arguments (optional): ")

  local cmd_core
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

  local cmd_final = cmd_core
  local target_pane_id = _G.runner_panes[bufnr]

  if is_pane_valid(target_pane_id) then
    if not send_cmd_to_pane(target_pane_id, cmd_final) then
      _G.runner_panes[bufnr] = nil
    end
  else
    local current_pane = os.getenv('TMUX_PANE')
    if not current_pane then
      vim.notify("Not running inside tmux?", vim.log.levels.WARN)
      vim.fn.VimuxRunCommand(vim.fn.shellescape(cmd_final))
      return
    end
    local escaped_dir = vim.fn.shellescape(dir)
    local create_cmd = string.format('tmux split-window -P -F "#{pane_id}" -v -p 20 -t %s -c %s', current_pane, escaped_dir)
    local new_pane_id = vim.fn.trim(vim.fn.system(create_cmd))
    if vim.v.shell_error ~= 0 or new_pane_id == "" then
      vim.notify("Failed to create tmux pane.", vim.log.levels.ERROR)
      _G.runner_panes[bufnr] = nil
      return
    end
    _G.runner_panes[bufnr] = new_pane_id
    if not send_cmd_to_pane(new_pane_id, cmd_final) then
      _G.runner_panes[bufnr] = nil
    end
  end
end

vim.keymap.set("n", "<leader>r", compile_and_run, { desc = "Compile and Run" })

vim.api.nvim_create_autocmd("VimLeavePre", {
  pattern = "*",
  callback = function()
    if os.getenv('TMUX_PANE') then
      for bufnr, pane_id in pairs(_G.runner_panes) do
        if is_pane_valid(pane_id) then
          vim.fn.system(string.format("tmux kill-pane -t %s", pane_id))
        end
      end
      _G.runner_panes = {}
    end
  end,
})

-- =============================================================================
-- 7. LSP & COMPLETION CONFIG (Mason v2.0 Compliant)
-- =============================================================================
require('mason').setup()

local servers = {
  clangd = {},
  pyright = {},
  rust_analyzer = {},
  gopls = {},
}

local capabilities = vim.lsp.protocol.make_client_capabilities()
capabilities = require('cmp_nvim_lsp').default_capabilities(capabilities)
capabilities.offsetEncoding = { "utf-16" }

local on_attach = function(_, bufnr)
  local nmap = function(keys, func, desc)
    if desc then desc = 'LSP: ' .. desc end
    vim.keymap.set('n', keys, func, { buffer = bufnr, desc = desc })
  end
  nmap('gd', vim.lsp.buf.definition, '[G]oto [D]efinition')
  nmap('K', vim.lsp.buf.hover, 'Hover Documentation')
end

require('mason-lspconfig').setup({
  ensure_installed = vim.tbl_keys(servers),
  handlers = {
    function(server_name)
      require('lspconfig')[server_name].setup {
        capabilities = capabilities,
        on_attach = on_attach,
      }
    end,
  }
})

local cmp = require 'cmp'
local luasnip = require 'luasnip'
require('luasnip.loaders.from_vscode').lazy_load()

cmp.setup {
  snippet = { expand = function(args) luasnip.lsp_expand(args.body) end },
  mapping = cmp.mapping.preset.insert {
    ['<C-d>'] = cmp.mapping.scroll_docs(-4),
    ['<C-f>'] = cmp.mapping.scroll_docs(4),
    ['<C-Space>'] = cmp.mapping.complete(),
    ['<CR>'] = cmp.mapping.confirm { select = true },
    ['<Tab>'] = nil,
    ['<S-Tab>'] = nil,
  },
  sources = {
    { name = 'nvim_lsp' },
    { name = 'luasnip' },
  },
}
