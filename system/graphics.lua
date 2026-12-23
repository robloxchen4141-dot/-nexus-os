-- NEXUS GRAPHICS DRIVER 1.0
-- OpenComputers / OpenOS
-- Safe wrapper around the native GPU component.

local component = require("component")

local G = {}
local gpu = assert(component.gpu, "NEXUS: GPU component not found")
local screen = component.screen

local w, h = gpu.getResolution()
local maxW, maxH = gpu.maxResolution()

local C = {
  background = 0x07111F,
  panel = 0x10243A,
  panel2 = 0x16324F,
  cyan = 0x00D7FF,
  blue = 0x278BFF,
  white = 0xEAF6FF,
  muted = 0x8AA7BD,
  green = 0x42D392,
  yellow = 0xFFD166,
  red = 0xFF657A,
  black = 0x000000
}

local function clamp(n, low, high)
  n = math.floor(tonumber(n) or low)
  if n < low then return low end
  if n > high then return high end
  return n
end

function G.init()
  if screen then
    local ok, address = pcall(function() return screen.address end)
    if ok and address then pcall(gpu.bind, address, false) end
  end
  w, h = gpu.getResolution()
  if not w or not h then
    w, h = 50, 16
  end
  return true, w, h
end

function G.size()
  w, h = gpu.getResolution()
  return w, h
end

function G.colors()
  return C
end

function G.clear(color)
  w, h = G.size()
  gpu.setBackground(color or C.background)
  gpu.setForeground(C.white)
  gpu.fill(1, 1, w, h, " ")
end

function G.fill(x, y, width, height, color)
  w, h = G.size()
  x = clamp(x, 1, w)
  y = clamp(y, 1, h)
  width = clamp(width, 0, w - x + 1)
  height = clamp(height, 0, h - y + 1)
  if width > 0 and height > 0 then
    gpu.setBackground(color or C.background)
    gpu.fill(x, y, width, height, " ")
  end
end

function G.text(x, y, value, fg, bg)
  w, h = G.size()
  x = math.floor(tonumber(x) or 1)
  y = math.floor(tonumber(y) or 1)
  if y < 1 or y > h or x > w then return end
  value = tostring(value or "")
  if x < 1 then
    value = value:sub(2 - x)
    x = 1
  end
  local available = w - x + 1
  if #value > available then value = value:sub(1, available) end
  if bg then gpu.setBackground(bg) end
  gpu.setForeground(fg or C.white)
  if #value > 0 then gpu.set(x, y, value) end
end

function G.center(y, value, fg, bg)
  w = G.size()
  value = tostring(value or "")
  G.text(math.floor((w - #value) / 2) + 1, y, value, fg, bg)
end

function G.panel(x, y, width, height, title)
  G.fill(x, y, width, height, C.panel)
  G.fill(x, y, width, 1, C.cyan)
  if title then G.text(x + 2, y, title, C.white, C.cyan) end
end

function G.button(x, y, width, label, active)
  G.fill(x, y, width, 1, active and C.blue or C.panel2)
  G.text(x + 1, y, label, C.white, active and C.blue or C.panel2)
end

function G.setResolution(width, height)
  width = clamp(width, 20, maxW)
  height = clamp(height, 8, maxH)
  local ok, err = gpu.setResolution(width, height)
  if ok then w, h = width, height end
  return ok, err
end

function G.hardware()
  local sw, sh = G.size()
  return {
    gpu = component.isAvailable("gpu"),
    screen = component.isAvailable("screen"),
    width = sw,
    height = sh,
    maxWidth = maxW,
    maxHeight = maxH,
    depth = gpu.getDepth(),
    colors = gpu.getDepth() >= 4 and "Palette/RGB" or "Limited"
  }
end

G.init()
return G
