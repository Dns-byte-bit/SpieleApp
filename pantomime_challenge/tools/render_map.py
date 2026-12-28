"""Rendert die Spielkarte (assets/map) mit Blender: Dschungel, Figuren, Ziel.

  pip install bpy pillow
  python tools/render_map.py ZIEL [--preview] [map] [pawns] [goal]

`map` schreibt auch lib/game/map_path.dart mit der Lage der Felder im Bild.
"""
import math
import os
import random
import sys

import bpy
import numpy as np
from mathutils import Vector
from PIL import Image

args = [a for a in sys.argv[1:] if a != '--preview']
PREVIEW = '--preview' in sys.argv
OUT, WHAT = args[0], args[1:] or ['map', 'pawns', 'goal']

FIELDS = 30          # Felder nach dem Start
WIDTH, LENGTH = 10, 43   # Welt: Breite und Tiefe der Landschaft
TILT = math.radians(42)  # 0 = senkrecht von oben
CY, SY = math.cos(TILT), math.sin(TILT)
PX = (1080, round(1080 * LENGTH * CY / WIDTH))
TEAMS = {'rot': 'FF5420', 'blau': '2F62FF', 'gruen': '12A566', 'lila': '9A4DFF'}
rnd = random.Random(7)


def lin(h):
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple(v / 12.92 if v <= .04045 else ((v + .055) / 1.055) ** 2.4 for v in c)


def mat(h, rough=.35, coat=.35, glow=0):
    m = bpy.data.materials.new(h)
    m.use_nodes = True
    b = m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = (*lin(h), 1)
    b.inputs['Roughness'].default_value = rough
    b.inputs['Coat Weight'].default_value = coat
    b.inputs['Coat Roughness'].default_value = .1
    if glow:
        b.inputs['Emission Color'].default_value = (*lin(h), 1)
        b.inputs['Emission Strength'].default_value = glow
    return m


def done(m, smooth=True):
    o = bpy.context.object
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    o.data.materials.clear()
    o.data.materials.append(m)
    if smooth:
        bpy.ops.object.shade_smooth()
    return o


def ball(r, at, m, scale=(1, 1, 1), rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=r, location=at, rotation=rot, segments=32, ring_count=16)
    bpy.context.object.scale = scale
    return done(m)


def bevel(o, w, seg=4):
    b = o.modifiers.new('b', 'BEVEL')
    b.width, b.segments, b.limit_method = w, seg, 'ANGLE'
    bpy.context.view_layer.objects.active = o
    bpy.ops.object.modifier_apply(modifier='b')
    return o


def box(size, at, m, rot=0, w=.08):
    bpy.ops.mesh.primitive_cube_add(size=1, location=at, rotation=(0, 0, rot))
    bpy.context.object.scale = size
    return bevel(done(m), w)


def cone(r1, r2, h, at, m, w=.06, n=48, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cone_add(radius1=r1, radius2=r2, depth=h, location=at, vertices=n, rotation=rot)
    return bevel(done(m), w)


def ring(big, small, at, m):
    bpy.ops.mesh.primitive_torus_add(location=at, major_radius=big, minor_radius=small, major_segments=48)
    return done(m)


def join(parts):
    bpy.ops.object.select_all(action='DESELECT')
    for p in parts:
        p.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.join()
    return bpy.context.object


def ribbon(points, width, flat, z, m):
    """Weiches, gewölbtes Band durch die Punkte: Weg oder Fluss."""
    c = bpy.data.curves.new('band', 'CURVE')
    c.dimensions, c.bevel_depth, c.bevel_resolution, c.use_fill_caps = '3D', width, 8, True
    s = c.splines.new('POLY')
    s.points.add(len(points) - 1)
    for p, (x, y) in zip(s.points, points):
        p.co = (x, y, 0, 1)
    o = bpy.data.objects.new('band', c)
    bpy.context.scene.collection.objects.link(o)
    o.scale, o.location = (1, 1, flat), (0, 0, z)
    c.materials.append(m)
    return o


def scene(px, center, ortho, transparent):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    sc.world = bpy.data.worlds.new('w')
    sc.world.use_nodes = True
    bg = sc.world.node_tree.nodes['Background']
    bg.inputs[0].default_value, bg.inputs[1].default_value = (.75, .9, 1, 1), .55
    sun = bpy.data.lights.new('s', 'SUN')
    sun.energy, sun.angle, sun.color = 3.6, .12, (1, .94, .82)
    so = bpy.data.objects.new('s', sun)
    so.rotation_euler = Vector((.62, .5, -1)).to_track_quat('-Z', 'Y').to_euler()
    sc.collection.objects.link(so)
    cam = bpy.data.cameras.new('c')
    cam.type, cam.ortho_scale, cam.clip_end = 'ORTHO', ortho, 200
    cam.sensor_fit = 'HORIZONTAL'
    co = bpy.data.objects.new('c', cam)
    co.rotation_euler = (TILT, 0, 0)
    co.location = Vector((*center, 0)) + Vector((0, -SY, CY)) * 60
    sc.collection.objects.link(co)
    sc.camera = co
    sc.render.engine = 'CYCLES'
    sc.cycles.samples = 10 if PREVIEW else 56
    sc.cycles.use_denoising = True
    sc.view_settings.view_transform = 'Standard'
    sc.render.film_transparent = transparent
    sc.render.resolution_x, sc.render.resolution_y = px
    sc.render.resolution_percentage = 40 if PREVIEW else 100


def shoot(name):
    png = os.path.abspath(os.path.join(OUT, name + '.png'))
    bpy.context.scene.render.filepath = png
    bpy.ops.render.render(write_still=True)
    im = Image.open(png)
    im.load()
    os.remove(png)
    return im


# ------------------------------------------------------------------ Karte

def trail():
    """Schlangenweg, in gleich lange Schritte geteilt."""
    ys = np.linspace(-LENGTH / 2 + 4.6, LENGTH / 2 - 9.4, 4000)
    t = (ys - ys[0]) / (ys[-1] - ys[0])
    xs = 2.95 * np.sin(t * math.pi * 2 * 4 + .2) * (.9 + .1 * np.cos(t * 23))
    d = np.concatenate([[0], np.cumsum(np.hypot(np.diff(xs), np.diff(ys)))])
    even = np.linspace(0, d[-1], FIELDS + 1)
    return list(zip(xs[::20], ys[::20])), list(zip(np.interp(even, d, xs), np.interp(even, d, ys)))


def palm():
    trunk, leaf, leaf2, nut = mat('A9663A', .6, .1), mat('1FA24A'), mat('35C25A'), mat('7A3F1C')
    parts, h = [], 2.5
    for i in range(9):
        z = h * i / 9
        parts.append(cone(.2 - i * .008, .15 - i * .006, .34, (.5 * (i / 9) ** 2, 0, z + .15), trunk, .03, 20))
    top = Vector((.5, 0, h + .05))
    for i in range(8):
        a = i * math.tau / 8 + .2
        d = Vector((math.cos(a), math.sin(a), 0))
        for k, (r, dz, tilt) in enumerate([(.55, .12, .1), (1.08, -.12, .6)]):
            parts.append(ball(1, top + d * r + Vector((0, 0, dz)), leaf if i % 2 else leaf2, (.45, .2, .07), (0, tilt, a)))
    for a in (.4, 2.5, 4.6):
        parts.append(ball(.15, top + Vector((math.cos(a) * .2, math.sin(a) * .2, -.15)), nut))
    return join(parts), 1.25, 2.7


def tree(a, b):
    trunk, m1, m2 = mat('8A4E2A', .6, .1), mat(a), mat(b)
    parts = [cone(.24, .17, 1.3, (0, 0, .65), trunk, .04, 20), ball(.85, (0, 0, 1.75), m1, (1, 1, .85))]
    for i in range(6):
        t = i * math.tau / 6
        parts.append(ball(.5, (math.cos(t) * .6, math.sin(t) * .6, 1.55 + .12 * (i % 2)), m1))
    parts += [ball(.5, (-.2, -.25, 2.25), m2), ball(.36, (.35, .1, 2.3), m2)]
    return join(parts), 1.0, 2.6


def bush(a, b):
    m1, m2 = mat(a), mat(b)
    return join([ball(.42, (0, 0, .28), m1), ball(.34, (.38, .05, .22), m1), ball(.32, (-.36, .02, .2), m1),
                 ball(.24, (-.08, -.22, .46), m2)]), .7, .7


def fern():
    m = mat('58D264')
    parts = []
    for i in range(7):
        a = i * math.tau / 7
        parts.append(ball(1, (math.cos(a) * .34, math.sin(a) * .34, .3), m, (.42, .12, .05), (0, -.55, a)))
    return join(parts), .7, .6


def flower(h):
    stem, m, mid = mat('2FA84F'), mat(h), mat('FFD02E')
    parts = [cone(.05, .05, .5, (0, 0, .25), stem, .01, 12)]
    for i in range(5):
        a = i * math.tau / 5
        parts.append(ball(.17, (math.cos(a) * .2, math.sin(a) * .2 - .03, .56), m, (1, 1, .55)))
    parts.append(ball(.13, (0, -.03, .64), mid))
    return join(parts), .4, .65


def mushroom():
    red, white = mat('F23B3B'), mat('FFF4E4')
    parts = [cone(.16, .13, .5, (0, 0, .25), white, .04, 24), ball(.4, (0, 0, .52), red, (1, 1, .7))]
    for x, y, z in [(-.15, -.25, .68), (.16, -.2, .7), (.0, .0, .8), (.3, -.02, .62), (-.32, 0, .6)]:
        parts.append(ball(.07, (x, y, z), white))
    return join(parts), .45, .85


def rock():
    m, moss = mat('9AA3B5', .6, .1), mat('4DBB55', .6, .1)
    return join([ball(.5, (0, 0, .2), m, (1.1, .9, .75), (0, .2, .3)), ball(.3, (.5, -.1, .12), m, (1, .9, .8)),
                 ball(.34, (-.05, .02, .42), moss, (1.1, 1, .5))]), .75, .65


def temple():
    """Stufentempel mit leuchtendem Eingang."""
    stone, stone2, moss, dark = mat('E3C48D', .6, .1), mat('CFA868', .6, .1), mat('4DBB55', .6, .1), mat('3A1D10', .8, 0)
    parts = [box((4.6 - i * .95, 3.4 - i * .7, .62), (0, 0, .31 + i * .6), stone if i % 2 == 0 else stone2) for i in range(4)]
    parts += [box((1.0, .5, .2), (0, -1.95 + i * .27, .1 + i * .2), stone2, w=.03) for i in range(11)]
    parts += [box((1.45, 1.1, .95), (0, 0, 2.85), stone), box((1.8, 1.35, .24), (0, 0, 3.42), stone2),
              box((.55, .1, .68), (0, -.54, 2.72), dark, w=.02), ball(.2, (0, -.6, 3.44), mat('FFB52E', glow=2.5))]
    for x, y, z in [(-1.9, -1.4, .62), (1.5, -1.1, 1.22), (2.0, -.9, .62), (-1.2, -.7, 1.82), (.8, -.55, 3.52)]:
        parts.append(ball(.3, (x, y, z), moss, (1.3, 1, .4)))
    return join(parts)


def totem():
    wood, face, eye = mat('C9853F', .6, .1), mat('F2B45C', .5, .2), mat('FFF4D8', glow=.4)
    parts = []
    for i, c in enumerate(['E8472E', 'F2B45C', '27B0C9']):
        z = .42 + i * .8
        parts += [cone(.46, .46, .76, (0, 0, z), mat(c, .5, .2), .12, 32), ball(.13, (-.18, -.42, z + .1), eye),
                  ball(.13, (.18, -.42, z + .1), eye), ball(.055, (-.18, -.54, z + .1), mat('26120A')),
                  ball(.055, (.18, -.54, z + .1), mat('26120A')), box((.42, .12, .1), (0, -.44, z - .18), mat('26120A'), w=.04)]
    parts += [ball(.5, (-.55, 0, 1.3), wood, (.9, .2, .35), (0, .5, 0)), ball(.5, (.55, 0, 1.3), wood, (.9, .2, .35), (0, -.5, 0))]
    return join(parts), .8, 2.6


def volcano():
    earth, lava = mat('7B4A3A', .7, .05), mat('FF6A1A', .4, .2, 2.2)
    parts = [cone(2.3, .75, 2.7, (0, 0, 1.35), earth, .2, 40), ball(.72, (0, 0, 2.62), lava, (1, 1, .35))]
    for a, l in [(-1.9, 1.5), (-1.25, .9), (-2.5, .7)]:
        for k in range(12):
            t = k / 11 * l / 1.5
            r = .74 + 1.55 * t
            parts.append(ball(.17 - .05 * t, (math.cos(a) * r, math.sin(a) * r, 2.72 - 2.7 * t), lava))
    for i, (x, z, r) in enumerate([(.1, 3.3, .4), (.5, 3.7, .5), (.25, 4.25, .6)]):
        parts.append(ball(r, (x, .3, z), mat('F4F1F6', .8, 0)))
    return join(parts)


def build_map():
    scene(PX, (0, 0), WIDTH, False)
    path, fields = trail()
    top, bottom = LENGTH / 2, -LENGTH / 2

    grass = mat('3DB554', .75, .05)
    bpy.ops.mesh.primitive_plane_add(size=1)
    bpy.context.object.scale = (WIDTH + 8, LENGTH + 16, 1)
    done(grass)
    # flache helle und dunkle Flecken im Gras
    for i in range(46):
        c = mat(rnd.choice(['49C25F', '34A84C']), .75, .05)
        ball(1, (rnd.uniform(-5.5, 5.5), rnd.uniform(bottom + 5, top), 0), c, (rnd.uniform(.7, 1.7), rnd.uniform(.5, 1.2), .02))
    # Strand und Meer am Start
    ribbon([(x, bottom + 1.2 + .35 * math.sin(x * .9)) for x in np.linspace(-9, 9, 60)], 3.9, .05, -.02, mat('FFDF8E', .8, 0))
    ribbon([(x, bottom - 1.6 + .3 * math.sin(x * 1.1)) for x in np.linspace(-9, 9, 60)], 3.0, .075, -.02, mat('EAFBFF', .3, .5))
    ribbon([(x, bottom - 1.85 + .3 * math.sin(x * 1.1)) for x in np.linspace(-9, 9, 60)], 3.0, .09, -.02, mat('21B7E0', .12, .8))

    # Zwei Flüsse, die der Weg über Steine quert
    rivers = []
    for y0, slope, amp in [(-6.2, .22, .8), (8.2, -.2, .7)]:
        pts = [(x, y0 + slope * x + amp * math.sin(x * .8)) for x in np.linspace(-8, 8, 90)]
        ribbon(pts, 1.22, .06, -.01, mat('FFDF8E', .8, 0))
        ribbon(pts, 1.0, .10, -.01, mat('21B7E0', .12, .8))
        rivers += pts

    def wet(x, y, r):
        return any((x - a) ** 2 + (y - b) ** 2 < r * r for a, b in rivers)

    # Erdweg, an den Flüssen unterbrochen
    run = []
    for p in path + [None]:
        if p is not None and not wet(*p, 1.25):
            run.append(p)
        elif run:
            ribbon(run, .62, .1, -.005, mat('E9BE7A', .85, 0))
            run = []

    stone, rim = mat('FFF6E6', .4, .3), mat('D9B98A', .6, .1)
    for x, y in fields:
        cone(.7, .66, .16, (x, y, .08), rim, .06)
        cone(.6, .56, .12, (x, y, .17), stone, .05)

    # Große Bauten
    solids = []

    def place(o, x, y, r, h, s=1, rot=0):
        o.location, o.scale, o.rotation_euler = (x, y, 0), (s,) * 3, (0, 0, rot)
        solids.append((x, y, r * s, h * s))

    place(temple(), -.9, top - 5.6, 2.5, 3.8, .95)
    place(volcano(), 3.3, top - 5.0, 2.2, 3.4, .8)

    def free(x, y, r, h):
        for a, b in fields + path[::4]:
            big = .95 if (a, b) in fields else .55
            # Was hoch ist, verdeckt im Bild alles, was dahinter liegt.
            if abs(x - a) < r + big and y - r - big < b < y + r + h * SY / CY + big * .5:
                return False
        if wet(x, y, r + 1.0) or y < bottom + 2.4:
            return False
        return all(math.hypot(x - a, y - b) > (r + q) * .8 for a, b, q, _ in solids)

    kinds = [  # Bauplan, Anzahl, Größe
        (totem(), 4, (.8, .95)), (palm(), 26, (.8, 1.1)), (tree('178F43', '2DB458'), 26, (.8, 1.15)),
        (tree('0F7F5A', '25A877'), 16, (.8, 1.1)), (tree('E2487F', 'FF7FA8'), 5, (.7, .85)), (rock(), 18, (.6, 1.1)),
        (bush('1C9A48', '49CC62'), 60, (.6, 1.1)), (mushroom(), 14, (.6, 1)), (fern(), 60, (.6, 1.1)),
        (flower('FF5C9A'), 34, (.7, 1.1)), (flower('FFFFFF'), 26, (.7, 1.1)), (flower('8A5CFF'), 22, (.7, 1.1)),
    ]
    for (proto, r, h), count, (lo, hi) in kinds:
        n = 0
        for _ in range(4000):
            if n == count:
                break
            x, y, s = rnd.uniform(-5.2, 5.2), rnd.uniform(bottom + 2.4, top + 1.5), rnd.uniform(lo, hi)
            if not free(x, y, r * s, h * s):
                continue
            o = bpy.data.objects.new('x', proto.data)
            bpy.context.scene.collection.objects.link(o)
            keep = proto.data.materials and count == 4
            place(o, x, y, r, h, s, rnd.uniform(-.3, .3) if keep else rnd.uniform(0, math.tau))
            n += 1
        print('gesetzt', n, 'von', count)
        bpy.data.objects.remove(proto)

    im = shoot('jungle').convert('RGB')
    im.save(os.path.join(OUT, 'jungle.webp'), quality=88, method=6)
    dots = []
    for x, y in fields:
        dots.append((x / WIDTH + .5, .5 - (y * CY + .23 * SY) / (LENGTH * CY)))
    dart = ',\n'.join(f'  Offset({x:.4f}, {y:.4f})' for x, y in dots)
    with open('lib/game/map_path.dart', 'w') as f:
        f.write("import 'dart:ui';\n\n/// Von tools/render_map.py erzeugt: Lage der Felder im Kartenbild, 0 bis 1.\n"
                f'/// Feld 0 ist der Start.\nconst mapAspect = {PX[0]} / {PX[1]};\nconst mapPath = [\n{dart},\n];\n')


# ---------------------------------------------------------- Figuren, Ziel

def sprite(name, build):
    """Quadratisches Bild, 3 Einheiten breit, der Fuß steht bei 50 % / 78 %."""
    side = 420
    up = (.78 - .5) * 3
    scene((side, side), (0, up / CY), 3, True)
    build()
    bpy.ops.mesh.primitive_plane_add(size=40)
    bpy.context.object.is_shadow_catcher = True
    a = np.asarray(shoot(name).convert('RGBA')).astype(float)
    n = a.shape[0]
    e = np.minimum(np.arange(n), n - 1 - np.arange(n))
    edge = np.clip(np.minimum.outer(e, e) / (n * .1), 0, 1)
    soft = a[..., 3] < 250
    a[..., 3] = np.where(soft, a[..., 3] * edge * .8, a[..., 3])
    Image.fromarray(a.clip(0, 255).astype('uint8')).save(os.path.join(OUT, name + '.webp'), quality=92, alpha_quality=95, method=6)


def pawn(h):
    """Spielfigur mit Entdeckerhut."""
    def build():
        m, hat, band = mat(h, .2, .7), mat('FFE9C2', .5, .2), mat('8A4E2A', .5, .2)
        cone(.52, .46, .2, (0, 0, .1), m, .08)
        cone(.4, .2, .95, (0, 0, .62), m, .08)
        ring(.24, .08, (0, 0, 1.06), m)
        ball(.4, (0, 0, 1.4), m)
        ball(.6, (0, 0, 1.58), hat, (1, 1, .1))
        ball(.4, (0, 0, 1.62), hat, (1, 1, .85))
        ring(.39, .045, (0, 0, 1.68), band)
    return build


def flag():
    pole, cloth, gold = mat('FFF6E6', .4, .3), mat('FF5420', .3, .5), mat('FFC31F', .2, .8)
    cone(.42, .36, .18, (0, 0, .09), gold, .06)
    cone(.065, .065, 2.0, (0, 0, 1.05), pole, .02, 24)
    ball(.14, (0, 0, 2.1), gold)
    n = 24
    verts, faces = [], []
    for i in range(n + 1):
        x = i / n * 1.05
        y = -.12 * math.sin(x * 5.2) * (x / 1.05)
        verts += [(x + .05, y, 1.95 - .1 * x), (x + .05, y, 1.22 + .02 * x)]
    faces = [(2 * i, 2 * i + 1, 2 * i + 3, 2 * i + 2) for i in range(n)]
    me = bpy.data.meshes.new('f')
    me.from_pydata(verts, [], faces)
    o = bpy.data.objects.new('f', me)
    bpy.context.scene.collection.objects.link(o)
    s = o.modifiers.new('s', 'SOLIDIFY')
    s.thickness = .06
    me.materials.append(cloth)
    for p in me.polygons:
        p.use_smooth = True


os.makedirs(OUT, exist_ok=True)
if 'map' in WHAT:
    build_map()
if 'pawns' in WHAT:
    for n, h in TEAMS.items():
        sprite('pawn_' + n, pawn(h))
if 'goal' in WHAT:
    sprite('goal', flag)
