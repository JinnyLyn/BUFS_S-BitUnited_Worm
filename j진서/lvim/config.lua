-- Read the docs: https://www.lunarvim.org/docs/configuration
-- Example configs: https://github.com/LunarVim/starter.lvim
-- Video Tutorials: https://www.youtube.com/watch?v=sFA9kX-Ud_c&list=PLhoH5vyxr6QqGu0i7tt_XoVK9v-KvZ3m6
-- Forum: https://www.reddit.com/r/lunarvim/
-- Discord: https://discord.com/invite/Xb9B4Ny

-- disable cmp Tab / S-Tab so tabout.nvim can take them
pcall(function()
  if lvim and lvim.builtin and lvim.builtin.cmp and lvim.builtin.cmp.mapping then
    lvim.builtin.cmp.mapping["<Tab>"] = nil
    lvim.builtin.cmp.mapping["<S-Tab>"] = nil
  end
end)


vim.api.nvim_create_autocmd("FileType", {
  pattern = "*",
  callback = function()
    vim.o.mouse = "a"
    vim.bo.shiftwidth = 2
    vim.bo.tabstop = 2
    vim.bo.softtabstop = 2
    vim.bo.expandtab = true
  end,
})



lvim.keys.normal_mode["H"] = ":BufferLineCyclePrev<CR>"
lvim.keys.normal_mode["L"] = ":BufferLineCycleNext<CR>"
lvim.keys.normal_mode["W"] = ":BufferKill<CR>"
vim.opt.shiftwidth = 2
vim.opt.relativenumber = true
vim.opt.tabstop = 2
vim.opt.expandtab = true
vim.opt.smartindent = true
vim.opt.autoindent = true
local function open_nvim_tree()
  --open the tree
  require("nvim-tree.api").tree.open()
end

vim.api.nvim_create_autocmd({ "VimEnter" }, { callback = open_nvim_tree} )
-- Ctrl u, Ctrl o to move end or home
vim.keymap.set("i", "<C-u>", "<Esc>I", { noremap = true, silent = true })
vim.keymap.set("i", "<C-o>", "<Esc>A", { noremap = true, silent = true })




local function tab_win_closed(winnr)
  local api = require"nvim-tree.api"
  local tabnr = vim.api.nvim_win_get_tabpage(winnr)
  local bufnr = vim.api.nvim_win_get_buf(winnr)
  local buf_info = vim.fn.getbufinfo(bufnr)[1]
  local tab_wins = vim.tbl_filter(function(w) return w~=winnr end, vim.api.nvim_tabpage_list_wins(tabnr))
  local tab_bufs = vim.tbl_map(vim.api.nvim_win_get_buf, tab_wins)
  if buf_info.name:match(".*NvimTree_%d*$") then            -- close buffer was nvim tree
    -- Close all nvim tree on :q
    if not vim.tbl_isempty(tab_bufs) then                      -- and was not the last window (not closed automatically by code below)
      api.tree.close()
    end
  else                                                      -- else closed buffer was normal buffer
    if #tab_bufs == 1 then                                    -- if there is only 1 buffer left in the tab
      local last_buf_info = vim.fn.getbufinfo(tab_bufs[1])[1]
      if last_buf_info.name:match(".*NvimTree_%d*$") then       -- and that buffer is nvim tree
        vim.schedule(function ()
          if #vim.api.nvim_list_wins() == 1 then                -- if its the last buffer in vim
            vim.cmd "quit"                                        -- then close all of vim
          else                                                  -- else there are more tabs open
            vim.api.nvim_win_close(tab_wins[1], true)             -- then close only the tab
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

-- disable cmp Tab / S-Tab so tabout.nvim can take them
pcall(function()
  if lvim and lvim.builtin and lvim.builtin.cmp and lvim.builtin.cmp.mapping then
    local cmp = require("cmp")
    local luasnip = require("luasnip")

    lvim.builtin.cmp.mapping["<Tab>"] = nil
    lvim.builtin.cmp.mapping["<S-Tab>"] = nil

    -- Add snippet navigation using Ctrl-l / Ctrl-h
    lvim.builtin.cmp.mapping["<C-l>"] = cmp.mapping(function(fallback)
      if luasnip.jumpable(1) then
        luasnip.jump(1)
      else
        fallback()
      end
    end, { "i", "s" })

    lvim.builtin.cmp.mapping["<C-h>"] = cmp.mapping(function(fallback)
      if luasnip.jumpable(-1) then
        luasnip.jump(-1)
      else
        fallback()
      end
    end, { "i", "s" })
  end
end)


lvim.plugins = {
  { "vim-test/vim-test",
    dependencies = {
      "preservim/vimux"
    },
    vim.keymap.set('n', '<leader>t', ':TestNearest<CR>'),
    vim.keymap.set('n', '<leader>T', ':TestFile<CR>'),
    vim.keymap.set('n', '<leader>a', ':TestSuite<CR>'),
    vim.keymap.set('n', '<leader>l', ':TestLast<CR>'),
    vim.keymap.set('n', '<leader>g', ':TestVisit<CR>'),
    vim.cmd("let test#strategy = 'vimux'")
  },
  { "christoomey/vim-tmux-navigator" },
  { "rafamadriz/friendly-snippets" },
  { "saadparwaiz1/cmp_luasnip" },
  { "L3MON4D3/LuaSnip" },
  { "tpope/vim-surround" },
  { "tpope/vim-repeat" },
  { "tpope/vim-commentary" },
  {
    "folke/lsp-colors.nvim",
    event = "BufRead",
  },
  { "rktjmp/lush.nvim" },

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
      ignore_beginning = false,
      tabouts = {
        { open = "'", close = "'" },
        { open = '"', close = '"' },
        { open = "`", close = "`" },
        { open = "(", close = ")" },
        { open = "\\[", close = "\\]" },
        { open = "{", close = "}" },
      },
      exclude = {},
    })
  end,
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "hrsh7th/nvim-cmp",
    },
  },
}
