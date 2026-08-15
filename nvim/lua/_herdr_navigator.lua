-- herdr 上での ctrl+h/j/k/l。
-- nvim のウィンドウ移動を試して、動けなければ herdr のペイン移動にフォールバックする。
-- (vim-tmux-navigator の herdr 版。tmux のときは素の vim-tmux-navigator に任せる)
if vim.env.HERDR_ENV ~= '1' then
  return
end

local pane = vim.env.HERDR_PANE_ID

local function navigate(wincmd, direction)
  local from = vim.api.nvim_get_current_win()
  vim.cmd('wincmd ' .. wincmd)
  if from ~= vim.api.nvim_get_current_win() or not pane then
    return
  end
  vim.system({ 'herdr', 'pane', 'focus', '--pane', pane, '--direction', direction })
end

-- plugin/ 以下は init.vim の後に読まれるので、
-- vim-tmux-navigator と fzf.vim (<C-h> = :History) を確実に上書きするため VimEnter で張る。
vim.api.nvim_create_autocmd('VimEnter', {
  group = vim.api.nvim_create_augroup('herdr_navigator', { clear = true }),
  callback = function()
    for wincmd, direction in pairs({ h = 'left', j = 'down', k = 'up', l = 'right' }) do
      vim.keymap.set('n', '<C-' .. wincmd .. '>', function()
        navigate(wincmd, direction)
      end, { silent = true, desc = 'herdr: focus ' .. direction })
    end
  end,
})
