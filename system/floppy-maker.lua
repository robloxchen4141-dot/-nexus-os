-- NEXUS FLOPPY BUILDER 1.0
-- Called by the online installer after NEXUS files have downloaded.

local filesystem = require("filesystem")

local function say(s) print("[NEXUS FLOPPY] " .. tostring(s)) end
local function trim(s) return (s or ""):match("^%s*(.-)%s*$") end

local function writeText(path, content)
  local f, err = io.open(path, "wb")
  if not f then error("Cannot write " .. path .. ": " .. tostring(err)) end
  local ok, why = f:write(content)
  f:close()
  if not ok then error("Write failed: " .. tostring(why)) end
end

local function copy(from, to)
  if not filesystem.exists(from) then error("Missing source file: " .. from) end
  local ok, err = filesystem.copy(from, to)
  if not ok then error("Copy failed: " .. tostring(err)) end
end

local function main()
  say("Checking mounted storage...")
  local candidates = {}
  for proxy, mountPath in filesystem.mounts() do
    if type(mountPath) == "string" and mountPath:match("^/mnt/") then
      local ok, total, used, readOnly = pcall(function()
        return proxy.spaceTotal(), proxy.spaceUsed(), proxy.isReadOnly()
      end)
      if ok then
        local free = total - used
        table.insert(candidates, {path=mountPath:gsub("/+$",""), total=total, free=free, readOnly=readOnly})
      end
    end
  end

  if #candidates == 0 then
    say("No mounted removable storage found. Insert a writable floppy and run the installer again.")
    return
  end

  print("Mounted /mnt storage:")
  for _, d in ipairs(candidates) do
    print(string.format("  %s | total %.0f KB | free %.0f KB | %s",
      d.path, d.total / 1024, d.free / 1024, d.readOnly and "READ ONLY" or "WRITABLE"))
  end
  print("Enter the floppy mount path shown above, or press ENTER to skip:")
  local selected = trim(io.read())
  if selected == "" then say("Floppy creation skipped."); return end

  local chosen
  for _, d in ipairs(candidates) do
    if d.path == selected then chosen = d break end
  end
  if not chosen then error("That mount path was not in the list.") end
  if chosen.readOnly then error("Selected disk is read-only. Nothing was written.") end

  local folder = chosen.path .. "/NEXUS_INSTALL"
  if filesystem.exists(folder) then
    print(folder .. " already exists. Files with matching names will be replaced. Continue? (YES)")
    if trim(io.read()) ~= "YES" then say("Cancelled; existing disk contents were left unchanged."); return end
  end

  local needed = {
    {"/home/nexus-bios.lua", folder .. "/bios.lua"},
    {"/home/installer.lua", folder .. "/installer.lua"},
    {"/home/nexus-os/system/graphics.lua", folder .. "/system/graphics.lua"},
    {"/home/nexus-os/system/desktop.lua", folder .. "/system/desktop.lua"},
    {"/home/nexus-os/system/opensecurity.lua", folder .. "/system/opensecurity.lua"},
    {"/home/nexus-os/system/rescue.lua", folder .. "/system/rescue.lua"}
  }

  local estimated = 0
  for _, item in ipairs(needed) do
    if not filesystem.exists(item[1]) then error("Missing NEXUS file: " .. item[1]) end
    estimated = estimated + filesystem.size(item[1])
  end
  if estimated + 12000 > chosen.free then
    error(string.format("Not enough free space. Need about %.0f KB; available %.0f KB.",
      (estimated + 12000) / 1024, chosen.free / 1024))
  end

  filesystem.makeDirectory(folder .. "/system")
  for _, item in ipairs(needed) do
    copy(item[1], item[2])
    say("Copied " .. item[2]:gsub(folder .. "/", ""))
  end

  local offline = [=[
-- NEXUS OFFLINE INSTALLER 1.0
local fs = require("filesystem")
local root = (... and ... ~= "") and (...) or "/mnt"
root = root:gsub("/+$", "")
local source = root
if not fs.exists(source .. "/system/desktop.lua") then
  print("[NEXUS OFFLINE] Use: lua portable-install.lua /mnt/XXX/NEXUS_INSTALL")
  return
end
local files = {
  {"bios.lua", "/home/nexus-bios.lua"},
  {"system/graphics.lua", "/home/nexus-os/system/graphics.lua"},
  {"system/desktop.lua", "/home/nexus-os/system/desktop.lua"},
  {"system/opensecurity.lua", "/home/nexus-os/system/opensecurity.lua"},
  {"system/rescue.lua", "/home/nexus-os/system/rescue.lua"}
}
fs.makeDirectory("/home/nexus-os/system")
for _, item in ipairs(files) do
  local from, to = source .. "/" .. item[1], item[2]
  if not fs.exists(from) then error("Missing offline file: " .. from) end
  local parent = fs.path(to)
  fs.makeDirectory(parent)
  local ok, err = fs.copy(from, to)
  if not ok then error("Copy failed: " .. tostring(err)) end
  print("[NEXUS OFFLINE] Installed " .. item[1])
end
print("[NEXUS OFFLINE] Complete. Test with: lua /home/nexus-bios.lua")
print("[NEXUS OFFLINE] EEPROM was not changed.")
]=]
  writeText(folder .. "/portable-install.lua", offline)
  writeText(folder .. "/README.txt",
    "NEXUS OS OFFLINE INSTALLER\n\n" ..
    "1. Insert this floppy into a PC running OpenOS.\n" ..
    "2. Find its mount path with: mount\n" ..
    "3. Run: lua " .. folder .. "/portable-install.lua " .. folder .. "\n" ..
    "4. Test: lua /home/nexus-bios.lua\n\n" ..
    "REPAIR: lua " .. folder .. "/rescue.lua " .. folder .. "\n" ..
    "Repair backs up existing NEXUS core files before replacing them.\n" ..
    "No formatting or EEPROM writing is performed.\n")
  say("Portable installer and rescue utility copied to " .. folder)
end

local ok, err = pcall(main)
if not ok then say("FAILED: " .. tostring(err)) end
