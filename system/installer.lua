
local component = require("component")

local BASE = "https://raw.githubusercontent.com/robloxchen4141-dot/-nexus-os/main/"

local function download(remote, target)
  print("Downloading: " .. remote)

  local response, reason = component.internet.request(BASE .. remote)

  if not response then
    error("Download failed: " .. tostring(reason))
  end

  local file, err = io.open(target, "wb")
  if not file then
    error("File error: " .. tostring(err))
  end

  while true do
    local chunk, readError = response.read(4096)

    if not chunk then
      if readError then
        file:close()
        error("Read error: " .. tostring(readError))
      end
      break
    end

    file:write(chunk)
  end

  file:close()
end

print("========================================")
print("NEXUS OS INSTALLER")
print("VERSION 2.0")
print("========================================")

os.execute("mkdir -p /home/system")

download("system/desktopV2.lua", "/home/system/desktopV2.lua")

print("========================================")
print("NEXUS OS INSTALLATION COMPLETE!")
print("========================================")
