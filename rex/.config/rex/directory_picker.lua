local function list_paths(directory)
  local home = assert(os.getenv("HOME"), "HOME is not set")
  directory = directory or home .. "/src"
  local listing, err = rex.exec({
    "/usr/bin/find", "-L", directory,
    "-mindepth", "1", "-maxdepth", "1",
    "-type", "d", "-print0",
  }, { timeout = 5 })
  if not listing then error(err, 0) end
  if not listing.ok then error(listing.stderr, 0) end
  return { home = home, directory = directory, paths = listing.stdout }
end

-- Run on the selected server, even before it has a session.
rex.action{
  name = "project_directories",
  title = "List Project Directories",
  args = { directory = "string?" },
  run = function(_, args)
    return list_paths(args.directory)
  end,
}

local function listing_for(server, directory)
  if not server then return list_paths(directory) end
  local reply, err = rex.server(server).call("client.action", {
    action = "project_directories",
    args = directory and { directory = directory } or nil,
  })
  if not reply then error(server .. ": " .. tostring(err), 0) end
  return reply.result
end

return function(server)
  local directory
  while true do
    local listing = listing_for(server, directory)
    directory = listing.directory
    local home = listing.home
    local folders = {}
    for path in listing.paths:gmatch("([^%z]+)%z") do
      folders[#folders + 1] = path
    end
    table.sort(folders)

    local items = {
      {
        id = "select",
        title = "Open session here",
        subtitle = directory,
        icon = "terminal",
      },
      {
        id = "parent",
        title = "Parent directory",
        icon = "folder",
      },
    }

    for _, path in ipairs(folders) do
      if #items >= 2000 then break end
      items[#items + 1] = {
        id = path,
        title = path:match("([^/]+)$"),
        icon = "folder",
      }
    end

    local choice = rex.ui.pick{
      title = server and (server .. ": " .. directory) or directory,
      placeholder = "Filter folders or enter a path",
      items = items,
      allow_other = true,
    }

    if choice == nil then return end

    if choice == "select" then
      return directory
    elseif choice == "parent" then
      directory = directory:match("^(.*)/[^/]+/?$") or "/"
      if directory == "" then directory = "/" end
    elseif type(choice) == "string" then
      directory = choice
    else
      local path = choice.text
      if path == "~" then
        directory = home
      elseif path:sub(1, 2) == "~/" then
        directory = home .. path:sub(2)
      elseif path:sub(1, 1) == "/" then
        directory = path
      elseif path ~= "" then
        directory = directory .. "/" .. path
      end
    end
  end
end
