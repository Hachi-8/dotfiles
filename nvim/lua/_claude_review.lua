-- 選択範囲にコメントを付けて、herdr 経由で Claude のペインへ送る

local function herdr_json(args)
  local ok, res = pcall(vim.json.decode, vim.system(vim.list_extend({ "herdr" }, args)):wait().stdout or "")
  return ok and res.result or nil
end

-- claudecode.nvim に /ide で繋いでいる Claude の pid
local function ide_pids()
  local ok, cc = pcall(require, "claudecode")
  local port = ok and cc.state.port
  if not port then return {} end
  local out = vim.system({ "lsof", "-nP", "-iTCP@127.0.0.1:" .. port, "-sTCP:ESTABLISHED", "-Fp" }):wait().stdout or ""
  local pids, me = {}, vim.fn.getpid()
  for pid in out:gmatch("p(%d+)") do
    if tonumber(pid) ~= me then pids[tonumber(pid)] = true end
  end
  return pids
end

-- 送り先を選ぶ。/ide で繋いだ Claude のペインがあればそれだけ、無ければ Claude 全部が候補
local function pick_pane(on_pick)
  local res = herdr_json({ "pane", "list" })
  if not res then
    return vim.notify("herdr pane list を読めなかった", vim.log.levels.ERROR)
  end
  local panes = vim.tbl_filter(function(p) return p.agent == "claude" end, res.panes)
  local pids = ide_pids()
  local connected = vim.tbl_filter(function(p)
    local info = herdr_json({ "pane", "process-info", "--pane", p.pane_id })
    for _, proc in ipairs(info and info.process_info.foreground_processes or {}) do
      if pids[proc.pid] then return true end
    end
    return false
  end, next(pids) and panes or {})
  if #connected == 1 then
    vim.g.claude_review_pane = connected[1].pane_id
    vim.notify("送り先: " .. (connected[1].terminal_title_stripped or connected[1].pane_id))
    if on_pick then on_pick() end
    return
  end
  if #connected > 1 then panes = connected end
  vim.ui.select(panes, {
    prompt = "送り先の Claude",
    format_item = function(p) return (p.terminal_title_stripped or "?") .. "  (" .. p.pane_id .. ")" end,
  }, function(p)
    if not p then return end
    vim.g.claude_review_pane = p.pane_id
    if on_pick then on_pick() end
  end)
end

-- 送り先の応答が終わったら(作業中→待機/確認待ち)知らせる
local function watch_reply(pane)
  local timer, started, ticks = vim.uv.new_timer(), false, 0
  timer:start(1500, 1500, function()
    ticks = ticks + 1
    vim.system({ "herdr", "pane", "get", pane }, {}, function(r)
      local ok, res = pcall(vim.json.decode, r.stdout or "")
      local st = ok and res.result.pane.agent_status or "unknown"
      if st == "working" then started = true end
      local done = started and (st == "idle" or st == "blocked")
      -- 作業中にならないまま1分経ったら諦める
      if done or (not started and ticks > 40) then
        timer:stop()
        timer:close()
        if done then
          vim.schedule(function()
            vim.notify(st == "blocked" and "Claude が確認を待っています" or "Claude が返事しました")
          end)
        end
      end
    end)
  end)
end

local function send_review()
  local s, e = vim.fn.line("v"), vim.fn.line(".")
  if s > e then s, e = e, s end
  local loc = ("%s:%d-%d"):format(vim.fn.expand("%:."), s, e)
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "nx", false)
  local function ask()
    local pane = vim.g.claude_review_pane
    vim.ui.input({ prompt = loc .. " > " }, function(msg)
      if not msg or msg == "" then return end
      vim.system({ "herdr", "pane", "send-text", pane, "[ペアレビュー] " .. loc .. " について: " .. msg }):wait()
      vim.system({ "herdr", "pane", "send-keys", pane, "enter" })
      watch_reply(pane)
    end)
  end
  if vim.g.claude_review_pane then ask() else pick_pane(ask) end
end

vim.keymap.set("x", "<leader>;", send_review)
vim.api.nvim_create_user_command("ClaudeReviewPane", function() pick_pane() end, {})
