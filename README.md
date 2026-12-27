<p align="center">
  <picture>
    <source media="(prefers-reduced-motion: reduce)" srcset="docs/hero-still.webp">
    <img src="docs/hero.webp" width="100%" alt="The name BLOODY3D in solid white letters on a black mirror floor, with a red racing car in front. The camera swings slowly around them.">
  </picture>
</p>

<h1 align="center">bloody3d</h1>

<p align="center">
  <b>A 3D workshop for AI agents.</b><br>
  A short script goes in. A solid model, its measurements and a studio picture come out.
</p>

<p align="center">
  <a href="#install">Install</a> &nbsp;·&nbsp;
  <a href="#use">Use</a> &nbsp;·&nbsp;
  <a href="#watch-it-in-3d">Window</a> &nbsp;·&nbsp;
  <a href="#skill">Skill</a> &nbsp;·&nbsp;
  <a href="#mcp">MCP</a> &nbsp;·&nbsp;
  <a href="#good-to-know">Good to know</a>
</p>

<br>

## What it is

bloody3d lets a coding agent build real 3D objects. The agent writes a few lines of text. The program turns them into closed solids, measures every part and draws them with real light, while you watch the model in a window on your desktop or in a browser.

You get `.glb` files for games and web pages, `.stl` files for 3D printers, and `.png` pictures. It is one small program, written in [Blood](https://github.com/anomalyco/blood), and it does not need Blender.

<table>
<tr>
<td width="25%"><img src="docs/write.webp" width="100%" alt="A white page with the solid words BOX, CUT and MAT"></td>
<td width="25%"><img src="docs/check.webp" width="100%" alt="A steel bolt with a red nut on its thread"></td>
<td width="25%"><img src="docs/light.webp" width="100%" alt="A chrome, a red and a white ball that reflect each other"></td>
<td width="25%"><img src="docs/watch.webp" width="100%" alt="A red cube coming out of a computer screen"></td>
</tr>
<tr>
<td valign="top"><b>Write</b><br>The whole language fits on one page: shapes, cuts, lofts, threads, text, materials.</td>
<td valign="top"><b>Check</b><br>Every solid is closed and measured. A bad shape is refused with its line number.</td>
<td valign="top"><b>Light</b><br>A path tracer draws metal, glass, lacquer and glow in a studio.</td>
<td valign="top"><b>Watch</b><br>A window shows the model in 3D and follows every save.</td>
</tr>
</table>

The models on this page were built and drawn with bloody3d.

<br>

## Script in, solid out

<table>
<tr>
<td width="50%">

```
_bore = cyl(23, 90, segs=64)
  | mat("red", color=(0.5, 0.01, 0.01), coat=1)

cube = box(80, 80, 80, round=6)
  | mat("white", color=(0.7, 0.7, 0.69))
  | cut(_bore)
  | cut(_bore | rot(90, 0, 0))
  | cut(_bore | rot(0, 90, 0))
```

</td>
<td width="50%">
  <picture>
    <source media="(prefers-reduced-motion: reduce)" srcset="docs/cube-still.webp">
    <img src="docs/cube.webp" width="100%" alt="The result: a white cube with three red bores, turning on a black mirror floor">
  </picture>
</td>
</tr>
</table>

The program answers with one line of facts for each part, which an agent can check:

```json
{"part":"cube","watertight":true,"size":[80,80,80],"min":[-40,-40,-40],"max":[40,40,40],
 "volume":243690.718509,"area":42639.256615,"triangles":1848,"materials":["white","red"]}
```

**[Turn this cube yourself](docs/cube.stl)** in GitHub's 3D viewer. It is the `.stl` file that the script wrote.

<br>

## Install

**Let your agent do it.** Paste this into Claude Code, Codex, Cursor or any other agent with a terminal:

```text
Install bloody3d from https://github.com/sylvanismm/bloody3d.
Follow "Steps for agents" in its README. If a check fails, stop and tell me.
Then read skills/bloody3d/SKILL.md and build me a small desk lamp.
```

### Steps for agents

Run the block for your system from top to bottom and skip what is already there. Use Blood **0.0.23** exactly: this project is pinned to that version, and the installer would take the newest one otherwise. The first build takes a few minutes.

| System | State |
|---|---|
| Windows 10 and 11 | Everything works. Tested on Windows 11. |
| Linux x86-64 | Builds and passes all tests on Ubuntu 26.04. There is no desktop window yet; use `bloody3d view` in a browser. |
| macOS 15 on Apple Silicon | Should build, but nobody has tried it yet. |

<details open>
<summary><b>Windows 10 and 11</b> (PowerShell)</summary>

```powershell
# 1. Git, Clang and Microsoft's C++ build tools
winget install -e --id Git.Git
winget install -e --id LLVM.LLVM
winget install -e --id Microsoft.VisualStudio.2022.BuildTools --override `
  "--wait --passive --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended"

# 2. Blood 0.0.23, for your user only
irm https://raw.githubusercontent.com/anomalyco/blood/HEAD/tools/install/install.ps1 `
  -OutFile install-blood.ps1
powershell -ExecutionPolicy Bypass -File install-blood.ps1 -Version 0.0.23

# 3. bloody3d. The first line makes the new programs known in this terminal.
$env:Path += ";$env:ProgramFiles\Git\cmd;$env:LOCALAPPDATA\Programs\Blood\bin"
git clone https://github.com/sylvanismm/bloody3d
cd bloody3d
blood pkg fetch
blood build --release -o bloody3d.exe
powershell -ExecutionPolicy Bypass -File set-icon.ps1      # adds the icon

# 4. Put it on the PATH and give the skill to Claude Code
Copy-Item bloody3d.exe "$env:LOCALAPPDATA\Microsoft\WindowsApps"
New-Item -ItemType Directory -Force "$HOME\.claude\skills" | Out-Null
Copy-Item -Recurse -Force skills\bloody3d "$HOME\.claude\skills"
```

</details>

<details open>
<summary><b>Linux and macOS</b></summary>

```sh
# 1. Git, curl and Clang 16 or newer
sudo apt install git curl clang        # Debian, Ubuntu. On macOS: xcode-select --install

# 2. Blood 0.0.23, for your user only
curl -fsSLO https://github.com/anomalyco/blood/raw/HEAD/tools/install/install.sh
sh install.sh --version 0.0.23
export PATH="$HOME/.local/bin:$HOME/.blood/bin:$PATH"

# 3. bloody3d
git clone https://github.com/sylvanismm/bloody3d
cd bloody3d
blood pkg fetch
blood build --release -o bloody3d

# 4. Put it on the PATH and give the skill to Claude Code
mkdir -p ~/.local/bin ~/.claude/skills
cp bloody3d ~/.local/bin/
cp -r skills/bloody3d ~/.claude/skills/
```

</details>

**Check it.** This must print ten lines with `"watertight":true`, and `radio.png` must show a radio:

```sh
bloody3d eval examples/pocket_radio.b3d --render radio.png
```

**Other agents.** Copy `skills/bloody3d` to the folder where your agent keeps its skills, or tell it to read `skills/bloody3d/SKILL.md`. An agent without a terminal connects through [MCP](#mcp).

<br>

## Use

| Command | What it does |
|---|---|
| `bloody3d spec` | prints the script language on one page |
| `bloody3d eval lamp.b3d --out lamp.glb --out lamp.stl` | builds the model, prints the facts, writes the files |
| `bloody3d eval lamp.b3d --render lamp.png` | adds a quick preview from four sides |
| `bloody3d eval lamp.b3d --render lamp.png --view 30,15 --samples 64` | draws the picture with real light, seen from 30 degrees to the right and 15 up |
| `bloody3d inspect lamp.b3d` | prints the facts only |
| `bloody3d open lamp.b3d` | opens the window (Windows) |
| `bloody3d view lamp.b3d` | shows the model in a browser and reloads when the script is saved |
| `bloody3d eval lamp.b3d --out lamp.html` | writes a 3D viewer and the model into one web page that works offline |

`--samples 16` is a draft, 64 is good and 128 or more is clean. `--focus PART` frames one part. `examples/` has a pocket radio with fine details and the racing car from the top of this page.

<br>

## Watch it in 3D

<p align="center">
  <img src="docs/window.webp" width="92%" alt="The bloody3d window: a list of models, the parts of the open model, and a pocket radio in the middle that you can turn">
</p>

On Windows, double-click the program, or run `bloody3d open` with a folder or a script. The window lists the models, newest first. When the agent saves a change, the picture follows. If the script has a mistake, the window says so and keeps the last good model.

Drag to turn, right-drag or Shift+drag to move, scroll to zoom. Click a part's name to hide it.

On every system, `bloody3d view lamp.b3d` shows the model in a browser, where you can also cut the model open and measure between two points. The page is served to your own computer only.

<br>

## Skill

[`skills/bloody3d`](skills/bloody3d/SKILL.md) teaches an agent to use the program well: plan first, build in passes, let the script test its own joints and cuts, and look at the result before calling it done. It comes with tested recipes for details, real sizes, screws and 3D-printing gaps, materials, and the light for a product picture. `blood test` runs every script in it.

<br>

## MCP

For Claude Code, in the folder of your project:

```sh
claude mcp add bloody3d -- bloody3d mcp
```

For other programs, with the full path if `bloody3d` is not on the PATH:

```json
{ "mcpServers": { "bloody3d": { "command": "bloody3d", "args": ["mcp", "--root", "/path/to/project"] } } }
```

| Tool | What it does |
|---|---|
| `eval` | runs a script on top of the current scene and returns the facts and a preview; a script that fails changes nothing |
| `inspect` | returns the facts about the current parts |
| `render` | returns a picture with real light, of the scene or one part |
| `export` | writes `.b3d`, `.glb`, `.stl`, `.png` or `.html` files, only inside the project folder |

<br>

## Good to know

- **Units.** Numbers have no unit. Programs read `.glb` as metres and `.stl` as millimetres. `.stl` files have no colors, and all parts go into one file.
- **What is checked.** Every result is a closed surface with a volume, or it is refused. Two things pass without a warning: a cut that misses, and shapes that meet at a single point. The skill shows how a script tests for both.
- **Rounded edges.** `round=` works on `box`, `cyl` and the ends of `extrude`. Edges made by `cut` or `add` stay sharp in the model; pictures with real light shade them softly.
- **Order.** `bevel` and `shell` work on convex solids only, so use them before `cut` and `add`.
- **Limits.** 200,000 triangles for each solid, 256 copies in one operation, 4,096 items in a list.
- **Pictures.** Quick previews show glass, glow and patterns as plain color. The window shows glass and glow in a simple way and leaves out patterns.
- **Not included.** Image textures, subdivision, animation, drawings, and STEP, 3MF or FBX files.

To work on bloody3d itself, run `blood check`, `blood lint` and `blood test`.

The script language follows a subset of [Sculta](https://github.com/wrong-nebula/sculta)'s pipe syntax. The code here is written from scratch, and none of Sculta's is included.

## License

[MIT](LICENSE)
