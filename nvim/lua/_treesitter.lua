-- nvim-treesitter main ブランチ: configs モジュールは廃止。パーサ管理のみで、highlight は Neovim 本体の機能を使う
require('nvim-treesitter').install({ 'stable', 'unstable' })

local function start(buf)
  -- パーサが無い filetype ではエラーになるので握りつぶす
  pcall(vim.treesitter.start, buf)
end

vim.api.nvim_create_autocmd('FileType', {
  callback = function(args) start(args.buf) end,
})
-- hook_post_source は VimEnter で走るため、起動時に開いたバッファには FileType が発火済み
for _, buf in ipairs(vim.api.nvim_list_bufs()) do
  if vim.api.nvim_buf_is_loaded(buf) then start(buf) end
end

vim.treesitter.language.register('tsx', 'typescript')
