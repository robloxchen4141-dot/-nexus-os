-- NEXUS OS INSTALLER 2.0
-- Downloads the tested NEXUS system files into /home/nexus-os.
-- Run from OpenOS: lua /home/installer.lua

local component = require("component")
local filesystem = require("filesystem")

local BASE = "https://raw.githubusercontent.com/robloxchen4141-dot/-nexus-os/nexus-rebuild-2026-12-23/"
local ROOT = "/home/nexus-os"

local function say(value)
  print("[NEXUS INSTALLER] " .. tostring(value))
end

local function download(remote, target)
  local internet = component.internet
  if not internet then error("Internet card component not found") end
  say("Downloading " .. remote)
  local response, reason = internet.request(BASE .. remote)
  if not response then error("Request failed: " .. tostring(reason)) end

  local file, err = io.open(target, "wb")
  if not file then error("Cannot write " .. target .. ": " .. tostring(err)) end

  local ok, readErr = pcall(function()
    while true do
      local chunk, why = response.read(4096)
      if chunk then
        file:write(chunk)
      elseif why then
        error(why)
      else
        break
      end
    end
  end)
  file:close()
  if not ok then error("Download read failed: " .. tostring(readErr)) end
end

local function main()
  say("NEXUS OS 2.0")
  filesystem.makeDirectory(ROOT .. "/system")
  download("bios.lua", "/home/nexus-bios.lua")
  download("system/graphics.lua", ROOT .. "/system/graphics.lua")
  download("system/desktop.lua", ROOT .. "/system/desktop.lua")
  say("Installation files downloaded.")
  say("Start the test boot with: lua /home/nexus-bios.lua")
  say("No EEPROM contents were changed.")
end

local ok, err = pcall(main)
if not ok then
  say("INSTALLATION FAILED: " .. tostring(err))
else
  say("INSTALLATION COMPLETE")
end
