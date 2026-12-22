
local component = require("component")
local computer = require("computer")
local event = require("event")

local gpu = component.gpu
local W, H = gpu.getResolution()

local C = {
  bg = 0x080D18,
  panel = 0x111D30,
  blue = 0x00BFFF,
  white = 0xFFFFFF,
  gray = 0x91A4B8,
  green = 0x36D399
}

local function center(y, value, color)
  gpu.setForeground(color)
  gpu.setBackground(C.bg)
  gpu.set(
    math.floor((W - #value) / 2) + 1,
    y,
    value
  )
end

gpu.setBackground(C.bg)
gpu.setForeground(C.white)
gpu.fill(1, 1, W, H, " ")

gpu.setBackground(C.panel)
gpu.fill(1, 1, W, 3, " ")

gpu.setForeground(C.blue)
gpu.set(3, 2, "NEXUS BIOS 1.0")

gpu.setForeground(C.gray)
gpu.set(W - 17, 2, "SYSTEM FIRMWARE")

center(5, "N E X U S", C.blue)
center(7, "POWER ON SELF TEST", C.white)

center(10, "[ OK ] CPU DETECTED", C.green)
center(11, "[ OK ] MEMORY CHECK", C.green)
center(12, "[ OK ] GPU DETECTED", C.green)
center(13, "[ OK ] DISPLAY READY", C.green)
center(14, "[ OK ] AUDIO DEVICE", C.green)

center(H - 4, "NEXUS SYSTEM FIRMWARE", C.gray)
center(H - 2, "PRESS ENTER TO CONTINUE", C.blue)

while true do
  local name, _, _, _, key = event.pull("key_down")

  if name == "key_down" and key == 28 then
    break
  end
end

gpu.setBackground(C.bg)
gpu.fill(1, 1, W, H, " ")
center(math.floor(H / 2), "NEXUS BIOS COMPLETE", C.green)

os.sleep(2)

dofile("/nexus/system/desktop.lua")
