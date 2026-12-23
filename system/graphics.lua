-- NEXUS RTX PRO 670000 GRAPHICS DRIVER 2.1
-- OpenComputers / OpenOS
-- Visual driver layer for the native OpenComputers GPU.
-- RTX PRO 670000 is a fictional NEXUS performance profile.

local component = require("component")
local G = {}
local gpu = assert(component.gpu, "NEXUS: GPU component not found")

local C = {
  background = 0x050B16, panel = 0x0B192B, panel2 = 0x10243B,
  panel3 = 0x163451, cyan = 0x00DFFF, blue = 0x287BFF,
  blueDark = 0x123C78, white = 0xEAF7FF, muted = 0x86A7C2,
  green = 0x43D9A3, yellow = 0xFFD166, red = 0xFF657A,
  black = 0x000000, shadow = 0x02050A
}

local w, h, maxW, maxH, depth = 50, 16, 50, 16, 1
local currentBG, currentFG = C.background, C.white

local function clamp(n, low, high)
  n = math.floor(tonumber(n) or low)
  if n < low then return low end
  if n > high then return high end
  return n
end

local function refresh()
  local rw, rh = gpu.getResolution()
  if rw and rh then w, h = rw, rh end
  return w, h
end

local function setBG(color)
  currentBG = color or C.background
  gpu.setBackground(currentBG)
end

local function setFG(color)
  currentFG = color or C.white
  gpu.setForeground(currentFG)
end

function G.init()
  local ok, rw, rh = pcall(gpu.getResolution)
  if ok and rw and rh then w, h = rw, rh end
  local mok, mw, mh = pcall(gpu.maxResolution)
  if mok and mw and mh then maxW, maxH = mw, mh end
  local dok, d = pcall(gpu.getDepth)
  if dok and d then depth = d end
  return true, w, h
end

function G.size() return refresh() end
function G.maxResolution() return maxW, maxH end
function G.colors() return C end

function G.clear(color)
  refresh()
  setBG(color or C.background)
  setFG(C.white)
  gpu.fill(1, 1, w, h, " ")
end

function G.fill(x, y, width, height, color)
  refresh()
  x, y = math.floor(tonumber(x) or 1), math.floor(tonumber(y) or 1)
  width, height = math.floor(tonumber(width) or 0), math.floor(tonumber(height) or 0)
  if width <= 0 or height <= 0 then return false end
  if x < 1 then width = width - (1 - x); x = 1 end
  if y < 1 then height = height - (1 - y); y = 1 end
  if x > w or y > h then return false end
  width, height = math.min(width, w - x + 1), math.min(height, h - y + 1)
  if width <= 0 or height <= 0 then return false end

  local previousBG = currentBG
  setBG(color or C.background)
  gpu.fill(x, y, width, height, " ")
  setBG(previousBG)
  return true
end

function G.text(x, y, value, fg, bg)
  refresh()
  x, y = math.floor(tonumber(x) or 1), math.floor(tonumber(y) or 1)
  if y < 1 or y > h or x > w then return false end
  value = tostring(value or "")
  if x < 1 then value = value:sub(2 - x); x = 1 end
  local available = w - x + 1
  if #value > available then value = value:sub(1, available) end
  if #value == 0 then return true end

  local previousBG, previousFG = currentBG, currentFG
  if bg ~= nil then setBG(bg) end
  setFG(fg or C.white)
  gpu.set(x, y, value)
  setFG(previousFG)
  setBG(previousBG)
  return true
end

function G.center(y, value, fg, bg)
  local sw = refresh()
  value = tostring(value or "")
  return G.text(math.floor((sw - #value) / 2) + 1, y, value, fg, bg)
end

function G.panel(x, y, width, height, title)
  G.fill(x, y, width, height, C.panel)
  G.fill(x, y, width, 1, C.cyan)
  if title then G.text(x + 2, y, title, C.white, C.cyan) end
end

function G.button(x, y, width, label, active)
  local bg = active and C.blue or C.panel3
  G.fill(x, y, width, 1, bg)
  G.text(x + 1, y, label, C.white, bg)
end

function G.border(x, y, width, height, color)
  if width < 2 or height < 2 then return end
  color = color or C.cyan
  G.fill(x, y, width, 1, color)
  G.fill(x, y + height - 1, width, 1, color)
  G.fill(x, y, 1, height, color)
  G.fill(x + width - 1, y, 1, height, color)
end

function G.card(x, y, width, height, title, value, hovered)
  local bg = hovered and C.blueDark or C.panel2
  G.fill(x, y, width, height, bg)
  G.fill(x, y, width, 1, hovered and C.cyan or C.panel3)
  if title then G.text(x + 1, y + 1, title, C.muted, bg) end
  if value then G.text(x + 1, y + 2, value, hovered and C.white or C.cyan, bg) end
end

function G.progress(x, y, width, percent, color, track)
  percent = math.max(0, math.min(100, tonumber(percent) or 0))
  G.fill(x, y, width, 1, track or C.panel3)
  local filled = math.floor(width * percent / 100)
  if filled > 0 then G.fill(x, y, filled, 1, color or C.cyan) end
end

function G.setResolution(width, height)
  width, height = clamp(width, 20, maxW), clamp(height, 8, maxH)
  local ok, err = gpu.setResolution(width, height)
  if ok then w, h = width, height end
  return ok, err
end

function G.hardware()
  refresh()
  local currentDepth = depth
  local ok, value = pcall(gpu.getDepth)
  if ok and value then currentDepth = value end
  return {
    gpu = component.isAvailable("gpu"), screen = component.isAvailable("screen"),
    name = "NEXUS RTX PRO 670000", profile = "NEXUS VISUAL PERFORMANCE",
    width = w, height = h, maxWidth = maxW, maxHeight = maxH,
    depth = currentDepth, colors = currentDepth >= 4 and "Palette/RGB" or "Limited",
    backend = "OpenComputers GPU"
  }
end

G.init()
return G
