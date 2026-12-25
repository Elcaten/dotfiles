local M = {}

function M.layout(directory, model, server)
  local executable = "/opt/local/bin/opencode"
  if server then
    local reply, err = rex.server(server).call("client.action", { action = "opencode_path" })
    if not reply then error(server .. ": " .. tostring(err), 0) end
    executable = assert(reply.result.path, "Missing OpenCode path on " .. server)
  end
  local command = {
    "/usr/bin/env",
    "OPENTUI_NOTIFICATION_PROTOCOL=osc777",
    executable,
    "--standalone",
  }
  if model then
    local config = assert(rex.json.encode({ model = model }))
    table.insert(command, 2, "OPENCODE_CONFIG_CONTENT=" .. config)
  end

  return rex.layout.block{
    flavor = "com.superlogical.terminal.shell",
    options = {
      cwd = directory,
      command = command,
      shell = "none",
    },
  }
end

function M.pick_model()
  return rex.ui.pick{
    title = "Choose a model",
    items = {
      { id = "openai/gpt-6.2-sol", title = "Balanced (Sol)", detail = "Recommended" },
      { id = "openai/gpt-6.1-terra", title = "Easy (Terra)" },
      { id = "openai/gpt-6-luna", title = "Easiest (Luna)" },
      { id = "openai/gpt-6.2-astra", title = "Hard (Astra)" },
    },
  }
end

rex.action{
  name = "opencode_path",
  title = "Locate OpenCode",
  run = function()
    local result, err = rex.exec({ "/bin/sh", "-c", [[
      PATH="$PATH:$HOME/.local/bin:$HOME/.opencode/bin:/opt/local/bin:/opt/homebrew/bin"
      command -v opencode
    ]] }, { timeout = 5 })
    if not result then error(err, 0) end
    local path = result.stdout:match("^(/[^\r\n]+)%s*$")
    assert(result.ok and path, "Cannot locate opencode")
    return { path = path }
  end,
}

return M
