# Palladio Studio

Palladio Studio is a local-first design studio for architecture, interiors, products, vehicles, and other 3D studies. The existing property editor remains the home for sites and buildings, with its browser and Unreal workflow unchanged. Blender is a separate workspace for modeling and visual review; the two workspaces do not automatically synchronize scenes.

See the [Blender workspace](docs/BLENDER_WORKSPACE.md) for the local Rust Blender MCP setup.

## Local AI, cleaner workspace and lighting

The new [local AI and rendering guide](docs/LOCAL_AI_AND_RENDERING.md) covers the five tool tabs, Focus view, Draft/Studio/Presentation lighting, and the explicit Windows `Start-PalladioAI.ps1` setup for `gpt-oss:20b`. Real model and native rendering acceptance remain required.

## Run the studio

Use Python 3.11 or newer and a browser with WebGL. From a fresh PowerShell terminal on the existing Windows checkout:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
& "$env:USERPROFILE\Palladio-Studio\scripts\Start-PalladioStudio.ps1"
```

For a new checkout, clone `https://github.com/jcricha007/Palladio-Studio.git` first.
The Windows launcher resolves the repository from its own location, uses the existing
`.palladio/properties.sqlite3`, and creates a SQLite backup before a schema upgrade. It
refuses an occupied port without stopping any other process. Close an older studio server
before starting an updated checkout. Keep the terminal open while using the application.

To start the browser and Unreal together, add `-WithUnreal`. It discovers a complete UE 5.7
installation through Epic's records and opens the most recently updated property. Use
`-UnrealRoot`, `-PropertyId`, `-Port`, `-OllamaPort` or `-LibraryPath` to override those defaults.
If the library is empty, create a property in the browser and launch Unreal in a second
terminal. Unreal remains a developer build requiring Visual Studio C++ and the Windows SDK.

On macOS or Linux, run `python3 -m palladio` from the repository. If the browser does not open automatically, visit [http://127.0.0.1:8765](http://127.0.0.1:8765). Stop the app with Ctrl+C in the terminal. It runs locally with Python's standard library and requires no packages, model downloads, or API keys.

1. Create a property and describe a landscape. Try **a wooded hillside with a clearing in the pines**, **a coastal bluff above the ocean**, or **an open meadow**. Leave the starter pavilion enabled to begin with editable architecture.
2. Drag in the viewport to orbit, Shift+drag to pan, and scroll to zoom. Select an element in the scene list or the viewport to change its size, position, rotation, or material.
3. Change the weather or time in the inspector, or enter a supported prompt such as **set weather to fog**, **set time to 17:30**, **add a wall**, or **use oak** with an element selected. Review the proposed change and click **Apply**.
4. Switch to **Original site** to see the generated terrain and initial atmosphere. Restore an earlier design from **History** or duplicate the property to try a separate design.
5. Close and relaunch the app to reopen the property. The Windows launcher saves revisions in the checkout’s `.palladio/properties.sqlite3`; direct `python -m palladio` uses the current directory. Use `--library PATH` to choose a different database and `--port PORT` if 8765 is occupied.

## Run the Unreal viewport preview on Windows

Use Unreal Engine 5.7 and a Visual Studio C++ toolchain with the Windows SDK. Start the Python workspace from this checkout, open a saved property or create one with the starter pavilion, and leave the server running.

In a second PowerShell window at the repository root, launch the viewport with your most recently updated property:

```powershell
$Property = Invoke-RestMethod 'http://127.0.0.1:8765/api/properties' | Select-Object -First 1
if (-not $Property) { throw 'Create a saved property in the browser first.' }
& .\scripts\Launch-PalladioUnreal.ps1 -UnrealRoot 'C:\Program Files\Epic Games\UE_5.7' -PropertyId $Property.id
```

The launcher compiles the Unreal editor target and starts it in a game window. Pass the same `-Port` as the Python server if you changed the default.

| Control | Action |
| --- | --- |
| 1 | Free flight. WASD moves, the mouse looks around, and Q/E descends or climbs. |
| 2 | Orbit the selected element or the site origin. Move the mouse to orbit and zoom with scroll or W/S. |
| 3 | Walk at eye level. Palladio looks for a clear surface below the camera and falls back to the site entrance. WASD moves and the mouse looks around. |
| Tab | Select the next pavilion element |
| Arrow keys | Move the selected element 0.5 m along the property axes and save a revision |
| B | Toggle the original site and the current design |
| V / Shift+V | Recall the next/previous saved browser camera. |
| K | Save the current downward-looking orbit camera as a new shared view. |
| R | Reload the latest saved revision |

For a round-trip check, select an element, move it once, and verify the new position and revision in the browser after reopening the property. Close and relaunch Unreal with the same ID to check persistence there. If another client edits the property first, the server rejects the stale move. Press **R** to load the new revision before trying again.

For the Windows navigation check:

1. In **Fly**, move with WASD, look around with the mouse, and test Q/E.
2. Press **2**, then **Tab**. Orbit the newly selected element and zoom in and out. Press **B** and verify the orbit moves to the original site center.
3. Switch back to the design and fly over open ground by the pavilion entrance. Press **3**. Walk through the open entrance and into a wall to check that the wall stops movement. Walk outside onto sloping terrain, then press **1** to fly again.
4. Move an element while orbiting it. The orbit should follow it after the save and the browser should show the new revision.

The native preview now requests Lumen GI/reflections, virtual shadows, volumetric fog and daylight exposure. Materials still use solid/per-face colours and coarse procedural finishes. Native compilation and visual acceptance of this lighting upgrade remain required; richer assets, physical glass and a packaged Windows build are follow-up work.

## Check the five-PR architecture stack

From an isolated checkout of its reviewed commit, run `scripts/Check-PalladioArchitecture.ps1`
with `-ExpectedHead` set to the full commit hash. It runs Python/Node checks and the UE 5.7
build, then prepares a separate test property. Add `-Open` to launch the walkthrough on port
8877; results and the fixture live under `%LOCALAPPDATA%\Palladio\checks`. Your working
property library is not used. `-SkipUnreal` is an explicit browser-only alternative.
See [the acceptance walkthrough](docs/ARCHITECTURE_ACCEPTANCE.md) for observations to record.

## Current scope

This development stack adds portable property snapshots, layout sets, gable/hip/shed roofs,
connected room grids, terrain-anchored planting, finish palettes, saved browser cameras,
PNG/OBJ presentation export, persistent design jobs, and local-model outlines with reviewed
step application. The next five-PR stack adds keyed wall openings, fitted foundations,
editable pool/pond geometry, shared native saved cameras and cancellable job planning.
Each job Apply saves the scene and its checkpoint atomically; no next
step runs unattended. The Unreal developer preview shares saved geometry and edits.
Viewport PNG downloads distinguish an unsaved preview from a saved scene in the
button label, filename, and status. If the property, revision, or preview changes
while encoding, no stale image is downloaded. OBJ export remains revision-bound
to the saved scene.

See [the five-PR series](docs/ARCHITECTURE_NEXT.md), [the merged ten-PR series](docs/STUDIO_NEXT.md) for limits and merge order, and
[the roadmap](docs/ROADMAP.md) for merged versus stacked progress. PBR textures, arbitrary
floor-plan editing, richer assets/weather, native job controls and packaged Windows delivery
remain ahead. Merge status does not establish Windows or real-model acceptance.

## Develop

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
& "$env:USERPROFILE\Palladio-Studio\scripts\Validate-Palladio.ps1"
```

This records the checkout, local test results and console output under `.palladio/checks`.
Node.js is required for JavaScript checks. Add `-BuildUnreal` to compile UE 5.7, or
`-BrowserSmoke` to run the rendered workflow when Playwright and Chromium are already
installed. These optional checks are reported separately; no downloads or hosted CI are
started. `-ExpectedHead` rejects accidentally testing a different commit.

Use **Studio diagnostics → Check running studio** to verify the active build and library.
`py -m palladio.diagnostics --library PATH --backup` makes a checked SQLite
backup of the active library, including revision history and design jobs. Use
the database path shown in Studio Diagnostics (or the launcher's Library line).
This copies the database only; reusable assets and the elevation cache are
separate sibling directories. Backups appear only after the copy passes its
integrity check. Transfer snapshots and duplicates carry the saved design, not
design-job progress or earlier revisions.

| Path | Responsibility |
| --- | --- |
| `palladio/scene.py` | Procedural site generation, element definitions, and validated scene commands |
| `palladio/store.py` | Local property library, immutable baselines, and transactional revisions |
| `palladio/agent.py` | Built-in deterministic prompt adapter |
| `palladio/local_agent.py` | Local Ollama transport, planner contract, bounded context and strict proposal validation |
| `palladio/terrain.py` | Elevation-grid and source-metadata validation |
| `palladio/sites.py` | U.S. address lookup, USGS elevation sampling, and immutable download cache |
| `palladio/__main__.py` | Loopback application server and JSON interface |
| `palladio/web/` | Property workspace, inspector, and WebGL renderer |
| `palladio/unreal.py` | Scene projection from local metres and Y up into Unreal centimetres and Z up |
| `unreal/` | Native viewport, navigation, and revision-aware element moves |

[Design roadmap](docs/ROADMAP.md)

## Build a room, garage, or furnished space

The **Assemblies** inspector adds configurable room and garage shells, a dining set,
and a lounge set. Start with a blank property to avoid overlapping the starter pavilion.

1. Choose an assembly and set its width, depth, height, position, rotation and material.
2. Click **Preview assembly**. The added geometry is temporary until **Apply**; **Discard**
   returns to the saved property. Changing a field or property also clears the proposal.
3. Apply once to save all generated pieces in one revision. Each piece then appears in
   the scene list. Part name/material/finish edits remain overrides; detach the group before
   editing individual geometry or removing an individual part.
4. Press **R** in the Unreal preview to load the saved pieces. The same IDs, positions,
   dimensions and materials are projected into Unreal. Use history to restore the entire
   addition, or duplicate the property before experimenting.

Try `add a room`, `add a garage`, `add a dining set`, or `add a lounge set` in the prompt
field for default-size previews. These are deterministic commands, not a connected AI model.

Shell width/depth describe the outside walls, and height is the clear wall height above a
0.15 m slab. Position Y is the slab bottom. Roofs overhang 0.2 m on each side. The front
(+Z before rotation) has an open doorway, the rear has a glazed window opening. The garage
entry is 2.8 × 2.5 m. Furniture width/depth describes its footprint; height is its tallest part.
Placement does **not** snap to terrain or avoid existing objects. Use the flat site origin
or set the elevation deliberately. New assemblies retain their parameters. Use the Selected assembly controls to regenerate
the group, or explicitly detach it for independent geometry edits. These schematic box models do not establish structural,
accessibility, planning, energy, or building-code compliance.

Developer verification:

```powershell
py -m unittest discover -s tests -v
node tests/test_assembly_ui.cjs
```

The Node check uses a small DOM/viewport test double to check preview state and edit flows.
It is not a substitute for browser rendering or Windows Unreal acceptance.

## Create a property from a real U.S. location

1. Choose **New property → Real U.S. location** and name the property. Enter latitude and
   longitude, or use **Look up address** and explicitly select a matching U.S. street address.
   Check the coordinates before proceeding. Address matches are approximate.
2. Set the site width from 20 to 256 metres and click **Preview terrain**. Try latitude
   `35.6`, longitude `-82.6`, width `128` for a Blue Ridge reference site. Orbit the preview
   and inspect its elevation range and source details.
3. Click **Create property** to save that exact grid as the original site. Changing the
   coordinates or width clears the preview and requires another download or cache lookup.
4. Add architecture using the existing tools. Use **Site source** in the inspector to see
   the recorded coordinates, sample spacing, source tiles, and acquisition time. Open the
   same property in Unreal using the Windows launcher above.
5. Restart Palladio without a network connection and reopen the saved property. Its terrain
   and source details live in the property database and need no further downloads.

Address lookup sends the address to the [U.S. Census geocoder](https://geocoding.geo.census.gov/geocoder/Geocoding_Services_API.html).
Terrain preview sends coordinates to the [USGS 3DEP elevation service](https://elevation.nationalmap.gov/arcgis/rest/services/3DEPElevation/ImageServer).
Neither service requires an API key. Downloaded terrain uses a 17 × 17 grid in a local
metre-based frame. A 128 m site has 8 m sample spacing. Source pixel resolution and the
studio's sample spacing are separate quantities. The source tile names and service-reported
pixel sizes are retained. The vertical datum must be verified against the listed source
tiles before using heights for measured design work.

Downloads are cached beside the database, by default in `.palladio/properties-sites`.
Repeating a preview for the same coordinates and width reuses the cache. **Download fresh
elevation** acquires a new snapshot while preserving any previously reviewed snapshot.
Previewing creates no property. **Cancel request** ignores a late reply, though the server
may finish caching the download. Missing or invalid coverage produces an error without
saving a partial property. This increment provides bare ground relief. Buildings, parcel
boundaries, aerial textures, vegetation inference, and direct GeoTIFF import remain future work.

For Windows acceptance, create the Blue Ridge reference above, edit its atmosphere, compare
**Original site**, duplicate it, and reopen it after restarting offline. Check the same
property in Unreal. Also preview a location and cancel before creating it, confirming that
the property list is unchanged. Run the Python and Node checks from **Develop** before
testing the live provider or viewport.

## Import an elevation grid

Choose **New property → Import elevation grid** and upload a prepared JSON file. Try
[`examples/elevation-grid.json`](examples/elevation-grid.json) first. It contains synthetic
elevations for testing the workflow. After saving, the property is available in both
viewports through the usual launch commands.

Use an odd square grid of 3–129 samples per side with uniform spacing in metres and a
20–256 m span. Write elevations in metres, row by row from north to south, with columns
running west to east. Record the centre latitude and longitude in decimal degrees and
identify the source dataset and vertical datum. The centre sample becomes local zero
height, with +X east and +Z south in the studio. Source metadata and original relief are
saved with the property. The import expects a grid already projected onto a local
metre-based plane.

Imported properties start with bare terrain. Place buildings manually using the local
height of the ground. Use **Real U.S. location** for direct elevation downloads. Direct
GeoTIFF import and inferred vegetation and surroundings are later steps.

## Local agent and in-app model switching

The **Agent** panel keeps **Built-in commands** available without any AI runtime. Choose
**Local Ollama** to use a separately installed, running Ollama server on this computer.
The browser never installs models or sends prompts to a hosted API. The explicit Windows
`Start-PalladioAI.ps1` launcher installs and checks the selected local model; alternatively
install a chat model yourself using [Ollama's documentation](https://docs.ollama.com/quickstart).
For a strict offline runtime, disable Ollama cloud features (`OLLAMA_NO_CLOUD=1`) and restart
Ollama; see [Ollama's FAQ](https://docs.ollama.com/faq). Palladio additionally rejects cloud
names/remote aliases and requires local weight metadata before sending scene context.

1. Start Palladio normally and open a property. Choose **Local Ollama**, click **Refresh
   models**, and explicitly choose an installed model. Switch models in the same selector
   whenever you want; the last local model choice is remembered by this browser.
2. Select a scene element and try `Make the selected wall 4 metres wide and use oak`, or
   try `Add a 6 by 8 metre garage at x 15, z 0; leave existing objects alone`.
3. Click **Preview request**. Read the proposal, inspect its validated commands and temporary
   scene, then **Apply** or **Discard**. A response with no commands is informational and
   cannot be applied. Unsupported or invalid plans fail without saving anything.
4. Confirm Apply advances History once. Restore the previous revision to undo the whole
   batch. In the separate Unreal viewport, press **R** to load the committed result.
5. Change provider, model, prompt, selection or property to discard a pending proposal.
   **Cancel** discards the browser request and prevents a late result from being applied;
   it does not guarantee the model runtime stops generating immediately.

The connection is fixed to `127.0.0.1:11434`; use `py -m palladio --ollama-port 11435`
for another local port. There is intentionally no arbitrary remote endpoint field.
An unavailable runtime leaves manual editing and Built-in commands usable. Only one model
request runs at a time; retry after the prior request finishes if the app reports busy.
The transport uses a 120-second socket inactivity timeout, not an absolute job deadline.

### What this increment actually does

A replaceable planner receives the prompt, current revision, selection, environment,
material/assembly catalogs, and a bounded scene excerpt (up to 40 elements, selected first,
then nearby). Optional name/type filtering narrows that excerpt. Up to eight linked group
summaries and twelve terrain layers are included within its character budget; imported mesh
geometry is summarized. A selected reference carries its saved design cues. It returns schema-constrained JSON, not executable code. Every command is
checked against the allowlist and existing scene validators on a private copy. Only explicit
Apply uses the existing revision-checked transaction. A concurrent edit invalidates the
proposal rather than overwriting it. Existing-object edits can target only IDs included in
the supplied excerpt. Full-scene reasoning is not promised; context is character-bounded,
not token-counted, so a runtime may still truncate an unusually large/non-ASCII request.

Supported commands: add/update/remove simple elements, add supported assemblies,
resize/place/copy/remove visible groups, edit finishes, add/toggle/remove visible terrain
layers, and change atmosphere. A proposal can contain at most 12 commands. Newly added objects
cannot be referred to by ID later in the same proposal. Model-generated geometry uses the
same schematic assets as manual editing, not photorealistic generation. Selected reference images are supported by local vision models. Shell execution, arbitrary
Python, filesystem tools, automatic saves, model installation, autonomous jobs and a native
Unreal agent panel are not included. Browser model selection does not change the
renderer. A model can still misunderstand intent, so inspect the preview before applying.

No default model is imposed. Gemma/Ministral candidates can be compared after installing
compatible Ollama models; quality, latency and VRAM alongside Unreal need measurement on the
Windows workstation. The adapter requests model unloading after each reply (`keep_alive: 0`)
to avoid keeping switched models resident, at the cost of cold-start latency. That does not
guarantee a model fits in available VRAM during generation.

Developer checks (no hosted CI required):

```powershell
py -m unittest discover -s tests -v
node tests/test_assembly_ui.cjs
node tests/test_agent_ui.cjs
```

Agent tests use a fake loopback Ollama server to verify model switching, wire payloads,
remote-model rejection, malformed output, stale revisions, atomic edits, timeout errors and
no-save previews. DOM tests cover controls and late-response cancellation. These tests do
not benchmark real model quality, Windows/Unreal performance, or browser rendering.

## Linked assemblies and ground placement

New assemblies retain their generator parameters and child IDs. Select any saved part to
open **Selected assembly**. Preview a resize, rotation or move, then Apply. Room and garage
controls include door/window width and height and window sill elevation. Individual name
and material changes remain overrides through regeneration. Use **Preview detach into
pieces** before changing an individual part's geometry. Earlier properties remain ungrouped.

**Preview placement on ground** sets the assembly base to the highest terrain point beneath
its rotated footprint plus the chosen offset. The query clips the renderer's triangles to
the footprint. Preview notes report buried or unsupported areas; foundations and overlap
resolution are not generated. Copy uses the displayed X/Y/Z as the new location. Group
removal, detachment, copy and placement share Preview/Apply and revision restore.

Unreal arrow moves now target the selected part's whole assembly. Rebuild the native viewer
from this checkout before testing. Local checks include `node tests/test_tools_ui.cjs` in
addition to the existing suites. Windows compilation and interactive acceptance remain
required: resize a garage, change one part's material, place it on a sloped site, copy it,
restore history and reopen in both viewers.

## Terrain layers and additional assemblies

The assembly catalog now includes straight stairs, paths/terraces and raised planters.
Stairs retain their step count and regenerate linked treads; these schematic stairs do not
establish building-code compliance. Paths and planters are editable block assemblies.
Place them explicitly using the selected assembly's ground-placement controls.

Open **Terrain design layers** to preview raising/lowering ground or flattening it toward a
local height. Flattening has a flat inner region and a blended outer edge. A layer radius
must be at least the terrain sample spacing. Enable/disable or remove individual layers,
or restore all original ground while retaining buildings. Preview/Apply and history work
as before. Terrain edits preserve the acquired source data and do not move architecture.
Existing procedural trees follow the changed ground. Native reload and Original site switch
now rebuild the appropriate collision surface and scenery.

Acceptance: add two terrain layers, toggle the first, preview a stair and terrace, restore
original ground, then restore a prior revision. Verify both views and walking collision in
Unreal after rebuilding. Arbitrary roofs, planted vegetation, water and fine landscape
assets remain later increments.

## Reusable assets and finishes

Open **Reusable assets**, enter a name, choose `examples/bench.obj`, choose metres and
import. OBJ input must have triangular faces (up to 4,096 triangles / 8,192 vertices).
The units selector supports metres, centimetres, millimetres and inches. Material-file
references are ignored; no files or URLs named inside an OBJ are opened. GLTF, FBX and
texture maps are not included. Import does not add anything to a property until you preview
placement and Apply.

Capture a selected object or its whole linked assembly to reuse its current geometry and
colours. Captured assets are flattened meshes, so they do not retain generator parameters.
Export a Palladio asset JSON file to transfer it to another local library. Asset packets
live beside the property database; inserted instances also embed their geometry so a missing
library packet cannot break an existing property. Capture has the same complexity limits.

**Surface finish** previews custom colours or coarse procedural wood grain, including grain
spacing and direction. Imported per-face colours can be retained or replaced. Group-part
finishes survive parameter edits. Reset returns to the base material/source colours. Both
views receive the same triangle geometry and colours; this is not a PBR texture workflow.
Roughness maps, image textures, high-detail streaming and richer atmosphere remain open.

Local checks now also include `node tests/test_assets_ui.cjs` and `node tests/test_mesh.cjs`.
Windows acceptance: import the sample bench, place/rotate it, capture a room, export/reimport
its packet, change a part to wood, resize the group, restore history and reopen offline.
Rebuild Unreal and verify imported silhouettes, finish colours, selection and collision.

## Reference board and broader agent edits

Open **Reference board**, choose a PNG/JPEG photo or sketch (up to 10 MB), name it and describe
the cues you want to use. **Preview adding image**, then **Apply** saves a bounded JPEG copy
with the property. The browser limits its longest side to 1024 pixels and strips file
metadata; the original file is unchanged. The server checks format headers, dimensions and
size (500 KB / 2048 pixels maximum). This is header validation, not a complete image decoder.
Keep up to six references; name/cue edits, removal and history restore are revisioned.

Select a saved image and check **Use selected image for the next agent preview**. Choose a
local Ollama vision model. Try “Use the timber colour from this reference on the selected
wall; preserve its size,” then inspect every command before Apply. A text-only or remote
model is rejected before sending scene content/images. Only the selected image is sent;
its cues remain text evidence. Uncheck it to return to text-only or Built-in commands.
The HTTP interface accepts up to two selected references; the current browser chooses one.

Use **Context filter** for a name/type such as “garage” to narrow a large property. The current
selection is always included. Whole-group tools use explicit group IDs and affect every
linked part; the supplied group summary states the part count. Omitted groups/layers cannot
be edited by the model. Ground/footprint warnings accompany previews. Group detachment,
raw mesh generation, reference-board edits and asset-file access remain manual operations.
The planner is still one bounded proposal, not a long autonomous job or a photo-to-CAD tool.

The adapter follows Ollama's [vision request format](https://docs.ollama.com/capabilities/vision)
and checks [reported model capabilities](https://docs.ollama.com/api-reference/show-model-details).
Wire tests use a fake local runtime; actual model interpretation, latency and VRAM with Unreal
still need evaluation on Windows. Photos do not establish exact dimensions.

Run all dependency-free checks from a fresh PowerShell terminal after checking out the stack:

```powershell
Set-Location (Join-Path $env:USERPROFILE 'Palladio-Studio')
& .\scripts\Validate-Palladio.ps1
```

The optional rendered check uses temporary properties and a fake model. Install Playwright
and its Chromium browser separately, then run `py tests/browser_smoke.py` or pass
`-BrowserSmoke` to the validation script. It covers group resize, finish/terrain edits, OBJ
placement, image normalization, a vision proposal, Apply and reopen. It could not run in the
development environment because Chromium's startup socket was blocked; it is not recorded
as passing. Windows acceptance must also rebuild Unreal, verify mesh placement/collision,
exercise history restore and test a real local vision model.

[Next studio development series and acceptance notes](docs/STUDIO_NEXT.md)

Use **Transfer property** in the library sidebar to export a saved snapshot or import one
as a new property. Placed assets and reference images travel with the snapshot.
