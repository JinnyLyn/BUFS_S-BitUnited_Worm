local ok, secrets = pcall(require, "secrets")
if ok then
  if secrets.gemini_api_key then
    vim.env.GEMINI_API_KEY = secrets.gemini_api_key
  end
  if secrets.openclaw_gateway_token then
    vim.env.OPENCLAW_GATEWAY_TOKEN = secrets.openclaw_gateway_token
  end
end

-- =============================================================================
-- KICKSTART.NVIM (Fixed & Cleaned)
-- =============================================================================

vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
vim.g.have_nerd_font = true

-- =============================================================================
-- 1. LAZY.NVIM BOOTSTRAP
-- =============================================================================
local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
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
  { 
    'ravitemer/mcphub.nvim',
    dependencies = { "nvim-lua/plenary.nvim" },
    build = "npm install -g mcp-hub@latest", 
    config = function()
      require("mcphub").setup({
        config = vim.fn.expand("~/.config/nvim/mcpservers.json"),
	auto_approve = false, -- approve tools manually until stable
        on_ready = function()
          vim.notify("MCPHub Started!", vim.log.levels.INFO)
        end,
      })
    end
  },

  {
    "ravitemer/codecompanion-history.nvim",
    dependencies = { "olimorris/codecompanion.nvim", "folke/snacks.nvim" },
  },
  
  {
    "olimorris/codecompanion.nvim",
    lazy = false,
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
      "ravitemer/mcphub.nvim",
    },
    keys = {
      { "<C-a>", "<cmd>CodeCompanionChat Toggle<cr>", mode = { "n", "v" }, desc = "Toggle AI Chat" },
      { "<C-a>", "<Esc><cmd>CodeCompanionChat Toggle<cr>", mode = "i", desc = "Toggle AI Chat" },
      { "<leader>ac", "<cmd>CodeCompanionActions<cr>", mode = { "n", "v" }, desc = "AI Actions" },
    },
    opts = {
      adapters = {
        http = {
          opts = {
            show_model_choices = false,
          },

          openclaw = function()
            return require("codecompanion.adapters").extend("openai_compatible", {
              name = "openclaw",
              formatted_name = "OpenClaw",
              env = {
                url = "http://127.0.0.1:18789",
                api_key = "OPENCLAW_GATEWAY_TOKEN",
              },
              schema = {
                model = {
                  default = "openclaw:main",
                },
                temperature = {
                  default = 0,
                },
                max_tokens = {
                  default = 8192,
                },
              },
            })
          end,
        },
      },

      extensions = {
        mcphub = {
          callback = "mcphub.extensions.codecompanion",
          opts = {
            show_result_in_chat = false,
            make_vars = false,
            make_slash_commands = true,
          },
        },
        history = {
          enabled = true,
          opts = {
            keymap = "gh",
            save_chat_keymap = "sc",
            auto_save = true,
            continue_last_chat = true,
            delete_on_clearing_chat = true,
            expiration_days = 0,
            picker = "snacks",
            picker_keymaps = {
              rename = { n = "r", i = "<M-r>" },
              delete = { n = "d", i = "<M-d>" },
              duplicate = { n = "y", i = "<M-y>" },
            },
            dir_to_save = vim.fn.stdpath("data") .. "/codecompanion_history",
          },
        },
      },

      interactions = {
        chat = {
          adapter = "openclaw",
          keymaps = {
            send = {
              modes = { n = "<CR>", i = "<C-CR>" },
            },
            close = {
              modes = { n = "q" },
            },
          },
        },
        inline = {
          adapter = "openclaw",
        },
        cmd = {
          adapter = "openclaw",
        },
      },

      display = {
        chat = {
          show_settings = false,
          window = {
            layout = "vertical", -- float|vertical|horizontal|buffer
            width = 0.3,
          },
        },
      },
    },
  },


  {
    'nvim-telescope/telescope.nvim',
    branch = 'master', 
    dependencies = { 'nvim-lua/plenary.nvim' },
  },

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
            accept_word = "<M-l>", 
            accept_line = "<M-;>", 
            accept = "<M-'>",      
            next = "<M-]>",
            prev = "<M-[>",
            dismiss = "<C-]>",
          },
        },
        panel = { enabled = true }, 
      })
    end,
  },

  {
    'stevearc/conform.nvim',
    lazy = false,
    keys = {
      {
        '<leader>lf',
        function() require('conform').format { async = true, lsp_fallback = true } end,
        mode = '',
        desc = '[L]SP [F]ormat',
      },
    },
    opts = {
      notify_on_error = false,
      format_on_save = false,
      formatters_by_ft = { lua = { 'stylua' }, python = { 'isort', 'black' } },
    },
  },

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
        { "<leader>a", group = "[A]I / CodeCompanion" },
      })
    end,
  },

  { 'moll/vim-bbye' },

  { 'windwp/nvim-autopairs', event = "InsertEnter", config = true },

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

  {
    "abecodes/tabout.nvim",
    lazy = false,
    priority = 1000, 
    dependencies = { "nvim-treesitter/nvim-treesitter", "hrsh7th/nvim-cmp", "windwp/nvim-autopairs" },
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

  'tpope/vim-fugitive',
  'tpope/vim-rhubarb',
  'tpope/vim-sleuth',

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
        opts = { library = { { path = "luvit-meta/library", words = { "vim%.uv" } } } },
      },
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

  {
    'nvim-treesitter/nvim-treesitter',
    dependencies = { 'nvim-treesitter/nvim-treesitter-textobjects' },
    build = ':TSUpdate',
    config = function()
      require('nvim-treesitter.configs').setup {
        ensure_installed = { 'c', 'cpp', 'go', 'lua', 'python', 'rust', 'vimdoc', 'vim', 'bash', 'markdown', 'markdown_inline', 'java', 'json', 'yaml', 'toml', 'asm' },
        auto_install = false,
        highlight = { enable = true },
        indent = { enable = true },
        textobjects = {
          select = {
            enable = true,
            lookahead = true, 
            keymaps = {
              ["af"] = "@function.outer", 
              ["if"] = "@function.inner", 
              ["ac"] = "@class.outer",    
              ["ic"] = "@class.inner",    
            },
          },
        },
      }
    end,
  },

  { 'preservim/vimux' },
  { 'lambdalisue/suda.vim' },
  { 'tpope/vim-surround' },
  { 'tpope/vim-repeat' },
  { 'tpope/vim-commentary' },
  { 'folke/lsp-colors.nvim', event = "BufRead" },

  {
    'christoomey/vim-tmux-navigator',
    cmd = { "TmuxNavigateLeft", "TmuxNavigateDown", "TmuxNavigateUp", "TmuxNavigateRight" },
    keys = {
      { "<c-h>", "<cmd>TmuxNavigateLeft<cr>" },
      { "<c-j>", "<cmd>TmuxNavigateDown<cr>" },
      { "<c-k>", "<cmd>TmuxNavigateUp<cr>" },
      { "<c-l>", "<cmd>TmuxNavigateRight<cr>" },
      { "<c-\\>", "<cmd>TmuxNavigatePrevious<cr>" },
    }
  },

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

  {
    'folke/tokyonight.nvim',
    priority = 1000,
    config = function() vim.cmd.colorscheme 'tokyonight-night' end
  },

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
vim.opt.splitright = true

-- =============================================================================
-- 4. KEYMAPS
-- =============================================================================
vim.keymap.set({ 'n', 'v' }, '<Space>', '<Nop>', { silent = true })

vim.keymap.set("n", "H", ":BufferLineCyclePrev<CR>", { desc = "Prev Buffer" })
vim.keymap.set("n", "L", ":BufferLineCycleNext<CR>", { desc = "Next Buffer" })
vim.keymap.set("n", "W", ":Bdelete!<CR>", { desc = "Close Buffer" })

vim.keymap.set("i", "<C-u>", "<Esc>I", { noremap = true, silent = true })
vim.keymap.set("i", "<C-o>", "<Esc>A", { noremap = true, silent = true })

vim.keymap.set("n", "<leader>e", ":NvimTreeToggle<CR>", { desc = "Toggle NvimTree" })

vim.keymap.set("n", "<A-j>", ":m .+1<CR>==", { desc = "Move Line Down" })
vim.keymap.set("n", "<A-k>", ":m .-2<CR>==", { desc = "Move Line Up" })
vim.keymap.set("i", "<A-j>", "<Esc>:m .+1<CR>==gi", { desc = "Move Line Down" })
vim.keymap.set("i", "<A-k>", "<Esc>:m .-2<CR>==gi", { desc = "Move Line Up" })
vim.keymap.set("v", "<A-j>", ":m '>+1<CR>gv=gv", { desc = "Move Selection Down" })
vim.keymap.set("v", "<A-k>", ":m '<-2<CR>gv=gv", { desc = "Move Selection Up" })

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

-- Ctrl + arrow keys to resize windows
vim.keymap.set("n", "<C-Up>", "<cmd>resize +2<CR>", { desc = "Increase Window Height" })
vim.keymap.set("n", "<C-Down>", "<cmd>resize -2<CR>", { desc = "Decrease Window Height" })
vim.keymap.set("n", "<C-Left>", "<cmd>vertical resize -2<CR>", { desc = "Decrease Window Width" })
vim.keymap.set("n", "<C-Right>", "<cmd>vertical resize +2<CR>", { desc = "Increase Window Width" })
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

vim.api.nvim_create_autocmd("FileType", {
  pattern = "codecompanion",
  callback = function(opts)
    local map = function(keys, func)
      vim.keymap.set("n", keys, func, { buffer = opts.buf, silent = true })
    end
    map("<C-h>", "<cmd>TmuxNavigateLeft<CR>")
    map("<C-j>", "<cmd>TmuxNavigateDown<CR>")
    map("<C-k>", "<cmd>TmuxNavigateUp<CR>")
    map("<C-l>", "<cmd>TmuxNavigateRight<CR>")
    map("<C-\\>", "<cmd>TmuxNavigatePrevious<CR>")
  end,
})

-- =============================================================================
-- 6. USER CUSTOM SCRIPTS
-- =============================================================================
local function is_sidebar_buffer(bufnr)
  local name = vim.api.nvim_buf_get_name(bufnr)
  local ft = vim.bo[bufnr].filetype

  return name:match(".*NvimTree_%d*$")
    or ft == "codecompanion"
end

local function tab_win_closed(winnr)
  local api = require("nvim-tree.api")
  local tabnr = vim.api.nvim_win_get_tabpage(winnr)
  local bufnr = vim.api.nvim_win_get_buf(winnr)

  local tab_wins = vim.tbl_filter(function(w)
    return w ~= winnr
  end, vim.api.nvim_tabpage_list_wins(tabnr))

  local tab_bufs = vim.tbl_map(vim.api.nvim_win_get_buf, tab_wins)

  -- If NvimTree itself was closed, also close the tree cleanly
  if vim.api.nvim_buf_get_name(bufnr):match(".*NvimTree_%d*$") then
    if not vim.tbl_isempty(tab_bufs) then
      api.tree.close()
    end
    return
  end

  -- If only sidebars are left, quit Neovim
  local only_sidebars_left = #tab_bufs > 0
  for _, b in ipairs(tab_bufs) do
    if not is_sidebar_buffer(b) then
      only_sidebars_left = false
      break
    end
  end

  if only_sidebars_left then
    vim.schedule(function()
      vim.cmd("qa")
    end)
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
  if filetype == 'c' then cmd_core = "gcc " .. fullpath .. " -o " .. exe .. " && " .. exe .. " " .. args
  elseif filetype == 'cpp' then cmd_core = "g++ " .. fullpath .. " -o " .. exe .. " && " .. exe .. " " .. args
  elseif filetype == 'rust' then
    local cargo_args = ""
    if args ~= "" then cargo_args = " -- " .. args end
    cmd_core = "cargo run" .. cargo_args
  elseif filetype == 'go' then cmd_core = "go run " .. fullpath .. " " .. args
  elseif filetype == 'sh' then cmd_core = "sh " .. fullpath .. " " .. args
  elseif filetype == 'python' then cmd_core = "python " .. fullpath .. " " .. args
  else
    vim.notify("No compile/run command for filetype: " .. filetype, vim.log.levels.WARN)
    return
  end

  local cmd_final = cmd_core
  local target_pane_id = _G.runner_panes[bufnr]

  if is_pane_valid(target_pane_id) then
    if not send_cmd_to_pane(target_pane_id, cmd_final) then _G.runner_panes[bufnr] = nil end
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
    if not send_cmd_to_pane(new_pane_id, cmd_final) then _G.runner_panes[bufnr] = nil end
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

require('mason-tool-installer').setup({
  ensure_installed = { 'black', 'isort', 'stylua', 'clangd', 'pyright', 'rust_analyzer', 'gopls', 'lua_ls' },
})

require('mason-lspconfig').setup({
  handlers = {
    function(server_name)
      local capabilities = require('cmp_nvim_lsp').default_capabilities()
      capabilities.offsetEncoding = { "utf-16" }
      local opts = { capabilities = capabilities }
      if server_name == "lua_ls" then opts.settings = { Lua = { diagnostics = { globals = { 'vim' } } } } end
      require('lspconfig')[server_name].setup(opts)
    end,
  }
})

vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('UserLspConfig', { clear = true }),
  callback = function(event)
    local map = function(keys, func, desc)
      vim.keymap.set('n', keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
    end
    map('gd', require('telescope.builtin').lsp_definitions, '[G]oto [D]efinition')
    map('gr', require('telescope.builtin').lsp_references, '[G]oto [R]eferences')
    map('gI', require('telescope.builtin').lsp_implementations, '[G]oto [I]mplementation')
    map('<leader>D', require('telescope.builtin').lsp_type_definitions, 'Type [D]efinition')
    map('<leader>ds', require('telescope.builtin').lsp_document_symbols, '[D]ocument [S]ymbols')
    map('gl', vim.diagnostic.open_float, 'Show Line Diagnostics') 
    map('[d', vim.diagnostic.goto_prev, 'Previous Diagnostic')
    map(']d', vim.diagnostic.goto_next, 'Next Diagnostic')
    map('K', vim.lsp.buf.hover, 'Hover Documentation')
    map('<leader>rn', vim.lsp.buf.rename, '[R]e[n]ame')
    map('<leader>ca', vim.lsp.buf.code_action, '[C]ode [A]ction')
  end,
})

local cmp = require 'cmp'
local luasnip = require 'luasnip'
require('luasnip.loaders.from_vscode').lazy_load()

cmp.setup {
  snippet = { expand = function(args) luasnip.lsp_expand(args.body) end },
  mapping = cmp.mapping.preset.insert {
    ['<C-n>'] = cmp.mapping.select_next_item(),
    ['<C-p>'] = cmp.mapping.select_prev_item(),
    ['<C-l>'] = cmp.mapping.confirm { select = true },
    ['<C-d>'] = cmp.mapping.scroll_docs(-4),
    ['<C-f>'] = cmp.mapping.scroll_docs(4),
    ['<C-Space>'] = cmp.mapping.complete(),
    ['<CR>'] = nil, 
    ['<Tab>'] = nil,
    ['<S-Tab>'] = nil,
  },
  sources = {
    { name = 'nvim_lsp' },
    { name = 'luasnip' },
  },
}
require("custom_mappings")
