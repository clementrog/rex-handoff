-- rex-handoff: "Handoff to Another Agent…" in Rex's command palette (⇧⌘P).
-- On the tab where Claude Code or Codex stopped (on its usage limit, say),
-- it asks which agent takes over, then opens it in a new tab in the same
-- folder, briefed on the stopped agent's last reply. With only one agent
-- installed, it hands off to it straight away.
--
-- In ~/.config/rex/init.lua, with this folder in ~/.config/rex/plugins/handoff:
--   require("plugins.handoff").setup()
-- setup{ script = "/path/to/rex-handoff" } runs another copy of the script.

local M = {}

local titles = { claude = "Claude Code", codex = "Codex", agy = "Antigravity (agy)", grok = "Grok" }

-- This file's folder, to find bin/rex-handoff beside it.
local function here()
  local source = debug and debug.getinfo and debug.getinfo(1, "S").source or ""
  return source:sub(1, 1) == "@" and source:sub(2):match("^(.*/)") or nil
end

local function notify(text)
  rex.exec({ "/usr/bin/osascript", "-e",
    'display notification "' .. text:gsub('[\\"]', "") .. '" with title "Rex handoff"' }, { timeout = 5 })
end

function M.setup(opts)
  opts = opts or {}
  local dir = here()
  local script = opts.script
    or (dir and dir .. "bin/rex-handoff")
    or (os.getenv("HOME") .. "/.config/rex/plugins/handoff/bin/rex-handoff")

  local function run(ctx, args)
    local argv = { script }
    for _, a in ipairs(args) do argv[#argv + 1] = a end
    -- REX_CLIENT: show the new tab on the app the command was run from.
    return rex.exec(argv, { timeout = 30, env = { REX_CLIENT = ctx.client_id or false } })
  end

  local function failed(r, err)
    notify("Handoff failed: " .. ((r and (r.stderr ~= "" and r.stderr or r.stdout)) or err or "?"))
  end

  rex.action{
    name = "agent_handoff",
    title = "Handoff to Another Agent…",
    category = "Agents",
    keywords = "handoff hand off limit claude codex agent switch continue",
    run = function(ctx)
      if not (ctx.session_id and ctx.block_id) then
        notify("Focus the agent's tab first")
        return
      end
      if ctx.server then
        notify("This tab runs on another Mac: run the handoff from a Rex window on that Mac")
        return
      end
      local r, err = run(ctx, { "--agents", ctx.block_id })
      if not (r and r.ok) then failed(r, err) return end
      local items = {}
      for agent in r.stdout:gmatch("[^\n]+") do
        if titles[agent] then items[#items + 1] = { id = agent, title = titles[agent] } end
      end
      if #items == 0 then failed(nil, "no agent to hand off to") return end
      local choice = items[1].id
      if #items > 1 then
        local why
        choice, why = rex.ui.pick{ title = "Hand off to", placeholder = "Agent", items = items }
        if choice == nil then
          if why ~= "unsupported" and why ~= "failed" then return end   -- Esc
          choice = items[1].id   -- an app that cannot show the list: the first one
        end
      end
      r, err = run(ctx, { "--to", tostring(choice), ctx.block_id })
      if not (r and r.ok) then failed(r, err) end
    end,
  }
end

return M
