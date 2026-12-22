
local component = require("component")
local event = require("event")
local gpu = component.gpu

local W, H = gpu.getResolution()

local C = {
  bg = 0x101722,
  panel = 0x192536,
  accent = 0x00BFFF,
  white = 0xFFFFFF,
  gray = 0x91A4B8,
  green = 0x36D399
}

local function text(x, y, value, color)
  gpu.setForeground(color or C.white)
  gpu.set(x, y, value)
end

local function clear()
  gpu.setBackground(C.bg)
  gpu.fill(1, 1, W, H, " ")
end

local function center(y, value, color)
  local x = math.floor((W - #value) / 2) + 1
  text(x, y, value, color)
end

local function draw()
  clear()

  gpu.setBackground(C.panel)
  gpu.fill(1, 1, W, 3, " ")

  text(3, 2, "NEXUS OS", C.accent)
  text(W - 19, 2, "FACILITY EDITION", C.gray)

  center(5, "NEXUS CONTROL DESKTOP", C.accent)
  center(7, "Welcome to NEXUS OS", C.white)

  gpu.setBackground(C.panel)
  local boxW = math.min(34, W - 4)
  local boxX = math.floor((W - boxW) / 2) + 1
  gpu.fill(boxX, 10, boxW, 7, " ")

  text(boxX + 2, 12, "SYSTEM STATUS", C.accent)
  text(boxX + 2, 14, "NEXUS OS: ONLINE", C.green)
  text(boxX + 2, 15, "AUDIO: READY", C.green)

  center(H - 2, "NEXUS OS  |  VERSION 1.0", C.gray)
end

draw()

while true do
  local name, _, x, y = event.pull("touch")
  if name == "touch" then
    draw()
  end
end

