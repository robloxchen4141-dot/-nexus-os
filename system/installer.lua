
local component = require("component")
local internet = require("internet")
local fs = require("filesystem")

local BASE = "https://raw.githubusercontent.com/robloxchen4141-dot/nexus-os/main/"

local files = {
  "system/desktop.lua"
}

print("================================")
print("       NEXUS OS INSTALLER")
print("          VERSION 1.0")
print("================================")

local function download(path)
  print("Downloading: " .. path)

  local response, reason = internet.request(BASE .. path)

  if not response then
    print("ERROR: " .. tostring(reason))
    return false
  end

  local data = ""

  while true do
    local chunk = response()
    if not chunk then break end
    data = data .. chunk
  end

  if #data == 0 then
    print("ERROR: Empty download")
    return false
  end

  local folder = fs.path(path)
  fs.makeDirectory("/nexus/" .. folder)

  local file = io.open("/nexus/" .. path, "wb")

  if not file then
    print("ERROR: Cannot write file")
    return false
  end

  file:write(data)
  file:close()

  print("OK: " .. path)
  return true
end

print("Starting installation...")

for _, path in ipairs(files) do
  if not download(path) then
    print("INSTALLATION FAILED")
    return
  end
end

print("================================")
print("NEXUS OS INSTALLED SUCCESSFULLY")
print("================================")
print("Start with:")
print("lua /nexus/system/desktop.lua")
