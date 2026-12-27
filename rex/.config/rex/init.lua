local pick_directory = require("directory_picker")
local opencode = require("opencode")
local session_models = require("session_models")

local function pick_server()
  local servers = rex.servers()
  if #servers == 0 then return false end
  table.sort(servers)
  local items = { { id = "local", title = "Local" } }
  for i, label in ipairs(servers) do
    items[#items + 1] = { id = tostring(i), title = label }
  end
  local choice = rex.ui.pick{ title = "Choose a server", items = items }
  if choice == "local" then return false end
  if choice then return servers[tonumber(choice)] end
end

local function call_local(method, args)
  local result, err = rex.exec({
    "/bin/sh", "-c", [[
      bundled='/Applications/Rex.app/Contents/Helpers/Rex Server.rex/Contents/MacOS'
      PATH="$PATH:$HOME/.local/bin:/opt/local/bin:/opt/homebrew/bin:/usr/local/bin:$bundled"
      exec rex api call "$@"
    ]], "rex", method, assert(rex.json.encode(args)),
  }, { timeout = 10, env = { REX_SERVER = false, REX_BLOCK = false } })
  if not result then return nil, err end
  if not result.ok then return nil, result.stderr end
  return rex.json.decode(result.stdout)
end

local function create_session(ctx, server, options)
  if server then return rex.server(server).call("session.create", options) end
  if not ctx.server then return rex.call("session.create", options) end

  -- rex.call follows the focused remote session.
  return call_local("session.create", options)
end

local function select_remote_session(ctx, server, session)
  if not ctx.client_id then return nil, "The launcher did not receive a Rex client ID" end
  -- Inspect the app's local connection even when a remote session has focus.
  local origin, err = call_local("client.inspect", { client_id = ctx.client_id })
  if not origin then return nil, "Could not identify the Rex app: " .. tostring(err) end
  local app = origin.client and origin.client.info
  if not app or app.kind ~= "app" or not app.label or app.label == "" then
    return nil, "The initiating Rex app did not report a client label"
  end

  local host = rex.server(server)
  local listing, list_err = host.call("client.list", { kinds = { "app" } })
  if not listing then return nil, "Could not list clients on " .. server .. ": " .. tostring(list_err) end
  local client_id
  for _, client in ipairs(listing.clients or {}) do
    local info = client.info
    if client.connection_state ~= "lost" and info and info.kind == "app"
      and info.label == app.label and info.platform == app.platform
      and info.name == app.name and info.version == app.version then
      if client_id then return nil, "More than one Rex app matched on " .. server end
      client_id = client.client_id
    end
  end
  if not client_id then return nil, "No connected Rex app matched " .. app.label .. " on " .. server end

  -- The app has a separate connection to each server. Ask through the target host.
  local window = session.initial_windows and session.initial_windows[1]
  return host.call("client.perform", {
    client_id = client_id,
    action = "session.select",
    args = { session_id = session.session_id, window_id = window and window.window_id },
    timeout_ms = 4000,
  })
end

-- Restart only bare foreground commands. Fish handles the `y` wrapper.
for _, program in ipairs({ "lazygit", "yazi" }) do
  rex.set("resume.trust." .. program, {
    command = { program },
    detect = true,
  })
end

rex.action{
  name = "new_project_session",
  title = "New Session in Directory…",

  run = function(ctx)
    local server = pick_server()
    if server == nil then return end

    local directory = pick_directory(server)
    if not directory then return end

    local model = opencode.pick_model()
    if model == nil then return end

    session_models.prepare()

    local normalized_directory = directory:gsub("/+$", "")
    local session_label = normalized_directory:match("([^/]+)$") or "/"
    local session, err = create_session(ctx, server, {
      label = session_label,
      initial_windows = {
        { layout = opencode.layout(directory, model, server) },
      },
    })

    if not session then error(err, 0) end

    session_models.save(session.session_id, model)

    if not server and not ctx.server then
      rex.client.queue("session.select", { session_id = session.session_id })
      return
    end
    local detail = "Open it from that host in the Rex sidebar"
    local subtitle
    if server then
      local ok, selected, select_err = pcall(select_remote_session, ctx, server, session)
      if ok and selected then return end
      local reason = tostring(ok and select_err or selected):gsub("^.-%.lua:%d+:%s*", "")
      detail = reason
      subtitle = "Auto-open failed. Open the session from the Rex sidebar."
    end

    rex.ui.pick{
      title = "Created " .. session_label .. " on " .. (server or "Local"),
      items = {
        { id = "done", title = detail, subtitle = subtitle },
      },
    }
  end,
}

rex.action{
  name = "new_opencode_tab",
  title = "New OpenCode Tab",

  run = function(ctx)
    local directory
    if ctx.block_id then
      local terminal = rex.block.call("com.superlogical.terminal", "process", {
        block_id = ctx.block_id,
      })
      directory = terminal and terminal.foreground and terminal.foreground.cwd
    end

    local window, err = rex.session.new_window{
      layout = opencode.layout(directory, session_models.load(ctx.session_id), ctx.server),
    }
    if not window then error(err, 0) end

    if ctx.client_id and (ctx.origin == "key" or ctx.origin == "palette") then
      -- Give the app time to receive the new tab before selecting it.
      rex.exec({ "/bin/sleep", "0.1" }, { timeout = 1 })
      rex.client.queue("session.select", {
        session_id = ctx.session_id,
        window_id = window.window_id,
      })
    end
    return window
  end,
}

rex.bind("cmd+n", "new_project_session")
rex.bind("cmd+t", "new_opencode_tab")
