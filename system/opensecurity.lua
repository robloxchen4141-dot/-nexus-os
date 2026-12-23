-- NEXUS OPENSECURITY COMPATIBILITY 2.0
-- Passive diagnostics only. This module never reads, writes, clones,
-- authenticates, or changes RFID/card credentials or security devices.

local component = require("component")
local M = { version = "2.0", mode = "READ ONLY" }

local function lower(value)
  return string.lower(tostring(value or ""))
end

local function classify(kind)
  local s = lower(kind)
  if s:find("card",1,true) or s:find("rfid",1,true) then return "CARD / RFID DEVICE" end
  if s:find("biometric",1,true) or s:find("finger",1,true) then return "BIOMETRIC DEVICE" end
  if s:find("keypad",1,true) or s:find("keypad",1,true) then return "KEYPAD DEVICE" end
  if s:find("reader",1,true) then return "READER DEVICE" end
  if s:find("security",1,true) or s:find("os_",1,true) or s:find("opensecurity",1,true) then return "SECURITY COMPONENT" end
  return nil
end

local function makeEntry(address, kind)
  local category = classify(kind)
  if not category then return nil end
  local fullAddress = tostring(address or "unknown")
  return {
    type = tostring(kind or "unknown"),
    category = category,
    shortAddress = fullAddress:sub(1,8),
    addressSuffix = fullAddress:sub(-4)
  }
end

function M.scan()
  local devices, seen = {}, {}
  if type(component.list) ~= "function" then
    return devices, "OpenComputers component API is unavailable"
  end

  local ok, listing = pcall(component.list)
  if not ok then return devices, "Could not query component API: " .. tostring(listing) end
  if listing == nil then return devices, "Component API returned no listing" end

  local function add(address, kind)
    local entry = makeEntry(address, kind)
    if entry then
      local key = entry.shortAddress .. ":" .. entry.type
      if not seen[key] then
        seen[key] = true
        devices[#devices+1] = entry
      end
    end
  end

  local scanOK, scanErr = pcall(function()
    if type(listing) == "function" then
      for address, kind in listing do add(address, kind) end
    elseif type(listing) == "table" then
      for address, kind in pairs(listing) do add(address, kind) end
    else
      error("Unsupported listing type: " .. type(listing))
    end
  end)

  if not scanOK then return {}, "Component scan failed: " .. tostring(scanErr) end

  table.sort(devices, function(a,b)
    if a.category == b.category then return a.type < b.type end
    return a.category < b.category
  end)
  return devices
end

function M.status()
  local devices, err = M.scan()
  local result = {
    version = M.version,
    mode = M.mode,
    available = err == nil,
    count = #devices,
    cardReaders = 0,
    otherDevices = 0,
    devices = devices,
    error = err
  }
  for _, device in ipairs(devices) do
    if device.category == "CARD / RFID DEVICE" or device.category == "READER DEVICE" then
      result.cardReaders = result.cardReaders + 1
    else
      result.otherDevices = result.otherDevices + 1
    end
  end
  return result
end

return M
