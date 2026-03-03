-- =============================================================================
-- KICKSTART.NVIM (Fixed: Telescope Warnings & Copilot Lua)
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
  -- MCPHUB with mcpserver config
  { 'ravitemer/mcphub.nvim',
    dependencies = { "nvim-lua/plenary.nvim" },
    build = "npm install -g mcp-hub@latest", -- installs mcp-hub node binary globally
    config = function()
      require("mcphub").setup({
        config = vim.fn.expand("~/.config/nvim/mcpservers.json"),
        on_ready = function()
          vim.notify("MCPHub Started!", vim.log.levels.INFO)
        end,
      })
    end
  },

  -- Avante.nvim for AI chat and tool runner UI
  {
    'yetone/avante.nvim',
    event = "VeryLazy",
    lazy = false,
    version = false,
    build = "make",
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "nvim-lua/plenary.nvim",
      "MunifTanjim/nui.nvim",
      "stevearc/dressing.nvim",
      "nvim-tree/nvim-web-devicons",
      "ravitemer/mcphub.nvim",
    },
    opts = {
      -- set provider to copilot since it is already being used
      provider = "copilot",
      auto_suggestions_provider = "copilot",

      -- Hexstrike Tools connecting to Avante
      custom_tools = function()
        return {
          require("mcphub.extensions.avante").mcp_tool(), 
        }
      end,

      behaviour = {
        auto_suggestions = false, -- disable auto suggestions to avoid conflict with copilot
      },
    },
  },

  -- TELESCOPE (Switched to 'master' to fix deprecation warnings)
  {
    'nvim-telescope/telescope.nvim',
    branch = 'master', -- 0.1.x is too old for Nvim 0.10+
    dependencies = { 'nvim-lua/plenary.nvim' },
  },

  -- COPILOT LUA (Native version - Fixes "Double Enter" glitch)
  {
    "zbirenbaum/copilot.lua",
    cmd = "Copilot",
    event = "InsertEnter",
    config = function()
      require("copilot").setup({
        suggestion = {
          enabled = true,
          auto_trigger = true,
          keymap = {
            -- Your preferred keys:
            accept = "<M-'>",      -- Alt+' to Accept All
            accept_word = "<M-l>", -- Alt+l to Accept Word
            accept_line = "<M-;>", -- Alt+; to Accept Line
            next = "<M-]>",
            prev = "<M-[>",
            dismiss = "<C-]>",
          },
        },
        panel = { enabled = true }, -- Disable the side panel if you don't use it
      })
    end,
  },

  -- FORMATTING ENGINE (Conform.nvim)
  {
    'stevearc/conform.nvim',
    lazy = false,
    keys = {
      {
        '<leader>lf',
        function()
          require('conform').format { async = true, lsp_fallback = true }
        end,
        mode = '',
        desc = '[L]SP [F]ormat',
      },
    },
    opts = {
      notify_on_error = false,
      format_on_save = false,
      formatters_by_ft = {
        lua = { 'stylua' },
        python = { 'isort', 'black' },
      },
    },
  },

  -- Which-Key (Visual Menu)
  {
    'folke/which-key.nvim',
    event = 'VeryLazy',
    init = function()
      vim.o.timeout = true
      vim.o.timeoutlen = 300
    end,
    config = function() 
      local wk = require("which-key")
      wk.setup()
      wk.add({
        { "<leader>c", group = "[C]ode" },
        { "<leader>d", group = "[D]ocument" },
        { "<leader>g", group = "[G]it" },
        { "<leader>h", group = "Git [H]unk" },
        { "<leader>r", group = "[R]un / [R]ename" },
        { "<leader>s", group = "[S]earch" },
        { "<leader>l", group = "[L]SP / [L]anguage" },
	{ "<leader>a", group = "[A]vante AI" },
      })
    end,
  },

  -- Smart Buffer Closing
  { 'moll/vim-bbye' },

  -- Autopairs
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

  -- Tabout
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

  -- Git
  'tpope/vim-fugitive',
  'tpope/vim-rhubarb',

  -- Sleuth
  'tpope/vim-sleuth',

  -- LSP Support
  {
    'neovim/nvim-lspconfig',
    dependencies = {
      'williamboman/mason.nvim',
      'williamboman/mason-lspconfig.nvim',
      'whoissethdaniel/mason-tool-installer.nvim',
      'j-hui/fidget.nvim',
      {
        "folke/lazydev.nvim",
        ft = "lua", 
        opts = {
          library = {
            { path = "luvit-meta/library", words = { "vim%.uv" } },
          },
        },
      },
    },
  },

  -- Autocompletion
  {
    'hrsh7th/nvim-cmp',
    dependencies = {
      'L3MON4D3/LuaSnip',
      'saadparwaiz1/cmp_luasnip',
      'hrsh7th/cmp-nvim-lsp',
      'rafamadriz/friendly-snippets',
    },
  },

  -- Treesitter
  {
    'nvim-treesitter/nvim-treesitter',
    dependencies = {
      'nvim-treesitter/nvim-treesitter-textobjects',
    },
    build = ':TSUpdate',
    config = function()
      require('nvim-treesitter.configs').setup {
        ensure_installed = { 'c', 'cpp', 'go', 'lua', 'python', 'rust', 'vimdoc', 'vim', 'bash', 'markdown', 'markdown_inline', 'java', 'json', 'yaml', 'toml', 'asm' },
        auto_install = false,
        highlight = { enable = true },
        indent = { enable = true },
      }
    end,
  },

  -- Utilities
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
vim.opt.shiftwidth = 2
vim.opt.softtabstop = 2
vim.opt.tabstop = 8
vim.opt.expandtab = true

-- =============================================================================
-- 4. KEYMAPS
-- =============================================================================
vim.keymap.set({ 'n', 'v' }, '<Space>', '<Nop>', { silent = true })

-- Buffer Navigation
vim.keymap.set("n", "H", ":BufferLineCyclePrev<CR>", { desc = "Prev Buffer" })
vim.keymap.set("n", "L", ":BufferLineCycleNext<CR>", { desc = "Next Buffer" })
vim.keymap.set("n", "W", ":Bdelete!<CR>", { desc = "Close Buffer" })

-- Insert Mode Helpers
vim.keymap.set("i", "<C-u>", "<Esc>I", { noremap = true, silent = true })
vim.keymap.set("i", "<C-o>", "<Esc>A", { noremap = true, silent = true })

-- File Explorer
vim.keymap.set("n", "<leader>e", ":NvimTreeToggle<CR>", { desc = "Toggle NvimTree" })

-- Move Lines (Alt+j/k)
vim.keymap.set("n", "<A-j>", ":m .+1<CR>==", { desc = "Move Line Down" })
vim.keymap.set("n", "<A-k>", ":m .-2<CR>==", { desc = "Move Line Up" })
vim.keymap.set("i", "<A-j>", "<Esc>:m .+1<CR>==gi", { desc = "Move Line Down" })
vim.keymap.set("i", "<A-k>", "<Esc>:m .-2<CR>==gi", { desc = "Move Line Up" })
vim.keymap.set("v", "<A-j>", ":m '>+1<CR>gv=gv", { desc = "Move Selection Down" })
vim.keymap.set("v", "<A-k>", ":m '<-2<CR>gv=gv", { desc = "Move Selection Up" })

-- LunarVim Globals
local builtin = require 'telescope.builtin'
vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = '[F]ind [F]iles' })
vim.keymap.set('n', '<leader>fg', builtin.live_grep, { desc = '[F]ind by [G]rep' })
vim.keymap.set('n', '<leader>fb', builtin.buffers, { desc = '[F]ind [B]uffers' })
vim.keymap.set('n', '<leader>fh', builtin.help_tags, { desc = '[F]ind [H]elp' })
vim.keymap.set('n', '<leader>sk', builtin.keymaps, { desc = '[S]earch [K]eymaps' })
vim.keymap.set('n', '<leader>gs', vim.cmd.Git, { desc = '[G]it [S]tatus' })
vim.keymap.set('n', '<leader>v', ':vsplit<CR>', { desc = 'Vertical Split' })
vim.keymap.set('n', '<leader>h', ':split<CR>', { desc = 'Horizontal Split' })
vim.keymap.set('n', '<leader>dt', vim.diagnostic.setloclist, { desc = '[D]iagnostic [T]oggle List' })

-- =============================================================================
-- 5. AUTOCOMMANDS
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
-- Script 1: NvimTree Auto-Close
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


-- Script 2: Tmux Runner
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
-- 7. LSP & COMPLETION CONFIG
-- =============================================================================
require('mason').setup()

-- 1. Auto-Install Formatters (Black, Isort, Stylua)
require('mason-tool-installer').setup({
  ensure_installed = {
    'black', 'isort', 'stylua', 
    'clangd', 'pyright', 'rust_analyzer', 'gopls', 'lua_ls' 
  },
})

-- 2. Setup LSP Config
require('mason-lspconfig').setup({
  handlers = {
    function(server_name)
      local capabilities = require('cmp_nvim_lsp').default_capabilities()
      capabilities.offsetEncoding = { "utf-16" }
      local opts = { capabilities = capabilities }
      
      if server_name == "lua_ls" then
        opts.settings = { Lua = { diagnostics = { globals = { 'vim' } } } }
      end

      require('lspconfig')[server_name].setup(opts)
    end,
  }
})

-- 3. THE KEYMAP LISTENER (LspAttach)
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('UserLspConfig', { clear = true }),
  callback = function(event)
    local map = function(keys, func, desc)
      vim.keymap.set('n', keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
    end

    print("LSP KEYS SET!")

    -- Navigation
    map('gd', require('telescope.builtin').lsp_definitions, '[G]oto [D]efinition')
    map('gr', require('telescope.builtin').lsp_references, '[G]oto [R]eferences')
    map('gI', require('telescope.builtin').lsp_implementations, '[G]oto [I]mplementation')
    map('<leader>D', require('telescope.builtin').lsp_type_definitions, 'Type [D]efinition')
    map('<leader>ds', require('telescope.builtin').lsp_document_symbols, '[D]ocument [S]ymbols')

    -- Diagnostics
    map('gl', vim.diagnostic.open_float, 'Show Line Diagnostics') 
    map('[d', vim.diagnostic.goto_prev, 'Previous Diagnostic')
    map(']d', vim.diagnostic.goto_next, 'Next Diagnostic')

    -- Standard
    map('K', vim.lsp.buf.hover, 'Hover Documentation')
    map('<leader>rn', vim.lsp.buf.rename, '[R]e[n]ame')
    map('<leader>ca', vim.lsp.buf.code_action, '[C]ode [A]ction')
  end,
})

-- 4. Autocompletion (CMP)
local cmp = require 'cmp'
local luasnip = require 'luasnip'
require('luasnip.loaders.from_vscode').lazy_load()

cmp.setup {
  snippet = { expand = function(args) luasnip.lsp_expand(args.body) end },
  mapping = cmp.mapping.preset.insert {
    -- Scroll down/up (Pre-selects the item)
    ['<C-n>'] = cmp.mapping.select_next_item(),
    ['<C-p>'] = cmp.mapping.select_prev_item(),

    -- ACCEPT / EXPAND SNIPPET (The "Yes" Key)
    -- Use this when you need to trigger a snippet expansion
    ['<C-l>'] = cmp.mapping.confirm { select = true },

    -- Scroll documentation window
    ['<C-d>'] = cmp.mapping.scroll_docs(-4),
    ['<C-f>'] = cmp.mapping.scroll_docs(4),
    ['<C-Space>'] = cmp.mapping.complete(),
    
    -- DISABLE ENTER (Let Enter always be Newline)
    ['<CR>'] = nil, 

    -- Disable Tab (Let Tabout handle it)
    ['<Tab>'] = nil,
    ['<S-Tab>'] = nil,
  },
  sources = {
    { name = 'nvim_lsp' },
    { name = 'luasnip' },
  },
}
