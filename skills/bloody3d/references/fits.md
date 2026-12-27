# Parts that fit: screws, gaps and 3D printing

All in millimetres.

Contents: [screws and nuts](#screws-and-nuts) · [bearings and tubes](#bearings-and-tubes) · [3D printing](#3d-printing) · [holes, screws and threads](#holes-screws-and-threads) · [cases](#cases) · [gaps and hooks](#gaps-and-hooks)

## Screws and nuts

ISO, coarse thread. These are true sizes; for holes in a filament print add 0.2-0.4 to the Ø.

| | M2 | M2.5 | M3 | M4 | M5 | M6 | M8 | M10 | M12 |
|---|---|---|---|---|---|---|---|---|---|
| Pitch | 0.4 | 0.45 | 0.5 | 0.7 | 0.8 | 1 | 1.25 | 1.5 | 1.75 |
| Hexagon across flats | 4 | 5 | 5.5 | 7 | 8 | 10 | 13 | 16 | 18 |
| Hex head height | 1.4 | 1.7 | 2 | 2.8 | 3.5 | 4 | 5.3 | 6.4 | 7.5 |
| Nut height | 1.6 | 2 | 2.4 | 3.2 | 4.7 | 5.2 | 6.8 | 8.4 | 10.8 |
| Cap head Ø, as high as the M number | 3.8 | 4.5 | 5.5 | 7 | 8.5 | 10 | 13 | 16 | 18 |
| Clearance hole Ø | 2.4 | 2.9 | 3.4 | 4.5 | 5.5 | 6.6 | 9 | 11 | 13.5 |
| Countersink Ø, 90 degrees | 4.7 | 5.9 | 6.7 | 9 | 11.2 | 13.4 | 17.9 | 22.4 | 26.9 |
| Counterbore Ø for a cap head | 4.4 | 5.4 | 6.5 | 8.25 | 9.75 | 11.25 | 14.25 | 17.25 | 19.25 |
| Hole to cut a thread in | 1.6 | 2.05 | 2.5 | 3.3 | 4.2 | 5 | 6.75 | 8.5 | 10.25 |
| Washer Ø x thickness | 5 x 0.3 | 6 x 0.5 | 7 x 0.5 | 9 x 0.8 | 10 x 1 | 12 x 1.6 | 16 x 1.6 | 20 x 2 | 24 x 2.5 |

Older DIN bolts measure 17 (M10) and 19 (M12) across flats. A hexagon is `cyl(flats / 2 / cos(pi / 6), h, segs=6)`, with corners along X.

## Bearings and tubes

- Bearings, bore x outside x width: 623 3 x 10 x 4 · 624 4 x 13 x 5 · 625 5 x 16 x 5 · 608 8 x 22 x 7 · 688 8 x 16 x 5 · 6000 10 x 26 x 8 · 6200 10 x 30 x 9. Leave the inner ring free: behind a 608, a hole of 13 to 19.
- Square steel tube: 20, 25, 30 with walls of 2-3; 40, 50, 60 with 2.5-5.
- Steel pipe, outside Ø: 21.3, 26.9, 33.7, 42.4, 48.3, 60.3. Sheet metal: 1, 1.5, 2, 3.

## 3D printing

| | Filament, 0.4 nozzle | Resin |
|---|---|---|
| Thinnest wall | 0.8-1.2 | 0.4 held on both sides, 0.6 free |
| Gap per side: press fit | 0-0.15 | |
| Gap per side: snug | 0.15-0.2 | 0.1 |
| Gap per side: sliding | 0.2-0.3 | 0.2 |
| Gap per side: loose, lids | 0.3-0.5 | 0.4-0.5 |
| Overhang without support | up to 45 degrees from upright | 10-19 degrees from level |
| Bridge | 5-10 | 20 |
| Holes come out too small, on Ø | 0.2-0.4 | |
| Smallest hole, pin | Ø2, Ø3 | Ø0.5 |
| Engraved lines | 0.5 wide and deep | 0.15-0.4 |

- Printers differ more than these rules. For a part that must fit, print the gauge below once and use the gap that works.
- `text` draws lines of size / 7, so 4 is the smallest size for a 0.4 nozzle.
- Chamfer the edges that stand on the print bed; a rounded one starts as an overhang.
- Loose pieces and closed hollows print badly and are not reported: run the checks in SKILL.md.

## Holes, screws and threads

```b3d
# A polygon hole is too small for its circle. This one is d across its flats, so a round pin of d goes in.
def hole(d, h, n=32) = cyl(d / 2 / cos(pi / n), h, segs=n)

# Cutters for screw holes. z = 0 is the face the head sits in, t is the thickness of the part.
def sunk(clear, head, t) = cyl(clear / 2, t + 2, segs=48, z0=-t - 1) | add(cone(0, head / 2 + 1, head / 2 + 1, segs=48, z0=-head / 2))
def sunk_cap(clear, bore, deep, t) = cyl(clear / 2, t + 2, segs=48, z0=-t - 1) | add(cyl(bore / 2, deep + 1, segs=48, z0=-deep))
plate = box(40, 16, 8, z0=-8) | cut(sunk(4.5, 9, 8) | move(-10, 0, 0), sunk_cap(4.5, 8.25, 4.4, 8) | move(10, 0, 0))

# A bolt and its nut; z = 0 is the face under the head. play is the gap between the threads: 0.15 for printing, 0 for a picture.
# Give both the same pitch and length l, or the threads run out of step.
def hexa(flats, h) = cyl(flats / 2 / cos(pi / 6), h, segs=6, z0=0) | intersect(cone(0.475 * flats + 1.73 * h, 0.475 * flats, h, segs=64, z0=0))
def bolt(d, pitch, flats, head, l) = hexa(flats, head) | rot(180, 0, 0) | add(thread(d / 2, pitch, l + 1, segs=64, z0=-1) | intersect(cone(0.4 * d + l + 1, 0.4 * d, l + 1, segs=64, z0=-1)))
def nut(d, pitch, flats, h, l, play=0.15) = hexa(flats, h) | cut(thread(d / 2 + 2 * play, pitch, l + 1, segs=64, z0=-1), cone(0.69 * d, 0.31 * d, 0.38 * d, segs=64, z0=-0.13 * d), cone(0.31 * d, 0.69 * d, 0.38 * d, segs=64, z0=h - 0.25 * d))
m8_bolt = bolt(8, 1.25, 13, 5.3, 25)
m8_nut = nut(8, 1.25, 13, 6.8, 25)
```

A thread is thousands of triangles. Where it does not show, a plain `cyl` is enough.

## Cases

```b3d
# A case that prints without supports: 45 degree chamfers on the bed, and corner posts left standing when the hollow is cut.
# s is the distance of the screws from the outside faces, p from there to the inner faces of their posts.
def arc(x, y, r, a, b, n=8) = [(x + r * cos(a + (b - a) * i / n), y + r * sin(a + (b - a) * i / n)) for i in range(n + 1)]
def rrect(w, h, r) = arc(w / 2 - r, h / 2 - r, r, 0, pi / 2) + arc(r - w / 2, h / 2 - r, r, pi / 2, pi) + arc(r - w / 2, r - h / 2, r, pi, 1.5 * pi) + arc(w / 2 - r, r - h / 2, r, 1.5 * pi, 2 * pi)
def corners(w, d) = [(w / 2, d / 2, 0), (-w / 2, d / 2, 0), (w / 2, -d / 2, 0), (-w / 2, -d / 2, 0)]
def plan(w, d, r, i=0) = rrect(w - 2 * i, d - 2 * i, r - i)
def tub(w, d, h, r, wall, s, p) = loft([(0, plan(w, d, r, 1)), (1, plan(w, d, r)), (h, plan(w, d, r))], steps=1)
  | cut(extrude(plan(w, d, r, wall), wall, h + 1) | cut(extrude(rrect(2 * (s + p), 2 * (s + p), p), 0, h + 2), at=corners(w, d)))

# Its cover, t thick, with a lip of four bars between the posts. Its underside is z = 0; turn it over to print it.
def cover(w, d, t, r, wall, s, p, gap=0.3) = loft([(0, plan(w, d, r)), (t - 1, plan(w, d, r)), (t, plan(w, d, r, 1))], steps=1)
  | add(box(w - 2 * (s + p + 1), 1.6, 3, z0=-2.5) | move(0, d / 2 - wall - gap - 0.8, 0) | mirror(y))
  | add(box(1.6, d - 2 * (s + p + 1), 3, z0=-2.5) | move(w / 2 - wall - gap - 0.8, 0, 0) | mirror(x))

# A round hole for an upright wall, with a 45 degree roof that needs no support.
def roofed(r) = arc(0, 0, r, 0.75 * pi, 2.25 * pi, 24) + [((sqrt(2) - 1) * r, r), ((1 - sqrt(2)) * r, r)]

_screws = corners(100 - 2 * 7, 60 - 2 * 7)
case = tub(100, 60, 27, 8, 2.4, 7, 4.2)
  | cut(hole(2.7, 28, n=24) | move(0, 0, 27), at=_screws)
  | cut(extrude(roofed(3.3), 25, 35, plane="xz") | move(0, 0, 16))
lid = cover(100, 60, 3, 8, 2.4, 7, 4.2) | cut(sunk(3.6, 7, 3) | move(0, 0, 3), at=_screws) | move(0, 0, 27)
```

A heat-set M3 insert takes a hole of Ø4 instead of 2.7. Standoffs stay in one piece with the floor when you cut them out of the hollow, like the posts.

## Gaps and hooks

```b3d
# Print this once: a peg of Ø8 and holes with a gap of 0 to 0.4 per side.
_marks = ["0", ".1", ".2", ".3", ".4"]
gauge = box(68, 20, 6, z0=0) | cut([hole(8 + 0.2 * i, 8) | move(13 * i - 26, 3, 3) for i in range(5)]) | cut([text(_marks[i], 4, 5.4, 7) | move(13 * i - 26, -6, 0) for i in range(5)])
peg = cyl(4, 14, segs=64, z0=0) | bevel(0.8)

# A snap hook of length l and thickness t with a lip s, w wide, and the slot it snaps through, with a gap g on each side.
# It bends by 1.5 * t * s / (l * l): keep that below 0.02 for one-time assembly.
def hook(l, t, s, w) = extrude([(0, -1), (t, -1), (t, l), (t + s, l), (t + s, l + 0.6), (0.3 * t, l + 4), (0, l + 4)], -w / 2, w / 2, plane="xz")
def hook_slot(t, s, w, g) = box(t + s + 2 * g, w + 2 * g, 100, at=((t - s) / 2, 0, 0))
clip = box(12, 12, 3, z0=-3) | add(hook(12, 1.6, 0.8, 6))
catch = box(16, 14, 3, z0=8.7) | cut(hook_slot(1.6, 0.8, 6, 0.3))
```
