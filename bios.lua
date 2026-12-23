-- NEXUS BIOS 2.0
-- Filesystem boot manager for OpenOS.
-- This file does not flash or modify the EEPROM.

local component = require("component")
local event = require("event")
local computer = require("computer")
local filesystem = require("filesystem")

local gpu = component.gpu
if not gpu then error("NEXUS BIOS: GPU not found") end

local W, H = gpu.getResolution()
local C = {
  bg = 0x07111F, panel = 0x10243A, cyan = 0x00D7FF,
  white = 0xEAF6FF, muted = 0x8AA7BD, green = 0x42D392,
  red = 0xFF657A, yellow = 0xFFD166
}

local function center(y, value, color)
  value = tostring(value)
  gpu.setForeground(color or C.white)
  gpu.setBackground(C.bg)
  gpu.set(math.max(1, math.floor((W - #value) / 2) + 1), y, value)
end

local function clear()
  gpu.setBackground(C.bg)
  gpu.setForeground(C.white)
  gpu.fill(1, 1, W, H, " ")
  gpu.setBackground(C.panel)
  gpu.fill(1, 1, W, 3, " ")
  gpu.setForeground(C.cyan)
  gpu.set(2, 2, "NEXUS BIOS 2.0")
  gpu.setForeground(C.muted)
  gpu.set(math.max(1, W - 17), 2, "BOOT MANAGER")
end

local function waitKey()
  while true do
    local _, _, _, key = event.pull("key_down")
    if key then return key end
  end
end

local function status(label, ok)
  center(7, (ok and "[ OK ] " or "[FAIL] ") .. label, ok and C.green or C.red)
end

local function boot()
  clear()
  center(5, "POWER ON SELF TEST", C.cyan)
  status("GPU COMPONENT", component.isAvailable("gpu"))
  status("SCREEN COMPONENT", component.isAvailable("screen"))
  status("FILESYSTEM COMPONENT", component.isAvailable("filesystem"))
  local desktop = "/home/nexus-os/system/desktop.lua"
  local graphics = "/home/nexus-os/system/graphics.lua"
  local ok = filesystem.exists(desktop) and filesystem.exists(graphics)
  status("NEXUS SYSTEM FILES", ok)
  if not ok then
    center(H - 3, "SYSTEM FILES MISSING - RUN INSTALLER", C.yellow)
    center(H - 1, "PRESS ENTER TO REBOOT", C.muted)
    waitKey()
    computer.shutdown(true)
    return
  end
  center(H - 2, "STARTING NEXUS OS...", C.cyan)
  os.sleep(1)
  local success, err = pcall(dofile, desktop)
  if not success then
    clear()
    center(6, "BOOT ERROR", C.red)
    center(8, tostring(err):sub(1, math.max(1, W - 4)), C.white)
    center(H - 2, "PRESS ENTER TO REBOOT", C.muted)
    waitKey()
    computer.shutdown(true)
  end
end

boot()
