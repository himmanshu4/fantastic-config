vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- ========================================================================== --
--                                1. SETTINGS                                 --
-- ========================================================================== --
local opt = vim.opt
opt.shada = "!,'100,<50,s10,h"
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.termguicolors = true
opt.background = "dark"
opt.signcolumn = "yes"
opt.wrap = false
opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.smartindent = true
opt.ignorecase = true
opt.smartcase = true
opt.splitright = true
opt.splitbelow = true
opt.mouse = "a"
opt.clipboard = "unnamedplus"
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.undofile = true
opt.updatetime = 250
opt.timeoutlen = 400
opt.statusline = "%f %m%r %=%{&expandtab?'spaces':'tabs'}:%{&shiftwidth}  tab:%{&tabstop}  %l:%c "

-- ========================================================================== --
--                                2. AUTOCMDS                                 --
-- ========================================================================== --
local restore_cursor = vim.api.nvim_create_augroup("restore_cursor", { clear = true })
vim.api.nvim_create_autocmd("BufReadPost", {
  group = restore_cursor,
  callback = function(args)
    if vim.bo[args.buf].buftype ~= "" then
      return
    end
    local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
    local line_count = vim.api.nvim_buf_line_count(args.buf)
    if mark[1] > 0 and mark[1] <= line_count then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

vim.api.nvim_create_autocmd("TextYankPost", {
  callback = function()
    vim.highlight.on_yank({ higroup = "IncSearch", timeout = 150 })
  end,
})

-- ========================================================================== --
--                                3. PLUGINS                                  --
-- ========================================================================== --
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  -- UI: TokyoNight Theme
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      require("tokyonight").setup({
        on_colors = function(colors)
          colors.comment = "#ff79c6"
        end,
        on_highlights = function(highlights)
          highlights.LineNr = { fg = "#7aa2f7" }
          highlights.CursorLineNr = { fg = "#ff9e64", bold = true }
        end,
      })
      vim.cmd([[colorscheme tokyonight]])
    end,
  },

  -- Git
  {
    "lewis6991/gitsigns.nvim",
    config = function()
      local gs = require("gitsigns")
      gs.setup({
        signs = {
          add = { text = "+" },
          change = { text = "~" },
          delete = { text = "_" },
          topdelete = { text = "‾" },
          changedelete = { text = "~" },
        },
        current_line_blame = true,
      })
      vim.keymap.set("n", "]c", gs.next_hunk, { desc = "Next hunk" })
      vim.keymap.set("n", "[c", gs.prev_hunk, { desc = "Prev hunk" })
      vim.keymap.set("n", "<leader>hs", gs.stage_hunk, { desc = "Stage hunk" })
      vim.keymap.set("n", "<leader>hr", gs.reset_hunk, { desc = "Reset hunk" })
      vim.keymap.set("n", "<leader>hp", gs.preview_hunk, { desc = "Preview hunk" })
      vim.keymap.set("n", "<leader>hb", gs.blame_line, { desc = "Blame line" })
    end,
  },
  {
    "tpope/vim-fugitive",
    keys = {
      { "<leader>gs", "<cmd>Git<cr>", desc = "Git Status" },
    },
  },

  -- Keybinding hints
  { "folke/which-key.nvim", opts = {} },

  -- Syntax Highlighting: Treesitter
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    config = function()
      local ok, configs = pcall(require, "nvim-treesitter.configs")
      if ok then
        configs.setup({
          ensure_installed = { "c", "cpp", "python", "lua", "vim", "vimdoc", "bash" },
          auto_install = true,
          highlight = { enable = true },
          indent = { enable = true },
        })
      end
    end,
  },

  -- LSP Architecture
  { "williamboman/mason.nvim", config = true },
  { "williamboman/mason-lspconfig.nvim" },
  { "neovim/nvim-lspconfig" },

  -- Autocompletion Engine
  {
    "hrsh7th/nvim-cmp",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "L3MON4D3/LuaSnip",
      "saadparwaiz1/cmp_luasnip",
    },
    config = function()
      local cmp = require("cmp")
      local luasnip = require("luasnip")
      cmp.setup({
        snippet = {
          expand = function(args) luasnip.lsp_expand(args.body) end,
        },
        mapping = cmp.mapping.preset.insert({
          ["<CR>"] = cmp.mapping.confirm({ select = true }),
          ["<Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then cmp.select_next_item()
            elseif luasnip.expand_or_jumpable() then luasnip.expand_or_jump()
            else fallback() end
          end, { "i", "s" }),
          ["<S-Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then cmp.select_prev_item()
            elseif luasnip.jumpable(-1) then luasnip.jump(-1)
            else fallback() end
          end, { "i", "s" }),
        }),
        sources = {
          { name = "nvim_lsp" },
          { name = "buffer" },
        },
      })
    end,
  },
}, {
  ui = { border = "rounded" },
})

-- ========================================================================== --
--                                4. LSP SETUP                                --
-- ========================================================================== --
vim.diagnostic.config({ virtual_text = true, float = { border = "rounded" } })

local ok_cmp_lsp, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
local capabilities = ok_cmp_lsp and cmp_nvim_lsp.default_capabilities()
  or vim.lsp.protocol.make_client_capabilities()

local ok_mason_lsp, mason_lsp = pcall(require, "mason-lspconfig")
if ok_mason_lsp then
  mason_lsp.setup({
    ensure_installed = { "pyright", "clangd", "lua_ls" },
    handlers = {
      function(server_name)
        if vim.lsp.config then
          vim.lsp.config(server_name, { capabilities = capabilities })
        else
          require("lspconfig")[server_name].setup({ capabilities = capabilities })
        end
      end,
    },
  })
end

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(event)
    local map = function(keys, func, desc)
      vim.keymap.set("n", keys, func, { buffer = event.buf, desc = desc })
    end
    map("gd", vim.lsp.buf.definition, "Go to Definition")
    map("<leader>k", vim.diagnostic.open_float, "Diagnostics")
    map("K", vim.lsp.buf.hover, "Hover Documentation")
    map("<leader>rn", vim.lsp.buf.rename, "Rename Variable")
    map("<leader>ca", vim.lsp.buf.code_action, "Code Action")
  end,
})

-- Rounded borders for native floating previews (e.g., LSP Hover)
local _orig_open_floating_preview = vim.lsp.util.open_floating_preview
function vim.lsp.util.open_floating_preview(contents, syntax, opts, ...)
  opts = opts or {}
  opts.border = opts.border or "rounded"
  return _orig_open_floating_preview(contents, syntax, opts, ...)
end

-- ========================================================================== --
--                                5. KEYMAPS                                  --
-- ========================================================================== --
local map = vim.keymap.set

map("i", "jk", "<ESC>", { desc = "Exit insert mode" })
map("i", "ii", "<ESC>", { desc = "Exit insert mode" })
map("n", "<leader>w", "<cmd>w<CR>", { desc = "Save file" })
map("n", "<leader>q", "<cmd>q<CR>", { desc = "Quit" })
map("n", "<leader>nh", "<cmd>nohl<CR>", { desc = "Clear search highlights" })
map("n", "<Esc>", "<cmd>nohlsearch<CR>")

-- Window navigation
map("n", "<C-h>", "<C-w>h", { desc = "Navigate Left" })
map("n", "<C-j>", "<C-w>j", { desc = "Navigate Down" })
map("n", "<C-k>", "<C-w>k", { desc = "Navigate Up" })
map("n", "<C-l>", "<C-w>l", { desc = "Navigate Right" })

-- Center scroll & keep visual indent selection
map("n", "<C-d>", "<C-d>zz")
map("n", "<C-u>", "<C-u>zz")
map("v", "<", "<gv")
map("v", ">", ">gv")

-- Black-hole delete so d/x don't overwrite clipboard/yank register
map({ "n", "v" }, "d", '"_d', { silent = true })
map({ "n", "v" }, "dd", '"_dd', { silent = true })
map({ "n", "v" }, "D", '"_D', { silent = true })
map({ "n", "v" }, "x", '"_x', { silent = true })

-- Enclosing scope printer (<leader>cs)
local function treesitter_scope()
  local ok, node = pcall(vim.treesitter.get_node)
  if not ok or not node then
    return ""
  end
  local scope_types = {
    class_definition = true,
    class_declaration = true,
    class_specifier = true,
    struct_specifier = true,
    namespace_definition = true,
    function_definition = true,
    function_declaration = true,
    method_definition = true,
  }
  local function node_name(scope)
    local name = scope:field("name")[1]
    if name then
      return vim.treesitter.get_node_text(name, 0)
    end
    local declarator = scope:field("declarator")[1]
    local found
    local function find_identifier(candidate)
      local node_type = candidate:type()
      if node_type == "identifier" or node_type == "field_identifier" then
        found = vim.treesitter.get_node_text(candidate, 0)
      end
      for child in candidate:iter_children() do
        find_identifier(child)
      end
    end
    if declarator then
      find_identifier(declarator)
    end
    return found
  end
  local parts = {}
  while node do
    if scope_types[node:type()] then
      local name = node_name(node)
      if name and name ~= "" then
        table.insert(parts, 1, name)
      end
    end
    node = node:parent()
  end
  return table.concat(parts, ":")
end

local function python_scope()
  if vim.bo.filetype ~= "python" then
    return ""
  end
  local cursor_line = vim.api.nvim_win_get_cursor(0)[1]
  local max_indent = math.huge
  local parts = {}
  for line_number = cursor_line, 1, -1 do
    local line = vim.api.nvim_buf_get_lines(0, line_number - 1, line_number, false)[1]
    local name = line:match("^%s*class%s+([%w_]+)")
      or line:match("^%s*async%s+def%s+([%w_]+)")
      or line:match("^%s*def%s+([%w_]+)")
    if name then
      local indent = vim.fn.indent(line_number)
      if indent < max_indent then
        table.insert(parts, 1, name)
        max_indent = indent
      end
    end
  end
  return table.concat(parts, ":")
end

map("n", "<leader>cs", function()
  local location = treesitter_scope()
  if location == "" then
    location = python_scope()
  end
  vim.notify(location ~= "" and location or "No enclosing symbol")
end, { desc = "Print current scope" })
