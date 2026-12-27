# Recipes: details that make a model look designed

Copy the defs you need into the script; there is no import. They take their sizes as parameters, so they work in millimetres and in metres. The sizes in the usage lines are examples in millimetres: take yours from the request.

Contents: [numbers](#numbers) · [outlines and finishes](#outlines-and-finishes) · [cases](#cases) · [controls](#controls) · [openings](#openings) · [feet and handles](#feet-and-handles) · [bodies](#bodies) · [mechanical](#mechanical) · [lens, cable, badge](#lens-cable-badge)

## Numbers

L is the longest side of the object.

| What | Looks right |
|---|---|
| Edge round | 1% of L machined, 2-3% moulded, 5% soft, 8% a toy. Under 0.5% it does not show. Furniture, cars and machines 0.5-1% |
| Corners in the outline | 3-6 times the edge round. Inner radius = outer radius minus the wall |
| Part line, panel gap | 0.5% of L wide, near-black. 2% looks like stacked slabs |
| Gap around a button | 0.35 mm on a 16 mm cap that stands 1 mm proud |
| Raised or engraved detail | at least 0.5% of L; 1% is strong |
| Plastic wall | 2-2.5 mm on hand-size things |
| Handle | grip 25-40 mm around the fingers, 30-50 mm of room for the hand |
| Feet | 11-13 mm wide, 3-5 mm high. A body flat on the floor looks unfinished |
| Cable | bends no tighter than 4 cable diameters |
| `segs` | 32 for small circles, 48-64 for medium ones, 96-128 for the largest in the picture |
| Materials | two or three, one small accent, near-black for gaps |
| Detail | one to three groups on at most a third of what is visible. The quiet rest makes them count |

Split a body at 1/3 or 2/3, not in the middle, and use clearly different sizes. Draw a line or a screw only where something opens, joins or changes material.

## Outlines and finishes

```b3d
# An arc from angle a to b, a rounded rectangle (r below half the short side), a slot with round ends,
# and a regular polygon with n rounded corners, a from the middle to a flat side.
def arc(x, y, r, a, b, n=8) = [(x + r * cos(a + (b - a) * i / n), y + r * sin(a + (b - a) * i / n)) for i in range(n + 1)]
def rrect(w, h, r) = arc(w / 2 - r, h / 2 - r, r, 0, pi / 2) + arc(r - w / 2, h / 2 - r, r, pi / 2, pi) + arc(r - w / 2, r - h / 2, r, pi, 1.5 * pi) + arc(w / 2 - r, r - h / 2, r, 1.5 * pi, 2 * pi)
def slot(l, w) = arc((l - w) / 2, 0, w / 2, -pi / 2, pi / 2) + arc((w - l) / 2, 0, w / 2, pi / 2, 1.5 * pi)
def _mid(i, n) = (i // 6 + 0.5) * 2 * pi / n
def _dir(i, n) = _mid(i, n) + (i % 6 / 5 - 0.5) * 2 * pi / n
def rpoly(n, a, r) = [((a - r) / cos(pi / n) * cos(_mid(i, n)) + r * cos(_dir(i, n)), (a - r) / cos(pi / n) * sin(_mid(i, n)) + r * sin(_dir(i, n))) for i in range(6 * n)]

# Any outline of n corners (x, y, radius), each rounded with a true arc.
def _unit(a, b, k) = (b[k] - a[k]) / sqrt((b[0] - a[0]) * (b[0] - a[0]) + (b[1] - a[1]) * (b[1] - a[1]))
def _to(p, a) = (_unit(p, a, 0), _unit(p, a, 1))
def _bend(u, v, p, t, w, k) = p[k] + p[2] * sqrt(1 - w * w) / w * ((1 - t) * (1 - t) * u[k] + t * t * v[k]) / (1 - 2 * t * (1 - t) * (1 - w))
def _corner(u, v, p, t) = [_bend(u, v, p, t, sqrt((1 - u[0] * v[0] - u[1] * v[1]) / 2), k) for k in range(2)]
def rounded(n, v) = [_corner(_to(v[i // 9], v[(i // 9 + n - 1) % n]), _to(v[i // 9], v[(i // 9 + 1) % n]), v[i // 9], i % 9 / 8) for i in range(9 * n)]

# The details below sit on a surface at z = 0 that faces up. Cut or add them there, then turn everything with
# facing(): 0 front, 90 right, 180 back, -90 left; move it into place after that.
def facing(s, turn=0) = s | rot(90, 0, turn)

# Color a body before cutting it: mat() after cut() paints over the dark gaps.
def white(s) = s | mat("shell_white", color=(0.3, 0.3, 0.29), roughness=0.45)
def ink(s) = s | mat("ink", color=(0.008, 0.008, 0.009), roughness=0.8)
def rubber(s) = s | mat("rubber", color=(0.023, 0.023, 0.024), roughness=0.75)
def steel(s) = s | mat("steel", color=(0.56, 0.57, 0.58), metallic=1, roughness=0.35)
```

## Cases

```b3d
# A dark line where the case opens. The body must be centered on z; k=0.98 makes the line 1% of the width deep.
def part_line(body, slab, k=0.98) = ink(slab | cut(body | scale(k, k, 1)))
_case = white(extrude(rrect(84, 56, 11), 0, 27, round=2))
case = _case | cut(part_line(_case, box(99, 99, 0.5, at=(0, 0, 18))))

# An open tray with wall t and a rounded lip below t / 2.
def tray(w, h, r, z, t, lip) = extrude(rrect(w, h, r), 0, z, holes=[rrect(w - 2 * t, h - 2 * t, r - t)], round=lip) | add(extrude(rrect(w - t, h - t, r - t / 2), 0.3 * t, 1.3 * t))
open_tray = white(tray(84, 56, 11, 18, 2.4, 1.1))

# A hollow half with a rounded outside; its rim is z = 0 and it hangs down to -h. shell(open=z) would close up on the rounding.
def half_case(w, d, h, r, wall) = box(w, d, 2 * h, round=r) | shell(wall) | cut(box(w + 2, d + 2, h + 1, z0=0))
lower_half = white(half_case(84, 56, 18, 6, 2.4))
```

## Controls

```b3d
# A chamfered hole with an even gap, and a dished cap that stands `up` proud.
def button_hole(r, gap) = [cone(r + gap, r + 5 * gap, 4 * gap, segs=64, z0=-2 * gap), ink(cyl(r + gap, r, segs=64))]
def button(r, up) = cyl(r, 0.4 * r + up, segs=64, z0=-0.4 * r, round=0.05 * r) | cut(sphere(4 * r, segs=128, rings=64, at=(0, 0, up + 3.9 * r)))
button_plate = white(extrude(rrect(70, 40, 6), -10, 0, round=1.5)) | cut(button_hole(8, 0.35), at=[(-14, 0, 0), (14, 0, 0)])
buttons = rubber(button(8, 1)) | array(2, (28, 0, 0)) | move(-14, 0, 0)

# An access panel: its outline, and countersunk screws of head radius r, each turned differently.
def panel_line(w, h, r, gap, deep) = ink(extrude(rrect(w + 2 * gap, h + 2 * gap, r + gap), -deep, deep, holes=[rrect(w, h, r)]))
def screw_hole(r) = ink(cone(0.4 * r, 1.2 * r, 0.8 * r, segs=48, z0=-0.7 * r))
def screw(r, turn=0) = cone(0.4 * r, r, 0.6 * r, segs=48, z0=-0.65 * r) | cut(cyl(0.5 * r, r, segs=6, z0=-0.4 * r)) | rot(0, 0, turn)
_at = [(-24, -12, 0), (24, -12, 0), (-24, 12, 0), (24, 12, 0)]
panel = white(extrude(rrect(76, 52, 6), -10, 0, round=1.5)) | cut(panel_line(60, 36, 4, 0.5, 0.8)) | cut(screw_hole(2.8), at=_at)
screws = steel(screw(2.8)) | move(-24, -12, 0) | add([steel(screw(2.8, 37 * i)) | move(_at[i][0], _at[i][1], 0) for i in range(1, 4)])
```

## Openings

```b3d
# n slanted slots, and a round grille of n holes spread evenly (hole below 1.1 * r / sqrt(n); at most 256 a call).
def vents(n, l, w, pitch, deep, lean=30) = ink(extrude(slot(l, w), -deep, deep) | rot(lean, 0, 0) | move(0, -pitch * (n - 1) / 2, 0) | array(n, (0, pitch, 0)))
def grille(n, r, hole, deep) = ink(cyl(hole / 2, 2 * deep, segs=12, at=[(r * sqrt((i + 0.5) / n) * cos(2.39996 * i), r * sqrt((i + 0.5) / n) * sin(2.39996 * i), 0) for i in range(n)]))
speaker = white(extrude(rrect(86, 46, 6), -8, 0, round=1.5)) | cut(vents(7, 28, 1.8, 4.2, 6) | move(-22, 0, 0))
  | cut(cyl(18, 1.6, segs=96, at=(20, 0, 0))) | cut(grille(140, 16.5, 1.6, 4) | move(20, 0, 0))
```

## Feet and handles

```b3d
# Rubber feet in shallow seats under a body whose bottom is z = 0.
def corners(w, d) = [(w / 2, d / 2, 0), (-w / 2, d / 2, 0), (w / 2, -d / 2, 0), (-w / 2, -d / 2, 0)]
def foot_seat(r, h) = ink(cyl(1.1 * r, 0.6 * h, segs=48))
def foot(r, h) = rubber(cyl(r, 1.5 * h, segs=48, z0=-h, round=0.3 * h))
base = white(extrude(rrect(78, 52, 8), 0, 20, round=2)) | cut(foot_seat(5.5, 3), at=corners(56, 30))
feet = foot(5.5, 3) | move(28, 15, 0) | add(foot(5.5, 3), at=[(-28, 15, 0), (28, -15, 0), (-28, -15, 0)])

# A carrying handle: straight legs, corner arcs of radius r (above 0.75 * t), an oval grip t thick, a collar at each end.
def handle(w, h, r, t) = sweep(oval(1.5 * t, t, power=3), [(p[0], 0, p[1]) for p in [(w / 2, -0.1 * t)] + arc(w / 2 - r, h - r, r, 0, pi / 2, 12) + arc(r - w / 2, h - r, r, pi / 2, pi, 12) + [(-w / 2, -0.1 * t)]])
def collars(w, t) = extrude(oval(2.6 * t, 2.2 * t, x=w / 2, power=3), -0.1 * t, 0.35 * t, round=0.12 * t) | mirror(x)
grip = rubber(handle(64, 28, 11, 8))
grip_collars = steel(collars(64, 8))

# Flat handles, levers and brackets: the side view, extruded. round= must stay below the smallest corner radius.
lever = steel(extrude(rounded(6, [(0, 0, 5), (60, 0, 5), (60, 30, 8), (45, 30, 4), (45, 14, 6), (0, 14, 5)]), -5, 5, plane="xz", round=2))
```

## Bodies

```b3d
# Turned: arc() rounds the corners of the profile, c is the shoulder (below 0.92 * r - neck). A small cutter flutes the cap.
def bottle(r, h, neck, c) = revolve([(0, 0)] + arc(0.9 * r, 0.1 * r, 0.1 * r, -pi / 2, 0) + arc(r - c, h - c, c, 0, pi / 2) + arc(neck + 0.08 * r, h + 0.08 * r, 0.08 * r, -pi / 2, -pi) + [(neck, 1.2 * h), (0, 1.2 * h)], segs=128)
def cap(r, h, n) = cyl(r, h, segs=96, round=0.08 * r) | cut(cyl(0.08 * r, 2 * h, segs=12) | radial(n, r=1.04 * r))
flask = white(bottle(26, 58, 11, 12))
flask_cap = steel(cap(13.5, 12, 28)) | move(0, 0, 68)

# Flat-sided: steps=1 keeps the faces of a loft flat. Heights and widths are (z, middle to flat side).
flat_sided = steel(loft([(p[0], rpoly(8, p[1], 1.6)) for p in [(0, 42), (1.5, 43.5), (58, 34), (60, 32)]], steps=1))

# Soft: rounded in all three directions, so highlights flow over it without a break.
def pebble(w, d, h, p=4, n=12) = loft([(h * sqrt(sin(pi / 2 * i / n)), oval(w * sqrt(cos(pi / 2 * i / n)), d * sqrt(cos(pi / 2 * i / n)), power=p, segs=96)) for i in range(n)], steps=1)
soft_body = white(pebble(56, 84, 30)) | paint(rubber(box(99, 99, 9, z0=0)))

# Faceted: a wide bevel makes the facets, a second narrow one catches the light on their edges. Bevel before any cut.
gem = steel(cone(34, 22, 58, segs=8, z0=0) | bevel(9) | bevel(0.6))
```

## Mechanical

```b3d
# A hinge: two leaves whose n (odd) knuckles of radius r alternate on one pin. One solid, for the look: it does not turn when printed.
def knuckles(l, n, k) = [(l * ((2 * i + k + 0.5) / n - 0.5), 0, 0) for i in range((n + 1 - k) // 2)]
def leaf(l, w, t, r, n, k) = box(l, w + r, t, at=(0, (w + r) / 2, t / 2 - r), round=0.2 * t) | cut(box(1.02 * l / n, 2.3 * r, 3 * r), at=knuckles(l, n, 1 - k)) | add(cyl(r, 0.98 * l / n, segs=48, round=0.1 * r) | rot(0, 90, 0), at=knuckles(l, n, k))
hinge = steel(leaf(60, 20, 2, 3.5, 5, 0)) | add(steel(leaf(60, 20, 2, 3.5, 5, 1) | rot(0, 0, 180)), steel(cyl(1.5, 62, segs=24, round=0.4) | rot(0, 90, 0)))

# A wheel: rounded shoulders, tread staggered between the sides, and a rim set in from the tyre wall. It lies flat; stand it up with facing().
def tyre(r, w, c) = revolve([(0.62 * r, -0.4 * w)] + arc(r - c, c - w / 2, c, -pi / 2, 0) + arc(r - c, w / 2 - c, c, 0, pi / 2) + [(0.62 * r, 0.4 * w), (0.62 * r, -0.4 * w)], segs=128)
def tread(r, w, n) = box(0.14 * r, 0.07 * r, 0.5 * w) | rot(28, 0, 0) | move(r, 0, 0.36 * w) | radial(n)
def rim(r, w) = revolve([(0, -0.1 * w), (0.6 * r, -0.1 * w), (0.6 * r, -0.4 * w), (0.66 * r, -0.4 * w), (0.66 * r, 0.42 * w), (0.6 * r, 0.42 * w), (0.55 * r, 0.12 * w), (0.2 * r, 0.12 * w), (0.17 * r, 0.34 * w), (0, 0.34 * w)], segs=96) | cut(cyl(0.12 * r, w, segs=32) | radial(5, r=0.38 * r))
wheel_tyre = facing(rubber(tyre(30, 22, 5)) | cut(tread(30, 22, 26), tread(30, 22, 26) | rot(180, 0, 7)))
wheel_rim = facing(steel(rim(30, 22)))
```

## Lens, cable, badge

```b3d
# Stepped dark rings lead down to a coated dome. Clear glass over a black hole looks empty; a dark coating looks like a lens.
def lens_ring(r, d) = revolve([(0.62 * r, -d), (0.62 * r, -0.5 * r), (0.72 * r, -0.5 * r), (0.72 * r, -0.25 * r), (0.82 * r, -0.25 * r), (0.82 * r, 0.1 * r), (0.93 * r, 0.18 * r), (r, 0.12 * r), (r, -d), (0.62 * r, -d)], segs=128)
def lens_glass(r) = sphere(r, segs=128, rings=64) | intersect(cyl(0.68 * r, r, segs=96, z0=0.62 * r)) | move(0, 0, -1.25 * r)
lens = rubber(lens_ring(16, 10))
lens_front = lens_glass(16) | mat("lens_coating", color=(0.03, 0.02, 0.1), metallic=0.4, roughness=0.04, coat=1)

# A ribbed strain relief, about six cable diameters long, and its cable of radius r.
def boot(r, l, n) = revolve([(0, 0), (2.7 * r, 0), (2.7 * r, 0.16 * l)] + [(r * (2.3 - 0.5 * i / n - 0.4 * (i % 2)), l * (0.2 + 0.4 * i / n)) for i in range(2 * n + 1)] + [(0, l)], segs=48)
cable = facing(rubber(boot(2, 25, 6))) | move(0, 0, 17) | add(rubber(tube([(0, 0, 17), (0, -25, 17), (1, -36, 14), (6, -47, 7), (15, -55, 2.6), (30, -55, 2), (41, -45, 2), (44, -30, 2)], 2, steps=8)))

# A badge: raised rim and letters of one metal around a dark field.
def badge(t, w, h, size) = steel(extrude(oval(w, h, power=3, segs=96), -0.05 * h, 0.07 * h, round=0.02 * h)) | cut(ink(extrude(oval(w - 0.14 * h, 0.86 * h, power=3, segs=96), 0.02 * h, h))) | add(steel(text(t, size, 0, 0.065 * h)))
type_plate = badge("TYPE 7", 48, 18, 7)
```
