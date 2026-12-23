-- NEXUS OFFLINE RESCUE 1.0
-- Run from OpenOS with the mounted installer directory as the first argument:
-- lua /mnt/<floppy>/NEXUS_INSTALL/rescue.lua /mnt/<floppy>/NEXUS_INSTALL
--
-- Repairs NEXUS core files only. It does not format disks, modify user files,
-- write to EEPROM, or make firmware read-only.

local filesystem = require("filesystem")

local source = (...)
if not source or source == "" then
  io.write("Usage: lua rescue.lua <installer-folder>\n")
  io.write("Example: lua rescue.lua /mnt/disk/NEXUS_INSTALL\n")
  return
end

source = source:gsub("/+$", "")
local target = "/home/nexus-os"
local backup = "/home/nexus-os-recovery-backup"

local files = {
  "system/graphics.lua",
  "system/desktop.lua"
}

local function say(s)
  print("[NEXUS RESCUE] " .. tostring(s))
end

local function ensureDir(path)
  if not filesystem.exists(path) then
    local ok, err = filesystem.makeDirectory(path)
    if not ok and not filesystem.exists(path) then
      error("Cannot create " .. path .. ": " .. tostring(err))
    end
  end
end

local function copyFile(from, to)
  if not filesystem.exists(from) then
    error("Missing rescue file: " .. from)
  end
  local parent = filesystem.path(to)
  ensureDir(parent)
  local ok, err = filesystem.copy(from, to)
  if not ok then
    error("Copy failed: " .. from .. " -> " .. to .. ": " .. tostring(err))
  end
end

local function main()
  say("Checking offline installer media...")
  for _, relative in ipairs(files) do
    if not filesystem.exists(source .. "/" .. relative) then
      error("Installer media is incomplete: " .. relative .. " is missing")
    end
  end

  ensureDir(target)
  ensureDir(backup)
  ensureDir(backup .. "/system")

  say("Creating a backup of existing NEXUS core files...")
  for _, relative in ipairs(files) do
    local old = target .. "/" .. relative
    if filesystem.exists(old) then
      copyFile(old, backup .. "/" .. relative)
    end
  end

  say("Restoring NEXUS core files from floppy...")
  for _, relative in ipairs(files) do
    copyFile(source .. "/" .. relative, target .. "/" .. relative)
    say("Restored " .. relative)
  end

  say("Repair complete.")
  say("Backup location: " .. backup)
  say("Restart NEXUS with: lua /home/nexus-bios.lua")
  say("EEPROM and personal files were not changed.")
end

local ok, err = pcall(main)
if not ok then
  say("REPAIR FAILED: " .. tostring(err))
  say("No disk was formatted and EEPROM was not modified.")
end
