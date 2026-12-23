-- NEXUS OS INSTALLER 2.2
-- Downloads NEXUS OS and can create an offline install/repair floppy.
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

  local parent = filesystem.path(target)
  filesystem.makeDirectory(parent)
  local file, err = io.open(target, "wb")
  if not file then error("Cannot write " .. target .. ": " .. tostring(err)) end

  local ok, readErr = pcall(function()
    while true do
      local chunk, why = response.read(4096)
      if chunk then
        local wrote, writeErr = file:write(chunk)
        if not wrote then error(writeErr or "File write failed") end
      elseif why then
        error(why)
      else
        break
      end
    end
  end)
  file:close()
  if not ok then error("Download failed: " .. tostring(readErr)) end
end

local function main()
  say("NEXUS OS 2.1")
  filesystem.makeDirectory(ROOT .. "/system")
  download("bios.lua", "/home/nexus-bios.lua")
  download("system/graphics.lua", ROOT .. "/system/graphics.lua")
  download("system/opensecurity.lua", ROOT .. "/system/opensecurity.lua")
  download("system/desktop.lua", ROOT .. "/system/desktop.lua")
  download("system/rescue.lua", ROOT .. "/system/rescue.lua")
  download("system/floppy-maker.lua", ROOT .. "/system/floppy-maker.lua")
  say("NEXUS files downloaded.")
  say("Test boot: lua /home/nexus-bios.lua")
  say("EEPROM was not changed.")

  say("Starting optional floppy setup...")
  dofile(ROOT .. "/system/floppy-maker.lua")
end

local ok, err = pcall(main)
if not ok then
  say("INSTALLATION FAILED: " .. tostring(err))
else
  say("INSTALLATION COMPLETE")
end
