# Blender workspace

Palladio uses Blender as a companion to the existing property editor. Product renders, vehicle studies, and other objects can live in ordinary `.blend` files; there is no need to create a dummy property. Keep the master scene and a separate working copy for each study.

## Windows setup

Run from the Palladio checkout in PowerShell. The wrapper installs the [pinned Windows x64 release](https://github.com/EL4CTEO/rust-blender-mcp/releases/tag/v0.6.0) under your local app-data directory and checks its SHA-256 digests. It does not require a global npm install or install a Blender extension into your preferences.

```powershell
.\scripts\Start-PalladioBlender.ps1 -Mode Install
.\scripts\Start-PalladioBlender.ps1 -Mode Launch
```

Launch opens a separate Blender session. Open a **copy** of the scene in that window if you want to review it. To connect an MCP client, note the Blender PID printed by Launch and generate a client config in a second terminal:

```powershell
.\scripts\Start-PalladioBlender.ps1 -Mode ClientConfig -BlenderPid 12345
```

Replace `12345` with that session's PID, then add the printed server entry to your MCP client's existing config rather than replacing the whole config. For a different Blender installation pass `-BlenderPath` to Launch and ClientConfig. If the terminal blocks unsigned scripts, review the script before choosing to run it. Do not change machine-wide execution policy.

First check: ask the client to list the scene objects. The launch and serve entry points use local transport only, disable arbitrary Python, and configure the MCP server as read-only. You can still make normal manual edits in Blender. Agent-driven edits, automatic asset sourcing, and browser/Unreal scene sync are not part of this integration. Nothing starts when you launch the existing property editor.

## Pilot evidence

On Windows with Blender 5.3.0 and Rust Blender MCP 0.6.0, a disposable headless Blender session handshook successfully, listed 21 tools, returned the default scene's camera, cube, and light, refused arbitrary Python, and closed cleanly. This checks the bridge, not viewport rendering or connection from a particular interactive MCP client.
