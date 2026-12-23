-- NEXUS OPENSECURITY COMPATIBILITY 1.1
-- Read-only component discovery. No security device is controlled.

local component = require("component")
local M = {}

local function isOpenSecurityType(kind)
  kind = string.lower(tostring(kind or ""))
  return kind:find("os_", 1, true) ~= nil
      or kind:find("opensecurity", 1, true) ~= nil
      or kind:find("security", 1, true) ~= nil
end

function M.scan()
  local devices = {}
  if type(component.list) ~= "function" then
    return devices, "component.list is not available"
  end

  local ok, listing = pcall(function() return component.list() end)
  if not ok or listing == nil then
    return devices, "Could not read the component list"
  end

  local function add(address, kind)
    if isOpenSecurityType(kind) then
      table.insert(devices, {
        type = tostring(kind),
        shortAddress = tostring(address):sub(1, 8)
      })
    end
  end

  local scanOk, scanErr = pcall(function()
    if type(listing) == "function" then
      for address, kind in listing do add(address, kind) end
    elseif type(listing) == "table" then
      for address, kind in pairs(listing) do add(address, kind) end
    else
      error("Unsupported component list format: " .. type(listing))
    end
  end)

  if not scanOk then return {}, tostring(scanErr) end
  table.sort(devices, function(a, b)
    if a.type == b.type then return a.shortAddress < b.shortAddress end
    return a.type < b.type
  end)
  return devices
end

return M
