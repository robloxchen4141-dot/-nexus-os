-- NEXUS DESKTOP 4.0
-- RTX PRO visual interface for OpenComputers / OpenOS.
-- OpenSecurity integration is status-only and read-only.

local component = require("component")
local event = require("event")
local graphics = dofile("/home/nexus-os/system/graphics.lua")
local C = graphics.colors()

pcall(function()
  local mw, mh = graphics.maxResolution()
  if mw and mh then graphics.setResolution(mw, mh) end
end)

local securityOK, security = pcall(dofile, "/home/nexus-os/system/opensecurity.lua")
if not securityOK then security = nil end

local running, activeWindow, startOpen = true, nil, false
local mx, my = -1, -1
local gpu = component.gpu

local function size() return graphics.size() end
local function txt(x,y,s,fg,bg) graphics.text(x,y,s,fg or C.white,bg) end
local function inside(x,y,w,h) return mx >= x and mx < x+w and my >= y and my < y+h end
local function safeScan()
  if not security or type(security.scan) ~= "function" then return nil, "Module unavailable" end
  local ok, devices, err = pcall(security.scan)
  if not ok then return nil, tostring(devices) end
  if type(devices) ~= "table" then return nil, tostring(err or "Invalid scan result") end
  return devices, err
end

local function header(w)
  graphics.fill(1,1,w,3,C.panel)
  graphics.fill(1,3,w,1,C.cyan)
  txt(2,1,"◆",C.cyan,C.panel)
  txt(4,1,"N E X U S",C.white,C.panel)
  txt(16,1,"FACILITY EDITION",C.muted,C.panel)
  local tag = "DESKTOP 4.0"
  txt(w-#tag-1,1,tag,C.cyan,C.panel)
  txt(2,2,"RTX PRO VISUAL INTERFACE",C.muted,C.panel)
end

local function footer(w,h)
  graphics.fill(1,h-1,w,2,C.panel)
  graphics.fill(1,h-1,w,1,C.panel3)
  local start = inside(1,h-1,13,2)
  graphics.button(2,h,"START",8,start)
  txt(12,h,"● SYSTEM ONLINE",C.green,C.panel)
  local clock=os.date("%H:%M")
  txt(w-#clock-1,h,clock,C.white,C.panel)
end

local function dashboard()
  local w,h=size()
  graphics.clear(C.background)
  header(w)

  local side=math.max(16,math.min(22,math.floor(w*0.18)))
  graphics.fill(1,4,side,h-5,C.panel)
  txt(2,5,"WORKSPACE",C.cyan)
  txt(2,7,"▸ OVERVIEW",C.white)
  txt(2,9,"APPLICATIONS",C.muted)
  txt(2,11,"SYSTEM MONITOR",C.muted)
  txt(2,13,"NEXUS CORE",C.green)
  graphics.fill(side+1,4,1,h-5,C.panel3)

  local x=side+3
  local usable=w-x-1
  txt(x,5,"WELCOME TO NEXUS",C.muted)
  txt(x,7,"Your system. Your control.",C.white)
  txt(x,8,"Facility Edition / RTX PRO 670000",C.cyan)

  local gap=2
  local cw=math.max(12,math.floor((usable-gap)/2))
  local y1=10
  local ch=4
  local cards={
    {x,y1,cw,ch,"SYSTEM STATUS","ONLINE",C.green,1},
    {x+cw+gap,y1,cw,ch,"GRAPHICS ENGINE","RTX PRO 670000",C.cyan,2},
    {x,y1+ch+1,cw,ch,"HARDWARE","GPU / SCREEN",C.green,3},
    {x+cw+gap,y1+ch+1,cw,ch,"OPENSECURITY","READ-ONLY STATUS",C.yellow,4}
  }
  for _,v in ipairs(cards) do
    local hot=inside(v[1],v[2],v[3],v[4])
    graphics.fill(v[1],v[2],v[3],v[4],hot and C.blueDark or C.panel2)
    graphics.fill(v[1],v[2],v[3],1,hot and C.cyan or C.panel3)
    txt(v[1]+1,v[2]+1,v[5],C.muted)
    txt(v[1]+1,v[2]+2,v[6],v[7])
  end
  footer(w,h)
end

local function windowRect()
  local w,h=size()
  local ww=math.min(66,w-4)
  local hh=math.min(20,h-5)
  return math.floor((w-ww)/2)+1, math.max(2,math.floor((h-hh)/2)), ww,hh
end

local function window()
  if not activeWindow then return end
  local x,y,ww,hh=windowRect()
  graphics.fill(x,y,ww,hh,C.panel)
  graphics.border(x,y,ww,hh,C.cyan)
  graphics.fill(x+1,y+1,ww-2,2,C.panel3)
  txt(x+3,y+1,activeWindow,C.white,C.panel3)
  txt(x+ww-6,y+1,"[X]",C.cyan,C.panel3)

  local line=y+5
  if activeWindow=="CONTROL CENTER" then
    txt(x+3,line,"NEXUS SYSTEM OVERVIEW",C.cyan); line=line+2
    txt(x+3,line,"Core services             RUNNING",C.green); line=line+2
    txt(x+3,line,"Graphics interface        ACTIVE",C.green); line=line+2
    txt(x+3,line,"Desktop                   4.0",C.white)
  elseif activeWindow=="HARDWARE MONITOR" then
    local hw=graphics.hardware()
    txt(x+3,line,"GRAPHICS HARDWARE",C.cyan); line=line+2
    txt(x+3,line,"Adapter: "..tostring(hw.name),C.white); line=line+2
    txt(x+3,line,"Resolution: "..hw.width.." x "..hw.height,C.white); line=line+2
    txt(x+3,line,"Maximum: "..hw.maxWidth.." x "..hw.maxHeight,C.muted); line=line+2
    txt(x+3,line,"Color depth: "..tostring(hw.depth),C.white)
  elseif activeWindow=="ABOUT NEXUS" then
    txt(x+3,line,"NEXUS OPERATING SYSTEM",C.cyan); line=line+2
    txt(x+3,line,"Facility Edition / Desktop 4.0",C.white); line=line+2
    txt(x+3,line,"RTX PRO 670000 visual profile",C.green); line=line+2
    txt(x+3,line,"Powered by OpenComputers GPU",C.muted)
  elseif activeWindow=="OPENSECURITY STATUS" then
    txt(x+3,line,"NEXUS OPENSECURITY 2.0 / READ ONLY",C.cyan); line=line+2
    local status
    if security and type(security.status)=="function" then
      local ok,result=pcall(security.status)
      if ok and type(result)=="table" then status=result end
    end
    if not status then
      local devices,err=safeScan()
      if not devices then
        txt(x+3,line,"Diagnostic: UNAVAILABLE",C.yellow); line=line+2
        txt(x+3,line,tostring(err or "Module unavailable"),C.muted)
      else
        txt(x+3,line,"Detected components: "..#devices,C.white); line=line+2
        if #devices==0 then txt(x+3,line,"No matching component found.",C.yellow) end
        for i=1,math.min(#devices,math.max(0,hh-11)) do
          local d=devices[i] or {}
          txt(x+3,line,tostring(d.category or d.type or "device"),C.green); line=line+1
        end
      end
    else
      txt(x+3,line,"Diagnostic: "..(status.available and "OK" or "ERROR"),status.available and C.green or C.yellow); line=line+1
      txt(x+3,line,"Detected: "..tostring(status.count).."   Card/RFID-type: "..tostring(status.cardReaders),C.white); line=line+2
      if status.error then
        txt(x+3,line,tostring(status.error),C.yellow)
      elseif status.count==0 then
        txt(x+3,line,"No OpenSecurity-compatible components detected.",C.muted)
      else
        for i=1,math.min(#status.devices,math.max(0,hh-12)) do
          local d=status.devices[i]
          txt(x+3,line,tostring(d.category).."  "..tostring(d.shortAddress),C.green)
          line=line+1
        end
      end
    end
  elseif activeWindow=="AUDIO CENTER" then
    txt(x+3,line,"AUDIO DEVICE STATUS",C.cyan); line=line+2
    txt(x+3,line,"Audio component: "..tostring(component.isAvailable("audio")),C.white)
  elseif activeWindow=="SYSTEM SETTINGS" then
    local sw,sh=size()
    txt(x+3,line,"DISPLAY SETTINGS",C.cyan); line=line+2
    txt(x+3,line,"Current resolution: "..sw.." x "..sh,C.white); line=line+2
    txt(x+3,line,"Resolution is managed by the GPU driver.",C.muted)
  end
  txt(x+3,y+hh-2,"Press ESC or click [X] to close",C.muted)
end

local function startMenu()
  if not startOpen then return end
  local w,h=size()
  local mw=math.min(34,w-2)
  local mh=math.min(11,h-3)
  local x,y=2,h-mh-2
  graphics.fill(x,y,mw,mh,C.panel)
  graphics.border(x,y,mw,mh,C.cyan)
  graphics.fill(x+1,y+1,mw-2,1,C.panel3)
  txt(x+3,y+1,"NEXUS APPLICATIONS",C.white,C.panel3)
  local items={"1  Control Center","2  Hardware Monitor","3  About NEXUS","4  OpenSecurity Status","5  Audio Center","6  System Settings","7  Exit Desktop"}
  for i,s in ipairs(items) do
    local yy=y+2+i
    local hot=inside(x+1,yy,mw-2,1)
    if hot then graphics.fill(x+1,yy,mw-2,1,C.blue) end
    txt(x+3,yy,s,hot and C.white or C.muted,hot and C.blue or C.panel)
  end
end

local function render()
  dashboard()
  window()
  startMenu()
end

local function open(name)
  activeWindow=name
  startOpen=false
end

local function touch(x,y)
  local w,h=size()
  if activeWindow then
    local wx,wy,ww=windowRect()
    if y<=wy+2 and x>=wx+ww-7 then activeWindow=nil end
    return
  end
  if startOpen then
    local mh=math.min(11,h-3)
    local top=h-mh-2
    local index=y-(top+3)
    local names={"CONTROL CENTER","HARDWARE MONITOR","ABOUT NEXUS","OPENSECURITY STATUS","AUDIO CENTER","SYSTEM SETTINGS"}
    if index>=1 and index<=6 then open(names[index])
    elseif index==7 then running=false
    else startOpen=false end
    return
  end
  if y>=h-1 and x<=10 then startOpen=true; return end
  local side=math.max(16,math.min(22,math.floor(w*0.18)))
  local x0=side+3
  local usable=w-x0-1
  local cw=math.max(12,math.floor((usable-2)/2))
  if y>=10 and y<=13 and x>=x0 then open("CONTROL CENTER")
  elseif y>=15 and y<=18 and x>=x0 then
    if x>=x0+cw+2 then open("OPENSECURITY STATUS") else open("HARDWARE MONITOR") end
  end
end

render()
while running do
  local name,address,a,b=event.pull()
  if name=="touch" then
    mx,my=a,b
    touch(a,b)
    render()
  elseif name=="mouse_move" or name=="mouseMove" or name=="move" then
    mx,my=a,b
    render()
  elseif name=="key_down" then
    if b==1 then
      if activeWindow then activeWindow=nil
      elseif startOpen then startOpen=false
      else running=false end
      render()
    end
  end
end

graphics.clear(C.background)
graphics.center(math.floor(select(2,size())/2),"NEXUS SESSION CLOSED",C.cyan)
