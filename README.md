# bloody3d

A 3D modeling and rendering tool for AI agents, with a window where people see what the agents build, written in [Blood](https://github.com/anomalyco/blood). A short script goes in; a watertight model, a preview image and measured facts come out. No Blender.

```
plate = box(4, 2, 0.4)
  | mat("steel", color=(0.55, 0.6, 0.68), metallic=0.9, roughness=0.3)
  | cut(cyl(0.5, 1))
  | cut(cyl(0.25, 1), at=[(-1.4,-0.5,0), (-1.4,0.5,0), (1.4,-0.5,0), (1.4,0.5,0)])
```

## Build

Needs Blood 0.0.23 and Clang 16+ (on Windows also the MSVC build tools).

```sh
blood build --release -o bloody3d.exe
powershell -ExecutionPolicy Bypass -File set-icon.ps1   # Windows: adds the icon
blood test
```

## Use

```sh
bloody3d eval plate.b3d --out plate.glb --out plate.stl --render plate.png   # the script above
bloody3d eval examples/racing_car.b3d --render car.png --view 40,14 --size 1920 --samples 128
bloody3d inspect plate.b3d
bloody3d spec
```

`--samples N` draws the picture with a path tracer: softbox lights, bounced light, reflections, clear coat, softened edges and noise removal, on all CPU cores. 16 is a draft, 64 is good, 128 or more is clean. Without it you get the instant line-art preview. `--view 40,14` puts the camera 40 degrees around from the front and 14 degrees up, and `--focus PART` frames one part.

`spec` prints the whole script language on one page. It has reusable shapes (`def`), lofts, sweeps, engraved text, screw threads, and surface patterns such as carbon weave that add fine detail without triangles. `examples/` has two larger models: `pocket_radio.b3d` for fine detail and `racing_car.b3d` for smooth bodies.

### See it in 3D

Double-click `bloody3d.exe`. A window lists every `.b3d` model in the program's folder and the folders below it, newest first, and shows the newest in 3D on a white studio floor with soft shadows. When an agent saves a change, the picture follows. If a script has a mistake, the window says so and keeps the last good model.

Drag to turn, right-drag or Shift+drag to move, scroll to zoom; or click the picture and use the arrow and Page keys. Click a part's name to hide it or show it again. To look at another folder or one file, use `bloody3d open PATH`, or drop a `.b3d` file on the program.

The same in a browser, with measuring and sections:

```sh
bloody3d view examples/racing_car.b3d              # a local page that reloads when you save the script
bloody3d eval examples/racing_car.b3d --out car.html   # the same viewer and the model in one offline file
```

Turn, move and zoom with mouse, touch or keys; hide or isolate parts; click a part for its size and material; cut a section; measure between two points. **Copy view** gives the camera angle as `--view 40,14`, to hand to an agent or a render. The server listens on this computer only. The picture imitates the path tracer; use `--samples` for the real one.

### Skill for agents

`skills/bloody3d` teaches an agent to use the program well: how to plan a model and let the script check itself, tested recipes for detail, real sizes, screws and 3D-printing gaps, materials, and the light for a product picture. Copy the folder to your agent's skills folder, for Claude Code `~/.claude/skills/` or `.claude/skills/` in a project, and put `bloody3d` on the PATH. `blood test` runs every script in it.

### MCP

```json
{ "mcpServers": { "bloody3d": { "command": "/path/to/bloody3d", "args": ["mcp", "--root", "/path/to/project"] } } }
```

- `eval` runs a script on top of the session's scene and returns facts and a preview. A failed script changes nothing.
- `inspect` returns facts about the current parts.
- `render` returns a path-traced picture of the scene, or a close-up of one part, so the agent can check its own work.
- `export` writes `.b3d` (the script, which the window shows), `.glb`, `.stl`, `.png` or `.html` (3D viewer) files, only inside `--root`. With `samples` the `.png` is path traced.

## Good to know

- Every result is checked before you see it: closed surface, no edge shared by more than two triangles, positive volume. A shape that fails is refused with the script line.
- Shapes that touch only along an edge are refused. Shapes that meet at a single point are not detected.
- STL has no names or materials, and all parts go into one file. GLB keeps both, and is Y-up as glTF requires.
- Numbers have no unit. `.glb` viewers read them as metres, 3D printers read `.stl` as millimetres.
- A cut that misses is accepted and changes nothing. The skill shows how a script can test its own cuts and joints.
- Limits: 200,000 triangles per solid, 256 copies per operation, 4,096 items per list.
- `round=` works on `box`, `cyl` and the end edges of `extrude`; edges made by `cut` or `add` stay sharp in the model, and path-traced pictures only shade them soft.
- `tube` and `sweep` do not notice when a path runs through itself.
- `bevel` and `shell` work on convex solids only; use them before `cut` and `add`. On a shape with rounded edges `shell(t, open=z)` closes up; `half_case` in `skills/bloody3d/references/recipes.md` stays open.
- Quick previews draw glass, glow and patterns as plain color. The window shows glass and glow simply, and leaves out patterns; path-traced pictures and the browser viewer show them.
- The window stands still for a second or two while it opens a large model.
- Not included: image textures, subdivision, STEP/3MF/FBX, drawings, animation.

The syntax follows a subset of [Sculta](https://github.com/wrong-nebula/sculta)'s pipe language. The code here is written from scratch; none of Sculta's is included.
