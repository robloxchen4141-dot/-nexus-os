-- NEXUS DESKTOP 3.1
-- Modern responsive facility desktop for OpenComputers / OpenOS.

local component = require("component")
local computer = require("computer")
local event = require("event")

local graphics = dofile("/home/nexus-os/system/graphics.lua")
local C = graphics.colors()

local securityOk, security = pcall(dofile, "/home/nexus-os/system/opensecurity.lua")
if not securityOk then security = nil end

local gpu = component.gpu
local running = true
local activeWindow = nil
local startOpen = false
local hoverX, hoverY = -1, -1

local apps = {
  "CONTROL CENTER",
  "HARDWARE MONITOR",
  "AUDIO CENTER",
  "SYSTEM SETTINGS",
  "ABOUT NEXUS",
  "OPENSECURITY STATUS"
}

local function size()
  return graphics.size()
end

local function label(x, y, value, fg, bg)
  graphics.text(x, y, value, fg or C.white, bg)
end

local function centered(y, value, fg, bg)
  graphics.center(y, value, fg or C.white, bg)
end

local function drawHeader(w)
  graphics.fill(1, 1, w, 3, C.panel)
  graphics.fill(1, 3, w, 1, C.cyan)
  label(2, 1, "N", C.cyan, C.panel)
  label(4, 1, "NEXUS", C.white, C.panel)
  label(11, 1, "FACILITY EDITION", C.muted, C.panel)
  local right = "DESKTOP 3.1"
  label(math.max(1, w - #right - 1), 1, right, C.cyan, C.panel)
  label(2, 2, "MODERN SYSTEM INTERFACE", C.muted, C.panel)
end

local function drawTaskbar(w, h)
  graphics.fill(1, h - 2, w, 3, C.panel)
  graphics.fill(1, h - 2, w, 1, C.panel2)
  local startHover = hoverX >= 2 and hoverX <= 11 and hoverY == h - 1
  if startHover then graphics.fill(1, h - 2, 12, 3, C.blue) end
  label(2, h - 1, "[ NEXUS ]", startHover and C.white or C.cyan, startHover and C.blue or C.panel)
  label(13, h - 1, "SYSTEM ONLINE", C.green, C.panel)
  local clock = os.date("%H:%M")
  label(math.max(1, w - #clock - 1), h - 1, clock, C.white, C.panel)
end

local function drawDesktop()
  local w, h = size()
  graphics.clear(C.background)
  drawHeader(w)

  local sideW = math.min(18, math.max(12, math.floor(w * 0.24)))
  graphics.fill(1, 4, sideW, h - 6, C.panel)
  label(2, 5, "WORKSPACE", C.cyan, C.panel)
  label(2, 7, "> OVERVIEW", C.white, C.panel)
  label(2, 9, "APPLICATIONS", C.muted, C.panel)
  label(2, 11, "SYSTEM TOOLS", C.muted, C.panel)
  label(2, 13, "NEXUS CORE", C.green, C.panel)

  local mainX = sideW + 3
  local mainW = math.max(10, w - mainX - 1)
  label(mainX, 5, "WELCOME BACK", C.muted)
  label(mainX, 7, "NEXUS OS", C.cyan)
  label(mainX, 8, "Your facility desktop is ready.", C.white)

  local cardY = 10
  local cardW = math.max(8, math.floor((mainW - 2) / 2))
  local gap = 2
  local cards = {
    {"SYSTEM", "ONLINE", C.green},
    {"GRAPHICS", "ACTIVE", C.cyan},
    {"HARDWARE", "DETECTED", C.green},
    {"SECURITY", security and "MODULE READY" or "OPTIONAL", C.cyan}
  }
  for i, card in ipairs(cards) do
    local col = (i - 1) % 2
    local row = math.floor((i - 1) / 2)
    local x = mainX + col * (cardW + gap)
    local y = cardY + row * 4
    if y < h - 4 then
      local hovered = hoverX >= x and hoverX < x + cardW and hoverY >= y and hoverY < y + 3
      local bg = hovered and C.blue or C.panel2
      graphics.fill(x, y, cardW, 3, bg)
      label(x + 1, y, card[1], hovered and C.white or C.muted, bg)
      label(x + 1, y + 1, card[2], card[3], bg)
    end
  end

  drawTaskbar(w, h)
end

local function windowBox()
  local w, h = size()
  local ww = math.min(52, w - 4)
  local hh = math.min(15, h - 5)
  local x = math.floor((w - ww) / 2) + 1
  local y = math.max(2, math.floor((h - hh) / 2))
  return x, y, ww, hh
end

local function drawWindow()
  if not activeWindow then return end
  local x, y, ww, hh = windowBox()
  graphics.fill(x, y, ww, hh, C.panel)
  graphics.fill(x, y, ww, 2, C.cyan)
  label(x + 2, y, activeWindow, C.white, C.cyan)
  label(x + ww - 5, y, "[X]", C.white, C.cyan)

  if activeWindow == "CONTROL CENTER" then
    label(x + 2, y + 4, "NEXUS SYSTEM STATUS", C.cyan)
    label(x + 2, y + 6, "Core services       RUNNING", C.green)
    label(x + 2, y + 8, "Graphics interface  ACTIVE", C.green)
    label(x + 2, y + 10, "Desktop version     3.0", C.white)
  elseif activeWindow == "HARDWARE MONITOR" then
    local hw = graphics.hardware()
    label(x + 2, y + 4, "HARDWARE OVERVIEW", C.cyan)
    label(x + 2, y + 6, "GPU: " .. tostring(hw.gpu), hw.gpu and C.green or C.red)
    label(x + 2, y + 7, "Screen: " .. tostring(hw.screen), hw.screen and C.green or C.red)
    label(x + 2, y + 8, "Resolution: " .. hw.width .. " x " .. hw.height, C.white)
    label(x + 2, y + 9, "Maximum: " .. hw.maxWidth .. " x " .. hw.maxHeight, C.muted)
    label(x + 2, y + 10, "Color depth: " .. tostring(hw.depth), C.white)
  elseif activeWindow == "AUDIO CENTER" then
    local hasAudio = component.isAvailable("audio")
    label(x + 2, y + 4, "AUDIO DEVICES", C.cyan)
    label(x + 2, y + 6, "Audio component: " .. tostring(hasAudio), hasAudio and C.green or C.yellow)
    label(x + 2, y + 8, "Audio is ready for NEXUS apps.", C.muted)
  elseif activeWindow == "SYSTEM SETTINGS" then
    local sw, sh = size()
    label(x + 2, y + 4, "DISPLAY INFORMATION", C.cyan)
    label(x + 2, y + 6, "Current: " .. sw .. " x " .. sh, C.white)
    label(x + 2, y + 8, "GPU maximum: " .. gpu.maxResolution(), C.muted)
    label(x + 2, y + 10, "Display mode is managed by OpenOS.", C.muted)
  elseif activeWindow == "ABOUT NEXUS" then
    label(x + 2, y + 4, "NEXUS OPERATING SYSTEM", C.cyan)
    label(x + 2, y + 6, "Facility Edition - 3.1", C.white)
    label(x + 2, y + 8, "OpenComputers / OpenOS", C.muted)
    label(x + 2, y + 10, "NEXUS Graphics Interface 1.0", C.green)
  elseif activeWindow == "OPENSECURITY STATUS" then
    label(x + 2, y + 4, "OPENSECURITY COMPATIBILITY", C.cyan)
    if not security then
      label(x + 2, y + 6, "Compatibility module: MISSING", C.red)
      label(x + 2, y + 8, "Run the NEXUS installer again.", C.muted)
    else
      local devices, scanError = security.scan()
      label(x + 2, y + 6, "Integration mode: READ ONLY", C.green)
      if scanError then
        label(x + 2, y + 8, "Scan error: " .. tostring(scanError), C.red)
      elseif #devices == 0 then
        label(x + 2, y + 8, "No local OpenSecurity component found.", C.yellow)
      else
        label(x + 2, y + 8, "Detected components: " .. #devices, C.white)
        local rows = math.min(2, math.max(0, hh - 11))
        for i = 1, math.min(#devices, rows) do
          local device = devices[i]
          label(x + 2, y + 8 + i, device.type .. " [" .. device.shortAddress .. "]", C.green)
        end
      end
    end
  end

  label(x + 2, y + hh - 2, "Touch [X] or press ESC to close", C.muted)
end

local function drawStart()
  if not startOpen then return end
  local w, h = size()
  local menuW = math.min(32, w - 2)
  local menuH = math.min(9, h - 4)
  local x = 2
  local y = h - menuH - 2
  graphics.fill(x, y, menuW, menuH, C.panel)
  graphics.fill(x, y, menuW, 1, C.cyan)
  label(x + 2, y, "NEXUS APPLICATIONS", C.white, C.cyan)
  local entries = {
    {"1  Control Center", 2},
    {"2  Hardware Monitor", 3},
    {"3  About NEXUS", 4},
    {"4  OpenSecurity Status", 5},
    {"5  Exit Desktop", 6}
  }
  for _, item in ipairs(entries) do
    local yy = y + item[2]
    local hovered = hoverX >= x + 1 and hoverX < x + menuW - 1 and hoverY == yy
    if hovered then graphics.fill(x + 1, yy, menuW - 2, 1, C.blue) end
    label(x + 2, yy, item[1], item[2] == 6 and C.yellow or C.white, hovered and C.blue or C.panel)
  end
end

local function render()
  drawDesktop()
  drawWindow()
  drawStart()
end

local function openApp(index)
  activeWindow = apps[index]
  startOpen = false
end

local function handleTouch(x, y)
  local w, h = size()
  if activeWindow then
    local wx, wy, ww = windowBox()
    if y == wy and x >= wx + ww - 5 then activeWindow = nil end
    return
  end

  if startOpen then
    local menuH = math.min(9, h - 4)
    local menuY = h - menuH - 2
    if y == menuY + 2 then openApp(1)
    elseif y == menuY + 3 then openApp(2)
    elseif y == menuY + 4 then openApp(5)
    elseif y == menuY + 5 then openApp(6)
    elseif y == menuY + 6 then running = false
    else startOpen = false end
    return
  end

  if y >= h - 2 and x <= 12 then
    startOpen = true
    return
  end

  local sideW = math.min(18, math.max(12, math.floor(w * 0.24)))
  local mainX = sideW + 3
  if x >= mainX and y >= 10 and y <= 13 then
    openApp(1)
  elseif x >= mainX and y >= 14 and y <= 17 then
    local mainW = math.max(10, w - mainX - 1)
    local cardW = math.max(8, math.floor((mainW - 2) / 2))
    if x >= mainX + cardW + 2 then
      openApp(6)
    else
      openApp(2)
    end
  end
end

render()
while running do
  local name, address, a, b = event.pull()
  if name == "touch" then
    hoverX, hoverY = a, b
    handleTouch(a, b)
    render()
  elseif name == "mouse_move" or name == "mouseMove" or name == "move" or name == "drag" then
    hoverX, hoverY = a, b
    render()
  elseif name == "drop" then
    hoverX, hoverY = a, b
    render()
  elseif name == "key_down" then
    local key = b
    if key == 1 then
      if activeWindow then activeWindow = nil
      elseif startOpen then startOpen = false
      else running = false end
      render()
    end
  end
end

graphics.clear(C.background)
centered(math.floor(select(2, size()) / 2), "NEXUS DESKTOP CLOSED", C.cyan)
