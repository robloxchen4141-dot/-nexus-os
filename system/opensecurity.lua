-- NEXUS OPENSECURITY COMPATIBILITY 1.0
-- Read-only component discovery for OpenComputers / OpenSecurity.
-- This module never reads card contents or sends commands to security devices.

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
  local ok, iterator = pcall(component.list)
  if not ok or type(iterator) ~= "function" then
    return devices, "Component listing is unavailable"
  end

  local scanOk, scanErr = pcall(function()
    for address, kind in iterator do
      if isOpenSecurityType(kind) then
        table.insert(devices, {
          type = tostring(kind),
          shortAddress = tostring(address):sub(1, 8)
        })
      end
    end
  end)

  if not scanOk then
    return {}, tostring(scanErr)
  end

  table.sort(devices, function(a, b)
    if a.type == b.type then
      return a.shortAddress < b.shortAddress
    end
    return a.type < b.type
  end)

  return devices
end

return M
