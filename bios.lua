-- NEXUS BIOS 2.6
-- Boot menu for NEXUS OS and MineOS.
-- Does not modify EEPROM code. MineOS boot address is stored in EEPROM data
-- only while MineOS is running; the previous data is restored if it returns
-- or fails to start.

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
  red = 0xFF657A, yellow = 0xFFD166, selected = 0x174A68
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
  gpu.set(2, 2, "NEXUS BIOS 2.6")
  gpu.setForeground(C.muted)
  gpu.set(math.max(1, W - 17), 2, "BOOT MANAGER")
end

local function waitKey()
  while true do
    local _, _, _, key = event.pull("key_down")
    if key then return key end
  end
end

local function showError(title, err)
  clear()
  center(5, title, C.red)
  local message = tostring(err or "Unknown error")
  local maxWidth = math.max(10, W - 4)
  center(8, message:sub(1, maxWidth), C.white)
  center(H - 2, "PRESS ENTER TO RETURN", C.muted)
  waitKey()
end

local function findMineOSDrive()
  for address in component.list("filesystem") do
    local proxy = component.proxy(address)
    local label = ""
    local okLabel, value = pcall(proxy.getLabel)
    if okLabel and value then label = value end

    local okExists, hasOS = pcall(proxy.exists, "/OS.lua")
    if okExists and hasOS and label == "MineOS HDD" then
      return address, proxy
    end
  end

  -- If the label was changed, accept a filesystem containing MineOS OS.lua.
  for address in component.list("filesystem") do
    local proxy = component.proxy(address)
    local okExists, hasOS = pcall(proxy.exists, "/OS.lua")
    if okExists and hasOS then
      return address, proxy
    end
  end
  return nil, nil
end

local function bootMineOS()
  clear()
  center(5, "SEARCHING FOR MINEOS HDD...", C.cyan)

  local address, drive = findMineOSDrive()
  if not drive then
    error("MineOS HDD or /OS.lua was not found")
  end

  local eepromAddress = component.list("eeprom")()
  if not eepromAddress then error("EEPROM component not found") end
  local eeprom = component.proxy(eepromAddress)

  local oldData = eeprom.getData()
  local okSet, setError = pcall(eeprom.setData, address)
  if not okSet then error("Could not set MineOS boot address: " .. tostring(setError)) end

  local handle, openError = drive.open("/OS.lua", "r")
  if not handle then
    pcall(eeprom.setData, oldData or "")
    error("Cannot open /OS.lua: " .. tostring(openError))
  end

  local data = ""
  while true do
    local chunk, readError = drive.read(handle, math.huge)
    if chunk then
      data = data .. chunk
    else
      if readError then
        drive.close(handle)
        pcall(eeprom.setData, oldData or "")
        error("Cannot read /OS.lua: " .. tostring(readError))
      end
      break
    end
  end
  drive.close(handle)

  -- MineOS OS.lua and its nested dofile/load calls expect APIs in the
  -- actual global environment. Do not isolate it in a custom load environment.
  local savedGlobals = {
    component = _G.component,
    computer = _G.computer,
    unicode = _G.unicode,
    bit32 = _G.bit32
  }

  _G.component = component
  _G.computer = computer

  -- OpenOS removes the firmware global unicode during its own startup.
  -- Try the normal module loader first, then the standard OpenOS library path.
  local okUnicode, unicodeLib = pcall(require, "unicode")
  if not okUnicode or type(unicodeLib) ~= "table" then
    okUnicode, unicodeLib = pcall(dofile, "/lib/unicode.lua")
  end
  if okUnicode and type(unicodeLib) == "table" then
    _G.unicode = unicodeLib
  else
    _G.component = savedGlobals.component
    _G.computer = savedGlobals.computer
    _G.unicode = savedGlobals.unicode
    _G.bit32 = savedGlobals.bit32
    pcall(eeprom.setData, oldData or "")
    error("Unicode library unavailable. require: " .. tostring(unicodeLib))
  end

  local okBit32, bit32Lib = pcall(require, "bit32")
  if okBit32 and type(bit32Lib) == "table" then _G.bit32 = bit32Lib end

  -- Pass Unicode as a chunk-local as well as a global. MineOS defines
  -- its own require() and that function closes over this local value.
  local source = "local unicode = ...\\n" .. data
  local loader, loadError = load(source, "=/OS.lua")
  if not loader then
    _G.component = savedGlobals.component
    _G.computer = savedGlobals.computer
    _G.unicode = savedGlobals.unicode
    _G.bit32 = savedGlobals.bit32
    pcall(eeprom.setData, oldData or "")
    error("MineOS boot file error: " .. tostring(loadError))
  end

  clear()
  center(5, "STARTING MINEOS...", C.cyan)
  os.sleep(1)

  local okRun, runError = xpcall(function()
    return loader(_G.unicode)
  end, debug.traceback)

  -- If MineOS returns or errors, restore OpenOS globals and EEPROM data.
  _G.component = savedGlobals.component
  _G.computer = savedGlobals.computer
  _G.unicode = savedGlobals.unicode
  _G.bit32 = savedGlobals.bit32
  pcall(eeprom.setData, oldData or "")
  if not okRun then error(runError) end
end

local function bootNexus()
  clear()
  center(5, "NEXUS POWER ON SELF TEST", C.cyan)

  local checks = {
    {"GPU COMPONENT", component.isAvailable("gpu")},
    {"SCREEN COMPONENT", component.isAvailable("screen")},
    {"FILESYSTEM COMPONENT", component.isAvailable("filesystem")}
  }
  for i = 1, #checks do
    center(7 + i, (checks[i][2] and "[ OK ] " or "[FAIL] ") .. checks[i][1],
      checks[i][2] and C.green or C.red)
  end

  local desktop = "/home/nexus-os/system/desktop.lua"
  local graphics = "/home/nexus-os/system/graphics.lua"
  local filesOK = filesystem.exists(desktop) and filesystem.exists(graphics)
  center(11, (filesOK and "[ OK ] " or "[FAIL] ") .. "NEXUS SYSTEM FILES",
    filesOK and C.green or C.red)

  if not filesOK then
    center(H - 3, "SYSTEM FILES MISSING - RUN INSTALLER", C.yellow)
    center(H - 1, "PRESS ENTER TO RETURN", C.muted)
    waitKey()
    return
  end

  center(H - 2, "STARTING NEXUS OS...", C.cyan)
  os.sleep(1)
  local success, err = pcall(dofile, desktop)
  if not success then showError("NEXUS BOOT ERROR", err) end
end

local function bootMenu()
  local options = {"Start NEXUS OS", "Start MineOS", "Restart computer"}
  local selected = 1

  while true do
    clear()
    center(5, "SELECT OPERATING SYSTEM", C.cyan)

    for i = 1, #options do
      local label = "  " .. options[i] .. "  "
      local x = math.max(1, math.floor((W - #label) / 2) + 1)
      local y = 8 + (i - 1) * 2
      if i == selected then
        gpu.setBackground(C.selected)
        gpu.setForeground(C.cyan)
        gpu.fill(x - 1, y, #label + 2, 1, " ")
        gpu.set(x, y, label)
        gpu.setBackground(C.bg)
      else
        gpu.setForeground(C.white)
        gpu.set(x, y, label)
      end
    end

    center(H - 2, "UP/DOWN: SELECT     ENTER: START", C.muted)

    local _, _, _, key = event.pull("key_down")
    if key == 200 and selected > 1 then
      selected = selected - 1
    elseif key == 208 and selected < #options then
      selected = selected + 1
    elseif key == 28 then
      if selected == 1 then
        bootNexus()
      elseif selected == 2 then
        local ok, err = pcall(bootMineOS)
        if not ok then showError("MINEOS BOOT ERROR", err) end
      else
        computer.shutdown(true)
        return
      end
    end
  end
end

bootMenu()
