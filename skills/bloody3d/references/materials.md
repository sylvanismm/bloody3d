# Materials, light and camera

Judge materials only in a picture made with `--samples`. The quick preview shows no patterns, glass or glow.

Contents: [rules](#rules) · [materials](#materials) · [hex colors](#hex-colors) · [camera and quality](#camera-and-quality) · [product picture](#product-picture)

## Rules

1. `color` is linear. A hex value or a color picker's number comes out too bright; convert it with `rgb` below.
2. `metallic` is 0 or 1. In between it looks like grey enamel, except 0.6 to 0.8 under `coat=1`.
3. Everything that is not metal stays between 0.015 and 0.7: black is 0.02, white 0.65. At 1 the shading disappears.
4. Faces that look up come out about twice as bright as the color, upright ones half as bright. A light grey case is 0.3.
5. Strong colors: the largest channel at most 0.55 (yellow and orange 0.75), the smallest at least 0.01. `(1, 0, 0)` looks neon.
6. Roughness of metal: polished 0.05-0.2, satin 0.25-0.4, blasted or cast 0.45-0.6. Of the rest: glossy 0.08-0.15, satin 0.25-0.45, matte 0.5-0.7, cloth, paper and concrete 0.8-0.95.
7. `coat=1` is clear lacquer over something duller: car paint, varnished wood, carbon. It adds nothing to glossy plastic.
8. `glow` 0.3-0.6 keeps the color of a display or an LED; 4 washes it out. A lamp that lights its surroundings takes 3-8.
9. `pattern_size` is one repeat, in the script's unit. The default 0.02 suits metres; in millimetres it shows nothing. In the picture a repeat needs 1-5 pixels for `brushed`, 4-10 for `knurl` and `grain`, 12 or more for `carbon`.
10. Patterns belong to the room, not to the part: `rot` does not turn them. `brushed` runs along X on tops and level on upright faces, so lay boards along X. Wood is `brushed`; `grain` means small bumps.

## Materials

Copy the lines you need. `pattern_size` is for millimetres; divide it by 1000 for metres.

```b3d
# Metals
def steel(s) = s | mat("steel", color=(0.56, 0.57, 0.58), metallic=1, roughness=0.35)
def stainless(s) = s | mat("stainless", color=(0.62, 0.61, 0.59), metallic=1, roughness=0.25)
def aluminium(s) = s | mat("aluminium", color=(0.68, 0.69, 0.7), metallic=1, roughness=0.45)
def brushed_aluminium(s) = s | mat("brushed_aluminium", color=(0.75, 0.76, 0.77), metallic=1, roughness=0.35, pattern="brushed", pattern_size=0.4)
def anodised_blue(s) = s | mat("anodised_blue", color=(0.03, 0.12, 0.45), metallic=1, roughness=0.35)
def chrome(s) = s | mat("chrome", color=(0.8, 0.81, 0.82), metallic=1, roughness=0.06)
def brass(s) = s | mat("brass", color=(0.86, 0.65, 0.3), metallic=1, roughness=0.2)
def copper(s) = s | mat("copper", color=(0.9, 0.4, 0.22), metallic=1, roughness=0.2)
def bronze(s) = s | mat("bronze", color=(0.5, 0.32, 0.15), metallic=1, roughness=0.35)
def gold(s) = s | mat("gold", color=(1, 0.71, 0.31), metallic=1, roughness=0.15)
def titanium(s) = s | mat("titanium", color=(0.54, 0.5, 0.45), metallic=1, roughness=0.4)
def cast_iron(s) = s | mat("cast_iron", color=(0.16, 0.16, 0.165), metallic=1, roughness=0.6, pattern="grain", pattern_size=1)

# Plastics, rubber, coatings
def gloss_plastic(s) = s | mat("gloss_plastic", color=(0.45, 0.015, 0.012), roughness=0.12)
def matte_plastic(s) = s | mat("matte_plastic", color=(0.03, 0.12, 0.3), roughness=0.6)
def textured_plastic(s) = s | mat("textured_plastic", color=(0.5, 0.45, 0.35), roughness=0.55, pattern="grain", pattern_size=0.5)
def black_plastic(s) = s | mat("black_plastic", color=(0.025, 0.025, 0.027), roughness=0.45)
def rubber(s) = s | mat("rubber", color=(0.023, 0.023, 0.024), roughness=0.75)
def silicone(s) = s | mat("silicone", color=(0.25, 0.55, 0.42), roughness=0.5)
def car_paint(s) = s | mat("car_paint", color=(0.5, 0.01, 0.01), roughness=0.4, coat=1)
def metallic_paint(s) = s | mat("metallic_paint", color=(0.01, 0.05, 0.3), metallic=0.7, roughness=0.35, coat=1)
def powder_coat(s) = s | mat("powder_coat", color=(0.03, 0.09, 0.14), roughness=0.4, pattern="grain", pattern_size=1.5)
def carbon(s) = s | mat("carbon", color=(0.06, 0.06, 0.065), metallic=0.6, roughness=0.35, coat=1, pattern="carbon", pattern_size=8)

# Wood, stone, cloth. On furniture the wood takes a pattern_size of 15 to 30.
def oak(s) = s | mat("oak", color=(0.38, 0.23, 0.105), roughness=0.5, pattern="brushed", pattern_size=1.5)
def walnut(s) = s | mat("walnut", color=(0.11, 0.058, 0.026), roughness=0.45, coat=1, pattern="brushed", pattern_size=1.5)
def leather(s) = s | mat("leather", color=(0.15, 0.07, 0.03), roughness=0.5, pattern="grain", pattern_size=1.2)
def ceramic(s) = s | mat("ceramic", color=(0.02, 0.18, 0.2), roughness=0.1)
def porcelain(s) = s | mat("porcelain", color=(0.65, 0.65, 0.63), roughness=0.08)
def concrete(s) = s | mat("concrete", color=(0.3, 0.295, 0.28), roughness=0.9, pattern="grain", pattern_size=2)
def granite(s) = s | mat("granite", color=(0.12, 0.12, 0.12), roughness=0.5, pattern="flakes", pattern_size=0.6)
def paper(s) = s | mat("paper", color=(0.66, 0.67, 0.68), roughness=0.85)
def denim(s) = s | mat("denim", color=(0.05, 0.075, 0.13), roughness=0.9, pattern="carbon", pattern_size=1.7)

# Glass and light
def clear_glass(s) = s | mat("clear_glass", color=(0.95, 0.97, 0.96), roughness=0.02, glass=1)
def amber_glass(s) = s | mat("amber_glass", color=(0.65, 0.25, 0.03), roughness=0.02, glass=1)
def frosted_glass(s) = s | mat("frosted_glass", color=(0.9, 0.93, 0.92), roughness=0.35, glass=1)
def screen_off(s) = s | mat("screen_off", color=(0.006, 0.006, 0.008), roughness=0.05)
def screen_on(s) = s | mat("screen_on", color=(0.05, 0.25, 0.7), roughness=0.3, glow=0.8, coat=1)
def led_red(s) = s | mat("led_red", color=(1, 0.02, 0.01), roughness=0.3, glow=0.3)
```

## Hex colors

```b3d
# D2691E is rgb(210, 105, 30). The language has no hex numbers; the result is within 2 of 255 steps.
def rgb(r, g, b) = [c * (c * (c * 0.35 + 0.61) + 0.04) for c in [r / 255, g / 255, b / 255]]
sample = box(1, 1, 1) | mat("chocolate", color=rgb(210, 105, 30), roughness=0.5)
```

## Camera and quality

| Object | `--view` |
|---|---|
| Compact things, front panels, tables | `30,15` |
| Tall: bottles, lamps, bolts | `30,10` |
| Open: mugs, bowls | `30,25` |
| Flat: keyboards, plates | `30,40` |
| Vehicles with the nose along +X | `40,8`, rear `-40,8` |

A full set is the three-quarter view, the front `0,3`, the back `150,15` and one close-up with `--focus PART`. A minus sign looks from the left.

| Picture | Options |
|---|---|
| Draft | `--size 480 --samples 8`, a few seconds |
| Check | `--size 960 --samples 16` |
| Finished | `--size 1200 --samples 64`, about a minute |

## Product picture

The plain studio is a grey room with soft light. It suits plastic, paint and fine lettering. Metal shows what stands around it, so flat metal faces all come out the same grey there. For metal, for glass, and for the light background of a product page, add a backdrop, softboxes on the right and above, and a black card on the left:

```b3d
def _curve(r) = [(r + r * sin(pi / 16 * i), r - r * cos(pi / 16 * i)) for i in range(9)]
def _card(w, h, d, turn) = box(w, 0.01 * d, h, z0=0.01 * h) | move(0, -d, 0) | rot(0, 0, turn)
def backdrop(s, turn, paper=0.6) = extrude([(-1.6 * s, -0.05 * s), (-1.6 * s, 0)] + _curve(0.6 * s) + [(1.2 * s, 2 * s), (1.25 * s, 2 * s), (1.25 * s, -0.05 * s)], -1.8 * s, 1.8 * s, plane="yz")
  | mat("paper", color=(paper, paper, paper), roughness=0.8)
  | add(_card(0.45 * s, 1.6 * s, 1.4 * s, 45) | add(box(0.66 * s, 0.7 * s, 0.01 * s, at=(0.36 * s, 0.75 * s, 1.7 * s))) | mat("softbox", color=(1, 1, 1), glow=1))
  | add(_card(1.2 * s, s, 1.4 * s, -60) | mat("black_card", color=(0.02, 0.02, 0.02), roughness=0.9))
  | rot(0, 0, turn)
def _speck(h) = box(0.0001 * h, 0.0001 * h, 0.0001 * h)
def framing(lo, hi) = _speck(hi[2] - lo[2]) | move(lo[0], lo[1], lo[2])
  | add(_speck(hi[2] - lo[2]), at=[(lo[0] + (hi[0] - lo[0]) * (i % 2), lo[1] + (hi[1] - lo[1]) * (i // 2 % 2), lo[2] + (hi[2] - lo[2]) * (i // 4)) for i in range(1, 8)])

studio = backdrop(166, -30)                     # the model's longest side, and the first number of --view
frame = framing((-55, -48, 0), (93, 44, 166))   # the model's min and max: invisible specks for --focus to frame
```

Keep these lines in a text file next to your other scratch files, not in the model, and join them for the picture only:

```sh
cat part.b3d studio.txt | bloody3d eval - --render part.png --view -30,12 --focus frame --size 1200 --samples 64
```

With MCP, `eval` the lines, `export` the picture with `focus: "frame"`, then `eval` the model again with `reset: true` before you export files.

- The backdrop stands around the origin on z = 0. If the model does not, move it: `backdrop(...) | move(x, y, z)`.
- Edges are softened in proportion to the whole scene, so details finer than 1% of the model smear in front of the backdrop. Show lettering in a second picture without it.
- If a metal face burns out to white, turn the camera and the backdrop by 10 to 15 degrees or raise its roughness.
