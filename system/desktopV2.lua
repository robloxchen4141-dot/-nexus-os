
-- NEXUS DESKTOP V2
-- FACILITY EDITION

local component = require("component")
local computer = require("computer")
local event = require("event")

local gpu = component.gpu
local w, h = gpu.getResolution()

local C = {
  bg = 0x101722,
  panel = 0x192536,
  blue = 0x00BFFF,
  white = 0xFFFFFF,
  gray = 0x91A4B8,
  green = 0x36D399,
  red = 0xFF5555
}

local running = true
local window = nil
local startMenu = false

local function fill(x,y,width,height,color)
  gpu.setBackground(color)
  gpu.fill(x,y,width,height," ")
end

local function text(x,y,value,color)
  gpu.setForeground(color or C.white)
  gpu.setBackground(C.bg)
  gpu.set(x,y,tostring(value))
end

local function center(y,value,color)
  text(math.max(1,math.floor((w-#value)/2)),y,value,color)
end

local function clear()
  fill(1,1,w,h,C.bg)
end

local function button(x,y,width,label)
  fill(x,y,width,1,C.panel)
  gpu.setForeground(C.blue)
  gpu.set(x+1,y,label)
end

local function desktop()
  clear()

  fill(1,1,w,3,C.panel)
  text(3,2,"NEXUS OS  |  DESKTOP V2",C.blue)

  text(math.max(1,w-18),2,"FACILITY EDITION",C.gray)

  text(4,5,"SYSTEM",C.blue)
  text(4,7,"[  CONTROL CENTER  ]",C.white)

  text(4,10,"[  HARDWARE MONITOR ]",C.white)
  text(4,13,"[  SECURITY CENTER  ]",C.white)
  text(4,16,"[  AUDIO CENTER     ]",C.white)
  text(4,19,"[  SYSTEM SETTINGS  ]",C.white)

  fill(1,h-2,w,3,C.panel)
  text(3,h-1,"NEXUS START",C.blue)
  text(math.max(1,w-17),h-1,"SYSTEM ONLINE",C.green)
end

local function openWindow(name)
  window = name
  startMenu = false
end

local function drawWindow()
  if not window then return end

  local x = 4
  local y = 4
  local ww = math.min(w-6,48)
  local hh = math.min(h-7,14)

  fill(x,y,ww,hh,C.panel)
  fill(x,y,ww,1,C.blue)

  text(x+2,y,window,C.white)
  text(x+ww-3,y,"[X]",C.white)

  if window == "CONTROL CENTER" then
    text(x+2,y+3,"NEXUS FACILITY CONTROL",C.white)
    text(x+2,y+5,"System status: ONLINE",C.green)
    text(x+2,y+7,"BIOS: NEXUS 1.3",C.blue)

  elseif window == "HARDWARE MONITOR" then
    text(x+2,y+3,"HARDWARE STATUS",C.white)
    text(x+2,y+5,"GPU: "..tostring(component.isAvailable("gpu")),C.green)
    text(x+2,y+7,"EEPROM: "..tostring(component.isAvailable("eeprom")),C.green)
    text(x+2,y+9,"SCREEN: "..tostring(component.isAvailable("screen")),C.green)

  elseif window == "SECURITY CENTER" then
    text(x+2,y+3,"SECURITY STATUS",C.white)
    text(x+2,y+5,"OWNER: CoolmanTim2012",C.green)
    text(x+2,y+7,"Anti-Jailbreak: TEST MODE",C.blue)
    text(x+2,y+9,"Protection settings are local.",C.gray)

  elseif window == "AUDIO CENTER" then
    text(x+2,y+3,"NEXUS AUDIO CENTER",C.white)
    text(x+2,y+5,"Audio component: "..tostring(component.isAvailable("audio")),C.green)

  elseif window == "SYSTEM SETTINGS" then
    text(x+2,y+3,"SYSTEM SETTINGS",C.white)
    text(x+2,y+5,"Resolution: "..w.." x "..h,C.blue)
    text(x+2,y+7,"NEXUS DESKTOP V2",C.green)
  end

  text(x+2,y+hh-2,"CLICK [X] TO CLOSE",C.gray)
end

local function drawStart()
  if not startMenu then return end

  local x=2
  local y=h-10

  fill(x,y,30,9,C.panel)
  text(x+2,y+1,"NEXUS MENU",C.blue)
  text(x+2,y+3,"1  CONTROL CENTER",C.white)
  text(x+2,y+4,"2  HARDWARE MONITOR",C.white)
  text(x+2,y+5,"3  SECURITY CENTER",C.white)
  text(x+2,y+6,"4  AUDIO CENTER",C.white)
  text(x+2,y+7,"5  SHUTDOWN",C.red)
end

local function render()
  desktop()
  drawWindow()
  drawStart()
end

render()

while running do
  local name, address, x, y, buttonId = event.pull()

  if name == "touch" then

    if window then
      local wx=4
      local ww=math.min(w-6,48)

      if y==4 and x>=wx+ww-3 then
        window=nil
      end

    elseif startMenu then
      if x>=4 and x<=30 then
        if y==h-7 then
          openWindow("CONTROL CENTER")
        elseif y==h-6 then
          openWindow("HARDWARE MONITOR")
        elseif y==h-5 then
          openWindow("SECURITY CENTER")
        elseif y==h-4 then
          openWindow("AUDIO CENTER")
        elseif y==h-3 then
          clear()
          center(math.floor(h/2),"NEXUS OS SHUTDOWN",C.blue)
          computer.shutdown()
        end
      end

      if y<h-10 then startMenu=false end

    elseif y>=h-2 and x<=16 then
      startMenu=true

    elseif y==7 and x<=25 then
      openWindow("CONTROL CENTER")
    elseif y==10 and x<=25 then
      openWindow("HARDWARE MONITOR")
    elseif y==13 and x<=25 then
      openWindow("SECURITY CENTER")
    elseif y==16 and x<=25 then
      openWindow("AUDIO CENTER")
    elseif y==19 and x<=25 then
      openWindow("SYSTEM SETTINGS")
    end

    render()

  elseif name=="key_down" then
    local key=address

    if key==1 then
      if window then
        window=nil
      elseif startMenu then
        startMenu=false
      else
        running=false
      end
      render()
    end
  end
end

clear()
center(math.floor(h/2),"NEXUS DESKTOP CLOSED",C.blue)
