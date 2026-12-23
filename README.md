# NEXUS OS 3.1

A custom desktop environment for Minecraft OpenComputers / OpenOS.

## Design

- NEXUS BIOS 2.0: filesystem boot manager and basic hardware checks.
- NEXUS Graphics Driver 1.0: safe GPU wrapper, color palette, drawing helpers and hardware information.
- NEXUS Desktop 2.0: responsive desktop, app windows, start menu and keyboard/mouse input.
- NEXUS Installer 2.0: downloads the system into `/home/nexus-os`.

## Install

From OpenOS, download `system/installer.lua` to `/home/installer.lua`, then run:

```sh
lua /home/installer.lua
```

The installer downloads the BIOS and desktop files. Test the BIOS without changing the EEPROM:

```sh
lua /home/nexus-bios.lua
```

## Important

This project uses the OpenComputers GPU API; it does not install Windows-style binary graphics drivers. The NEXUS Graphics Driver is a Lua software layer over the GPU component.

The BIOS file in this repository is a filesystem boot manager. It does not write to the EEPROM or make it read-only. Keep a backup before experimenting with EEPROM boot code.


## OpenSecurity compatibility

NEXUS includes an optional, read-only OpenSecurity component detector. It lists locally attached OpenSecurity-style components in the desktop status panel. It does not read card data or send commands to security devices. The external security system's Servertine server and database are separate projects and are not installed by NEXUS.
