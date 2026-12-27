---
name: bloody3d
description: Builds solid 3D models from a short text script with the bloody3d program and returns watertight .glb or .stl files, preview pictures, exact measurements and realistic renders. Use when the user asks for a 3D model, CAD or machine part, 3D-printable STL, GLB for a game or website, enclosure, bracket, furniture, vehicle, gadget or product mock-up, or for a picture of one, even if they do not name the tool, and whenever a .b3d file is involved. Not for sculpted characters, animation, STEP files or changing an existing mesh.
---

# bloody3d

A text script goes in; closed solids, pictures and measurements come out. The program accepts several faults without a word, such as a cut that misses or a leg that floats. The checks below find them.

## Start

- Shell: `bloody3d spec` prints the whole language on one page. Read it before the first script; it resembles OpenSCAD and Python but is neither. If the program is not found, look for `bloody3d.exe` in the project folder, then ask the user where it is, or whether to install it as described at https://github.com/sylvanismm/bloody3d#install.
- MCP: the server sends that page itself. The tools are `eval`, `inspect`, `render` and `export`. Parts stay from call to call, so begin a new model with `reset: true`.
- `bloody3d` alone, `open` and `view` run until the user closes them. Do not start them yourself.

| Read | Before |
|---|---|
| [references/sizes.md](references/sizes.md) | choosing sizes that the request does not give |
| [references/recipes.md](references/recipes.md) | modeling detail: tested defs for cases, buttons, vents, screws, feet, handles, bottles, soft and flat-sided bodies, hinges, wheels, lenses, badges |
| [references/fits.md](references/fits.md) | screws, threads, bearings, 3D printing, parts that must fit together |
| [references/materials.md](references/materials.md) | choosing colors, and making the finished picture |

## 1. Plan

Settle this before the script:

- **Unit**, in the first comment. Millimetres for things that fit on a desk or get printed, metres for furniture, vehicles and rooms.
- **Directions**: the front faces -Y, right is +X, the floor is z = 0.
- **Parts**: name, size, place, what it touches, how many.
- **Checklist**: every number and feature in the request. You tick it off at the end.

## 2. Build in passes

Run `bloody3d eval part.b3d --render part.png` after every pass, open the picture, and go on when the answer is yes. Change the script you have; do not start over.

1. **Rough shape**: three to seven plain solids, one grey, no cuts. Does `size` match the plan, is `min` z 0, and is the outline alone recognizable?
2. **Main forms**: large corners, rounded edges, part lines, recesses, handles, feet. Does every outer edge catch a light line? Does nothing float or look stuck on?
3. **Details**: one to three groups, such as controls, openings, screws or a name. Is most of the surface still quiet, and is the main feature what you see first?
4. **Colors and the picture.** Does each material read as what it is?

Work positions out from shared names instead of typing them twice:

```b3d
# Stool, in metres. Front faces -Y, feet at z = 0.
seat_top = 0.45
seat_t = 0.03
_leg_r = 0.12                                    # legs and ring share this circle
_into = 0.01                                     # how far joined parts reach into each other

seat = cyl(0.18, seat_t, segs=96, z0=seat_top - seat_t, round=0.006)
  | mat("oak", color=(0.38, 0.23, 0.105), roughness=0.5, pattern="brushed", pattern_size=0.015)
legs = cyl(0.015, seat_top - seat_t + _into, z0=0)
  | radial(3, r=_leg_r)
  | mat("steel", color=(0.56, 0.57, 0.58), metallic=1, roughness=0.35)
ring = tube([(_leg_r * cos(2 * pi * i / 48), _leg_r * sin(2 * pi * i / 48), 0.15) for i in range(49)], 0.008)
  | mat("steel", color=(0.56, 0.57, 0.58), metallic=1, roughness=0.35)

# Joints: the run stops if two parts do not reach each other.
_joint_legs_seat = legs | intersect(seat)
_joint_ring_legs = ring | intersect(legs)
```

Take sizes and names from the request, not from this example.

## 3. Let the script check itself

An `intersect` or `cut` that leaves nothing stops the run with an error, and `_names` are not exported. So extra lines work as tests:

| Test | Line | Stops when |
|---|---|---|
| Parts meet | `_joint = leg \| intersect(seat)` | they do not reach each other. One line per joint: a group passes if one member touches |
| Cut bites | `_bite = _blank \| intersect(_hole)` | the cutter misses |
| Cut comes out | `_out = _hole \| cut(_blank)` | the cutter stays inside and would leave a closed hollow |
| Parts keep apart | `clash = lid \| intersect(case)` | they do not touch, which is what you want. Run it separately, not in the script |
| A hole is open | `clash = cyl(1, 99, at=(x, y, 0)) \| intersect(case)` | the rod passes freely, which is what you want. Run it separately, too |

```sh
(cat part.b3d; echo 'clash = lid | intersect(case)') | bloody3d inspect -
```

In PowerShell: ``(Get-Content part.b3d -Raw) + "`nclash = lid | intersect(case)" | bloody3d inspect -``. With MCP, `eval` the extra line; a failed line changes nothing. For many pairs in one run, print each part twice, as it is and as `left_lid = lid | cut(case, board)`: the same `volume` means no clash.

Then compare the facts with the plan: `size`, `min` and `max` of each part, and `volume`, which falls by about 3.12 * r * r * depth for each round hole.

## 4. Look

The default picture shows front, right, top and a slanted view, never the back, the left side or the underside. Before you open it, write three to five yes/no questions, such as "do all four legs reach the seat?". Then look at what each question needs:

| To see | Use |
|---|---|
| The back, the underside | `--view 220,20`, `--view 40,-30` |
| A joint | `--focus PART --view 40,0`, close and level. Slanted views hide gaps |
| The inside | cut the front away in a separate run, as with `clash`: add `_front = box(500, 500, 500, at=(0, -250, 0))` and `case = case \| cut(_front)` for each part, then `--view 0,10` |

Name one fault, fix it, run again. Do this at least once, and stop when you can no longer name a fault.

## 5. Finish

1. Run `bloody3d inspect` on the final script and tick off the checklist against it. Only then is the model done.
2. Write the files: `--out part.glb`, `--out part.stl`. Two adjustments, each in a separate run as with `clash`:
   - A .glb is read in metres. If the script is in millimetres, add `part = part | scale(0.001)` for each part.
   - A .stl puts all parts in one body. For one file per part, drop the others with `lid = 0`, and turn the part onto its flat side for printing.
3. Make the picture as described in [references/materials.md](references/materials.md).
4. Leave the script in the project as a `.b3d` file (MCP: `export` to a `.b3d` path, again after each change). The user sees it turn in 3D in the bloody3d window, which follows the file. For someone without the program, `--out part.html` is the same viewer in one file. If they paste a `--view 40,14` from it, use that camera.
5. Report the files, the overall size with its unit, what you assumed, and what you did not check.

## Accepted without a word

| In the script | What you get | Instead |
|---|---|---|
| A helper that nothing uses | the part is missing | every `_name` appears at least twice |
| A groove deeper than the body | a loose piece, still "watertight" | compare its depth with the thickness |
| Solids that touch at one point | two loose pieces | overlap them by 0.01 or more |
| `shell(t, open=z)` on a rounded box or `cyl` | the opening closes up | `tray` or `half_case` in the recipes, `tub` in fits.md |
| `mat("red")` | grey; the name is only a label | give `color=` |
| `mat` after `cut` | the dark gaps are painted over | color first, then cut with colored tools |
| `sin(30)` | 30 radians | `sin(30 * pi / 180)`; only `rot` takes degrees |
| `cut(text("A", 5, 0, 1))` on a surface at z = 0 | no engraving | start below the surface: `-0.4` |
| `tube` or `sweep` with `steps=8` | it swings past its points | corner arcs from the recipes, with `steps=1` |
| `move` before `rot` | the part swings around the origin | rotate first, move after |
| `extrude(...) \| rot(90, 0, 0)` | grows toward the front | `plane="xz"` grows toward the back |

## Refused, where the message does not say how to go on

- `expected ']' but found 'for'`: one `for` in a list. Use `i % n` and `i // n` for rows and columns.
- `expected a name but found 'end of line'`: a `|` starts the next line, it does not end one.
- `there is no operation '| ink(...)'`: your own defs take the solid as a value, `ink(part)`.
- `outline crosses itself`: often the first point repeated at the end. Leave it out; only `sweep` paths and `revolve` rings repeat it.
- `cut touches itself`: a hole that just touches an outside face or another hole. Move it by 0.1, to leave a wall or to break through.
- `extrude 'round' is too large`: keep it below the smallest corner radius of the outline.
- `the script does too much work`: a def is worked out again at every call. Give a list that you use twice a name, and take fewer points per arc.
- `works on convex solids only`: `bevel` and `shell` first, `cut` and `add` after.
- `at most 256 copies at once`: give `cut` a list of tools. Hundreds of holes in one face are slow; `segs=12` is enough for small ones.
