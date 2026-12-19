local map = vim.api.nvim_set_keymap
-- 接続先(vim.g.dbs)は PC ごとに違うので ~/.config/nvim/local.lua で設定する
map('n', '<leader><C-d>', ':DBUIToggle<CR>', { noremap = true, silent = true })
