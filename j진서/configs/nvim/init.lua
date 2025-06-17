-- Windows Neovim config (init.lua)
-- Updated for indent-blankline v3, deprecated tsserver -> ts_ls, clean setup

-- Packer 설치 확인 후 로딩
local ensure_packer = function()
  local fn = vim.fn
  local install_path = fn.stdpath('data')..'/site/pack/packer/start/packer.nvim'
  if fn.empty(fn.glob(install_path)) > 0 then
    fn.system({'git', 'clone', '--depth', '1', 'https://github.com/wbthomason/packer.nvim', install_path})
    vim.cmd [[packadd packer.nvim]]
    return true
  end
  return false
end

local packer_bootstrap = ensure_packer()

-- Plugins
require('packer').startup(function(use)
  use({
    "Kdheepak/lazygit.nvim",
    requires = {
      "nvim-lua/plenary.nvim",
    },
  })
  use {
    "zbirenbaum/copilot.lua",
    event = "InsertEnter",
    config = function()
      require("copilot").setup({})
    end
  }
  use {
    "zbirenbaum/copilot-cmp",
    after = { "copilot.lua" },
    config = function ()
      require("copilot_cmp").setup()
    end
  }
  use 'wbthomason/packer.nvim'
  use 'nvim-lua/plenary.nvim'
  use 'nvim-telescope/telescope.nvim'
  use 'nvim-treesitter/nvim-treesitter'
  use 'neovim/nvim-lspconfig'
  use 'hrsh7th/nvim-cmp'
  use 'hrsh7th/cmp-nvim-lsp'
  use 'L3MON4D3/LuaSnip'
  use 'rafamadriz/friendly-snippets'
  use 'folke/tokyonight.nvim'
  use {'lukas-reineke/indent-blankline.nvim', main = "ibl"} -- v3 방식
  use 'williamboman/mason.nvim'
  use 'williamboman/mason-lspconfig.nvim'
  use {"windwp/nvim-autopairs",
    config = function()
      require("nvim-autopairs").setup{}
    end
  }
  use({
    "kylechui/nvim-surround",
    config = function()
      require("nvim-surround").setup({
      -- 설정 옵션
      })
    end
  })
  -- packer 설정 (plugins.lua 또는 init.lua 안)
use {
  'nvim-tree/nvim-tree.lua',
  requires = {
    'nvim-tree/nvim-web-devicons', -- optional, for file icons
  },
  config = function()
    require('nvim-tree').setup {
      -- 여기에 원하는 옵션들 추가 가능
    }

    -- 네오빔 시작 시 자동으로 트리 열기
    vim.api.nvim_create_autocmd('VimEnter', {
      callback = function()
        require('nvim-tree.api').tree.open()
      end
    })
  end
}
  use { "akinsho/bufferline.nvim", tag = "*" }
  use "kyazdani42/nvim-web-devicons"
  use "tpope/vim-repeat"
  use {
    'lewis6991/gitsigns.nvim',
    config = function()
      require('gitsigns').setup()
    end
  }


  if packer_bootstrap then
    require('packer').sync()
  end
end)

-- 기본 설정
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true
vim.opt.termguicolors = true
vim.opt.clipboard = 'unnamedplus'
-- home/end 기능 단축키
vim.keymap.set("i", "<C-u>", "<Esc>I", { noremap = true, silent = true })
vim.keymap.set("i", "<C-o>", "<Esc>A", { noremap = true, silent = true })
-- 버퍼 탭 관련 단축키
vim.keymap.set("n", "H", ":BufferLineCyclePrev<CR>", { noremap = true, silent = true })
vim.keymap.set("n", "L", ":BufferLineCycleNext<CR>", { noremap = true, silent = true })
vim.keymap.set("n", "W", ":bdelete<CR>", { noremap = true, silent = true }) -- BufferKill 대체
-- 윈도우 간 이동 단축키
vim.keymap.set("n", "<C-h>", "<C-w>h", { noremap = true, silent = true })
vim.keymap.set("n", "<C-l>", "<C-w>l", { noremap = true, silent = true })

-- Colorscheme
if not packer_bootstrap then
  vim.cmd[[colorscheme tokyonight]]
end

-- LSP 설정
require("mason").setup()
require("mason-lspconfig").setup {
  ensure_installed = { "lua_ls", "ts_ls", "pyright", "bashls", "clangd", "cssls", "html", "jsonls", "rust_analyzer" }
}

local lspconfig = require("lspconfig")
local capabilities = require('cmp_nvim_lsp').default_capabilities()

lspconfig.lua_ls.setup { capabilities = capabilities }
lspconfig.ts_ls.setup { capabilities = capabilities }
lspconfig.pyright.setup { capabilities = capabilities }

-- cmp 설정
local cmp = require'cmp'
cmp.setup({
  snippet = {
    expand = function(args)
      require('luasnip').lsp_expand(args.body)
    end,
  },
  mapping = cmp.mapping.preset.insert({
    ['<C-Space>'] = cmp.mapping.complete(),
    ['<CR>'] = cmp.mapping.confirm({ select = false }),
    ['<Tab>'] = cmp.mapping.select_next_item(),
    ['<S-Tab>'] = cmp.mapping.select_prev_item(),
  }),
  sources = cmp.config.sources({
    { name = 'copilot' },
    { name = 'nvim_lsp' },
    { name = 'luasnip' },
  })
})

-- indent-blankline v3 설정
require("ibl").setup {
  indent = {
    char = "│",
  },
  exclude = {
    buftypes = { "terminal" },
  },
}

-- Telescope 설정
require('telescope').setup {}

-- Treesitter 설정
require'nvim-treesitter.configs'.setup {
  highlight = {
    enable = true,
  },
  indent = {
    enable = true
  }
}

-- ─── 윈도우 닫힘 시 자동 종료 로직 ───
local function tab_win_closed(winnr)
  local api = require("nvim-tree.api")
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
            vim.cmd("quit")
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
    vim.schedule_wrap(tab_win_closed(winnr))
  end,
  nested = true,
})
