#!/usr/bin/env python3
"""Turn the Tinkercad floor plan into src/server/InteriorPlan.luau.

plan.txt comes from the "Church Floor plan official" Tinkercad design (1 mm = 1 ft). It holds
the interior walls as a floor-level slice with holes applied, in Tinkercad world feet on a
0.25 ft grid whose origin is (-193, -119):
  W  wall rectangles, doorways cut out ("i.j.w.h" in base 36, grid cells)
  H  the same walls with doorway holes ignored, used for the headers above doors
  R  shared walls between building parts (from the imported outline), doorways cut out
  O  angled walls: cx,cy,dirx,diry,thick, then start,end pairs along the wall for each piece
  X  loose boxes: G (the courtyard marker) and S (stages), as kind,x0,y0,x1,y1
Tinkercad world feet map to survey px by px = (155 - x) / F + 430, py = (y + 115.68) / F + 220.

Run from the repo root: python3 tools/interior/generate.py
"""
import math
import os

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
F = 100 / 94  # feet per survey px
R, GX0, GY0 = 0.25, -193, -119

FLOOR = 0.55  # top of the floor slabs
DOOR = 8.55  # top of doorways, and the 8 ft ceilings
GYM_PX = (487.5, 284.4, 584.3, 386.8)  # outside of the gym walls
COURTYARD_PX = (615.0, 283.4, 636.1, 406.0)  # inside of the courtyard walls


def to_px(x, y):
    return (155 - x) / F + 430, (y + 115.68) / F + 220


def rect_px(x0, y0, x1, y1):
    ax, ay = to_px(x1, y0)
    bx, by = to_px(x0, y1)
    return ax, ay, bx, by


def inside(x, y, box):
    return box[0] <= x <= box[2] and box[1] <= y <= box[3]


# Building footprint (survey px), without the open-air porte-cochere.
FOOTPRINT = [(460, 232, 614, 415), (517, 220, 561, 233), (487, 415, 585, 432), (614, 247, 637, 429),
             (637, 252, 754, 429), (614, 429, 754, 447), (667, 447, 712, 450)]


def in_footprint(x, y):
    return any(a - 0.3 <= x <= c + 0.3 and b - 0.3 <= y <= d + 0.3 for a, b, c, d in FOOTPRINT)


def top_for(cx, cy, ring):
    """Wall top (ft) for a wall centered at survey px (cx, cy)."""
    if ring and 612.8 <= cx <= 615.2 and cy < 429:
        return 18  # west building and connector, open below the connector roof
    west = inside(cx, cy, (459, 231, 614.6, 415.5)) or inside(cx, cy, (486, 415, 586, 433)) or inside(cx, cy, (516, 219, 562, 233))
    if west:
        g = GYM_PX
        on_gym_edge = inside(cx, cy, (g[0] - 0.5, g[1] - 0.5, g[2] + 0.5, g[3] + 0.5)) and min(
            abs(cx - g[0]), abs(cx - g[2]), abs(cy - g[1]), abs(cy - g[3])) < 1.2
        return 30.5 if on_gym_edge else DOOR
    if 636.5 <= cx <= 638.5 and cy < 429:
        return 18  # connector and hall, open below the connector roof
    if cx < 636.5 and cy < 429:
        c = COURTYARD_PX
        if c[0] + 0.6 < cx < c[2] - 0.6 and c[1] + 0.6 < cy < c[3] - 0.6:
            return DOOR  # small roofed nooks inside the courtyard
        return 18
    if ring and 427.5 <= cy <= 430.5:
        return 12  # hall and entry wing, open below 12 ft
    if cy < 429:
        return 24  # sanctuary (the old fellowship hall)
    return 14.4  # entry wing


def load():
    data = {}
    for line in open(os.path.join(HERE, "plan.txt")):
        key, _, rest = line.strip().partition(" ")
        if key:
            data[key] = rest.split()
    def rects(key):
        out = []
        for s in data.get(key, []):
            i, j, w, h = (int(v, 36) for v in s.split("."))
            x0, y0, x1, y1 = GX0 + i * R, GY0 + j * R, GX0 + (i + w) * R, GY0 + (j + h) * R
            if (x1 - x0) * (y1 - y0) >= 0.2:
                out.append((x0, y0, x1, y1))
        return out
    return rects("W"), rects("H"), rects("R"), [list(map(float, s.split(","))) for s in data["O"]], [s.split(",") for s in data["X"]]


def fill_gaps(rects, max_gap=10):
    """Join collinear shared-wall pieces across doorways, for the headers above them."""
    out, used = [], set()
    rects = sorted(rects)
    for i, a in enumerate(rects):
        if i in used:
            continue
        x0, y0, x1, y1 = a
        horiz = (x1 - x0) >= (y1 - y0)
        changed = True
        while changed:
            changed = False
            for j, b in enumerate(rects):
                if j in used or j == i:
                    continue
                if horiz and abs(b[1] - y0) < 0.01 and abs(b[3] - y1) < 0.01 and -0.01 <= b[0] - x1 <= max_gap:
                    x1 = b[2]; used.add(j); changed = True
                elif not horiz and abs(b[0] - x0) < 0.01 and abs(b[2] - x1) < 0.01 and -0.01 <= b[1] - y1 <= max_gap:
                    y1 = b[3]; used.add(j); changed = True
        out.append((x0, y0, x1, y1))
    return out


def main():
    walls, heads, ring, odd, loose = load()
    boxes = []  # x0, y0, x1, y1 (px), bottom, top (ft)
    skipped = []  # walls drawn outside the modeled building
    def add(rect, lower, ring_wall=False):
        ax, ay, bx, by = rect_px(*rect)
        if not (in_footprint(ax, ay) and in_footprint(bx, by)):
            skipped.append((ax, ay, bx, by))
            return
        top = top_for((ax + bx) / 2, (ay + by) / 2, ring_wall)
        if lower:
            boxes.append((ax, ay, bx, by, FLOOR, min(top, DOOR)))
        elif top > DOOR:
            boxes.append((ax, ay, bx, by, DOOR, top))
    for r in walls:
        add(r, True)
    for r in fill_gaps(heads, max_gap=1.0):  # close slits where lower walls meet a tall wall
        add(r, False)
    for r in ring:
        add(r, True, True)
    for r in fill_gaps(ring):
        add(r, False, True)

    angled = []  # cx, cy (px), dirx, diry (px space), length (px), thick (ft), bottom, top
    for o in odd:
        cx, cy, dx, dy, thick = o[:5]
        runs = list(zip(o[5::2], o[6::2]))
        pdx, pdy = -dx, dy  # world x is mirrored in survey px
        def piece(s0, s1, bottom, top):
            mid = (s0 + s1) / 2
            px_, py_ = to_px(cx + dx * mid, cy + dy * mid)
            angled.append((px_, py_, pdx, pdy, (s1 - s0) / F, max(thick, 0.5), bottom, top))
        px_, py_ = to_px(cx, cy)
        top = top_for(px_, py_, False)
        for s0, s1 in runs:
            piece(s0, s1, FLOOR, min(top, DOOR))
        if top > DOOR:
            piece(min(r[0] for r in runs), max(r[1] for r in runs), DOOR, top)

    stages, marker = [], None
    for kind, *v in loose:
        ax, ay, bx, by = rect_px(*map(float, v))
        if kind == "S":
            stages.append((ax, ay, bx, by))
        elif kind == "G":
            marker = ((ax + bx) / 2, (ay + by) / 2)

    f = lambda v: f"{v:.2f}".rstrip("0").rstrip(".")
    lines = [
        "--!strict",
        "-- GENERATED by tools/interior/generate.py from the Tinkercad floor plan. Do not edit by hand.",
        "-- Survey px and feet. Walls: {x0, y0, x1, y1, bottomFt, topFt}. Angled walls:",
        "-- {cx, cy, dirX, dirY, lengthPx, thickFt, bottomFt, topFt}. Stages: {x0, y0, x1, y1}.",
        "",
        "return table.freeze({",
        "\twalls = table.freeze({",
    ]
    lines += ["\t\t{ " + ", ".join(f(v) for v in b) + " }," for b in boxes]
    lines += ["\t}),", "\tangled = table.freeze({"]
    lines += ["\t\t{ " + ", ".join(f(v) for v in a) + " }," for a in angled]
    lines += ["\t}),", "\tstages = table.freeze({"]
    lines += ["\t\t{ " + ", ".join(f(v) for v in s) + " }," for s in stages]
    lines += ["\t}),", f"\tplayground = Vector2.new({f(marker[0])}, {f(marker[1])}),", "})", ""]
    path = os.path.join(ROOT, "src", "server", "InteriorPlan.luau")
    open(path, "w").write("\n".join(lines))
    print(f"{len(boxes)} walls, {len(angled)} angled, {len(stages)} stages -> {path}")
    for s in stages:
        print("stage px", [round(v, 1) for v in s])
    print("playground px", [round(v, 1) for v in marker])
    if skipped:
        print(f"skipped {len(skipped)} wall pieces outside the building footprint")


main()
