-- NEXUS DESKTOP 2.0
-- Responsive desktop for OpenComputers / OpenOS.

local component = require("component")
local computer = require("computer")
local event = require("event")
local unicode = require("unicode")

local graphics = dofile("/home/nexus-os/system/graphics.lua")
local C = graphics.colors()

local running = true
local activeWindow = nil
local startOpen = false
local lastTouch = 0

local apps = {
  {name = "CONTROL CENTER", id = "control"},
  {name = "HARDWARE MONITOR", id = "hardware"},
  {name = "AUDIO CENTER", id = "audio"},
  {name = "SYSTEM SETTINGS", id = "settings"},
  {name = "ABOUT NEXUS", id = "about"}
}

local function size()
  return graphics.size()
end

local function centered(y, value, color)
  graphics.center(y, value, color)
end

local function drawDesktop()
  local w, h = size()
  graphics.clear(C.background)
  graphics.fill(1, 1, w, 3, C.panel)
  graphics.text(2, 2, "NEXUS", C.cyan, C.panel)
  graphics.text(10, 2, "OPERATING SYSTEM", C.white, C.panel)
  graphics.text(math.max(1, w - 17), 2, "DESKTOP 2.0", C.muted, C.panel)

  centered(5, "WELCOME TO NEXUS OS", C.cyan)
  centered(7, "A clean control space for your OpenComputers system", C.muted)

  local boxW = math.min(42, w - 4)
  local boxX = math.floor((w - boxW) / 2) + 1
  local firstY = 10
  for i, app in ipairs(apps) do
    graphics.button(boxX, firstY + (i - 1) * 2, boxW, "[ " .. app.name .. " ]", false)
  end

  graphics.fill(1, h - 2, w, 3, C.panel)
  graphics.text(2, h - 1, "NEXUS MENU", C.cyan, C.panel)
  graphics.text(math.max(1, w - 18), h - 1, "SYSTEM READY", C.green, C.panel)
end

local function drawWindow()
  if not activeWindow then return end
  local w, h = size()
  local ww = math.min(48, w - 4)
  local hh = math.min(14, h - 5)
  local x = math.floor((w - ww) / 2) + 1
  local y = math.max(2, math.floor((h - hh) / 2))

  graphics.panel(x, y, ww, hh, activeWindow)
  graphics.text(x + ww - 5, y, "[X]", C.white, C.cyan)

  if activeWindow == "CONTROL CENTER" then
    graphics.text(x + 2, y + 3, "NEXUS OS STATUS", C.cyan)
    graphics.text(x + 2, y + 5, "Core services: RUNNING", C.green)
    graphics.text(x + 2, y + 7, "Graphics driver: LOADED", C.green)
    graphics.text(x + 2, y + 9, "Desktop: 2.0", C.white)
  elseif activeWindow == "HARDWARE MONITOR" then
    local hw = graphics.hardware()
    graphics.text(x + 2, y + 3, "HARDWARE OVERVIEW", C.cyan)
    graphics.text(x + 2, y + 5, "GPU: " .. tostring(hw.gpu), hw.gpu and C.green or C.red)
    graphics.text(x + 2, y + 6, "Screen: " .. tostring(hw.screen), hw.screen and C.green or C.red)
    graphics.text(x + 2, y + 7, "Resolution: " .. hw.width .. " x " .. hw.height, C.white)
    graphics.text(x + 2, y + 8, "Maximum: " .. hw.maxWidth .. " x " .. hw.maxHeight, C.muted)
    graphics.text(x + 2, y + 9, "Color depth: " .. tostring(hw.depth), C.white)
  elseif activeWindow == "AUDIO CENTER" then
    local hasAudio = component.isAvailable("audio")
    graphics.text(x + 2, y + 3, "AUDIO DEVICE", C.cyan)
    graphics.text(x + 2, y + 5, "Audio component: " .. tostring(hasAudio), hasAudio and C.green or C.yellow)
    graphics.text(x + 2, y + 7, "Audio playback is managed by", C.muted)
    graphics.text(x + 2, y + 8, "OpenOS audio applications.", C.muted)
  elseif activeWindow == "SYSTEM SETTINGS" then
    local sw, sh = size()
    graphics.text(x + 2, y + 3, "DISPLAY SETTINGS", C.cyan)
    graphics.text(x + 2, y + 5, "Current: " .. sw .. " x " .. sh, C.white)
    graphics.text(x + 2, y + 7, "Use the GPU settings in OpenOS", C.muted)
    graphics.text(x + 2, y + 8, "to change the display mode.", C.muted)
  elseif activeWindow == "ABOUT NEXUS" then
    graphics.text(x + 2, y + 3, "NEXUS OS", C.cyan)
    graphics.text(x + 2, y + 5, "Version 2.0 - Community project", C.white)
    graphics.text(x + 2, y + 7, "Built for OpenComputers / OpenOS", C.muted)
    graphics.text(x + 2, y + 9, "Graphics layer: NEXUS GFX 1.0", C.green)
  end

  graphics.text(x + 2, y + hh - 2, "Click [X] or press ESC to close", C.muted)
end

local function drawStart()
  if not startOpen then return end
  local w, h = size()
  local menuW = math.min(30, w - 2)
  local menuH = math.min(8, h - 4)
  local x = 2
  local y = h - menuH - 2
  graphics.fill(x, y, menuW, menuH, C.panel)
  graphics.fill(x, y, menuW, 1, C.cyan)
  graphics.text(x + 2, y, "NEXUS MENU", C.white, C.cyan)
  graphics.text(x + 2, y + 2, "1  Desktop", C.white)
  graphics.text(x + 2, y + 3, "2  Hardware Monitor", C.white)
  graphics.text(x + 2, y + 4, "3  About NEXUS", C.white)
  graphics.text(x + 2, y + 5, "4  Exit Desktop", C.yellow)
end

local function render()
  drawDesktop()
  drawWindow()
  drawStart()
end

local function openApp(index)
  local app = apps[index]
  if app then
    activeWindow = app.name
    startOpen = false
  end
end

local function handleTouch(x, y)
  local w, h = size()
  if activeWindow then
    local ww = math.min(48, w - 4)
    local wx = math.floor((w - ww) / 2) + 1
    local wy = math.max(2, math.floor((h - math.min(14, h - 5)) / 2))
    if y == wy and x >= wx + ww - 5 then activeWindow = nil end
    return
  end

  if startOpen then
    local menuH = math.min(8, h - 4)
    local menuY = h - menuH - 2
    if y == menuY + 2 then startOpen = false
    elseif y == menuY + 3 then openApp(2)
    elseif y == menuY + 4 then openApp(5)
    elseif y == menuY + 5 then
      running = false
    else
      startOpen = false
    end
    return
  end

  if y >= h - 2 and x <= 16 then
    startOpen = true
    return
  end

  local boxW = math.min(42, w - 4)
  local boxX = math.floor((w - boxW) / 2) + 1
  for i = 1, #apps do
    local row = 10 + (i - 1) * 2
    if y == row and x >= boxX and x <= boxX + boxW then
      openApp(i)
      return
    end
  end
end

render()
while running do
  local name, address, x, y = event.pull()
  if name == "touch" then
    handleTouch(x, y)
    render()
  elseif name == "key_down" then
    local key = x
    if key == 1 then
      if activeWindow then activeWindow = nil
      elseif startOpen then startOpen = false
      else running = false end
      render()
    elseif key == 28 and startOpen then
      startOpen = false
      render()
    end
  end
end

graphics.clear(C.background)
centered(math.floor(select(2, size()) / 2), "NEXUS DESKTOP CLOSED", C.cyan)
