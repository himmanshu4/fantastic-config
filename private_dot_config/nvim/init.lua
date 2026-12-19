vim.g.mapleader = " "
vim.g.maplocalleader = " "

local opt = vim.opt
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.termguicolors = true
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

vim.cmd([[colorscheme habamax]])
vim.api.nvim_set_hl(0, "Normal", { bg = "#101216", fg = "#e6e1cf" })
vim.api.nvim_set_hl(0, "NormalFloat", { bg = "#181b22" })
vim.api.nvim_set_hl(0, "CursorLine", { bg = "#171a20" })
vim.api.nvim_set_hl(0, "LineNr", { fg = "#4d5360" })
vim.api.nvim_set_hl(0, "CursorLineNr", { fg = "#f0a45d", bold = true })
vim.api.nvim_set_hl(0, "Visual", { bg = "#3b2d38" })
vim.api.nvim_set_hl(0, "FloatBorder", { fg = "#f0a45d", bg = "#181b22" })

local map = vim.keymap.set
map("n", "<leader>w", "<cmd>w<cr>", { desc = "Save" })
map("n", "<leader>q", "<cmd>q<cr>", { desc = "Quit" })
map("n", "<leader>e", vim.cmd.Ex, { desc = "File explorer" })
map("n", "<leader>h", "<C-w>h", { desc = "Focus left" })
map("n", "<leader>j", "<C-w>j", { desc = "Focus down" })
map("n", "<leader>k", "<C-w>k", { desc = "Focus up" })
map("n", "<leader>l", "<C-w>l", { desc = "Focus right" })
map("n", "<Esc>", "<cmd>nohlsearch<cr>")
map("v", "<", "<gv")
map("v", ">", ">gv")
map("n", "<C-d>", "<C-d>zz")
map("n", "<C-u>", "<C-u>zz")

vim.api.nvim_create_autocmd("TextYankPost", {
  callback = function() vim.highlight.on_yank({ higroup = "IncSearch", timeout = 150 }) end,
})

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({ "git", "clone", "--filter=blob:none", "https://github.com/folke/lazy.nvim.git", "--branch=stable", lazypath })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  { "nvim-lualine/lualine.nvim", opts = { options = { theme = "auto", globalstatus = true, component_separators = "│", section_separators = "" } } },
  { "nvim-tree/nvim-tree.lua", opts = { view = { width = 32 }, renderer = { group_empty = true }, filters = { dotfiles = false } } },
  { "nvim-treesitter/nvim-treesitter", build = ":TSUpdate", opts = { ensure_installed = { "lua", "vim", "vimdoc", "bash", "c", "cpp", "python", "javascript", "json", "markdown" }, auto_install = true, highlight = { enable = true }, indent = { enable = true } } },
  { "nvim-telescope/telescope.nvim", dependencies = { "nvim-lua/plenary.nvim" }, opts = {}, keys = {
    { "<leader>ff", "<cmd>Telescope find_files<cr>", desc = "Find files" },
    { "<leader>fg", "<cmd>Telescope live_grep<cr>", desc = "Live grep" },
    { "<leader>fb", "<cmd>Telescope buffers<cr>", desc = "Buffers" },
  } },
  { "lewis6991/gitsigns.nvim", opts = {} },
  { "folke/which-key.nvim", opts = {} },
  { "neovim/nvim-lspconfig", config = function()
      vim.diagnostic.config({ virtual_text = true, float = { border = "rounded" } })
    end },
})

map("n", "<leader>n", "<cmd>NvimTreeToggle<cr>", { desc = "Toggle tree" })
