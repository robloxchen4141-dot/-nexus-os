
-- NEXUS BIOS 1.3
-- FACILITY EDITION
-- SECURITY EDITION

local component = require("component")
local computer = require("computer")
local event = require("event")
local filesystem = require("filesystem")

local gpu = component.gpu
local w, h = gpu.getResolution()

local OWNER = "CoolmanTim2012"
local ANTI_JAILBREAK = true

local C = {
  bg = 0x101722,
  panel = 0x192536,
  blue = 0x00BFFF,
  white = 0xFFFFFF,
  gray = 0x91A4B8,
  green = 0x36D399,
  red = 0xFF5555
}

local function center(y, value, color)
  gpu.setForeground(color or C.white)
  gpu.set(math.max(1, math.floor((w - #value) / 2)), y, value)
end

local function clear()
  gpu.setBackground(C.bg)
  gpu.setForeground(C.white)
  gpu.fill(1, 1, w, h, " ")
end

local function waitKey()
  while true do
    local _, _, _, key = event.pull("key_down")
    if key then return key end
  end
end

local function screen(title)
  clear()
  center(2, "NEXUS BIOS 1.3", C.blue)
  center(3, title, C.white)
  gpu.setForeground(C.gray)
  gpu.set(3, h - 1, "NEXUS SECURITY SYSTEM")
end

local function security()
  screen("SECURITY STATUS")

  center(6, "OWNER: " .. OWNER, C.green)

  center(9, "ANTI-JAILBREAK: " ..
    (ANTI_JAILBREAK and "ACTIVE" or "DISABLED"),
    ANTI_JAILBREAK and C.green or C.red)

  center(12, "PRESS ENTER TO RETURN", C.gray)
  waitKey()
end

local function ownerMenu()
  while true do
    screen("OWNER CONTROL")

    center(6, "AUTHORIZED OWNER", C.green)
    center(8, "1 - Toggle Anti-Jailbreak", C.white)
    center(10, "2 - Security Status", C.white)
    center(12, "3 - Return", C.gray)

    local key = waitKey()

    if key == 2 then
      ANTI_JAILBREAK = not ANTI_JAILBREAK
    elseif key == 3 then
      security()
    elseif key == 4 then
      return
    end
  end
end

local function hardwareCheck()
  screen("HARDWARE CHECK")

  local checks = {
    {"GPU", component.isAvailable("gpu")},
    {"SCREEN", component.isAvailable("screen")},
    {"EEPROM", component.isAvailable("eeprom")},
    {"FILESYSTEM", component.isAvailable("filesystem")}
  }

  local y = 6

  for _, check in ipairs(checks) do
    center(y, check[1] .. ": " ..
      (check[2] and "OK" or "ERROR"),
      check[2] and C.green or C.red)
    y = y + 2
  end

  center(h - 3, "PRESS ENTER", C.gray)
  waitKey()
end

local function mainMenu()
  while true do
    screen("FACILITY EDITION")

    center(6, "1 - START NEXUS OS", C.blue)
    center(8, "2 - HARDWARE CHECK", C.white)
    center(10, "3 - SECURITY STATUS", C.white)
    center(12, "4 - OWNER CONTROL", C.green)
    center(14, "5 - SHUTDOWN", C.gray)

    local key = waitKey()

    if key == 2 then
      hardwareCheck()
    elseif key == 3 then
      security()
    elseif key == 4 then
      ownerMenu()
    elseif key == 5 then
      local path = "/nexus/system/desktop.lua"

      if filesystem.exists(path) then
        dofile(path)
      else
        screen("ERROR 0x004")
        center(8, "DESKTOP FILE MISSING", C.red)
        waitKey()
      end
    elseif key == 6 then
      computer.shutdown()
    end
  end
end

mainMenu()
