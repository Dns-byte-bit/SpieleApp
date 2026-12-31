"""Rendert die 3D-Objekte der App (assets/objects) mit Blender.

  pip install bpy pillow
  python tools/render_objects.py ORDNER_MIT_SCHRIFT/TitanOne.ttf ZIEL [--preview] name ...

Der Name `icon` baut aus dem P das App-Icon (assets/icon). Danach
`dart run flutter_launcher_icons` ausführen.

Jedes Objekt kommt freigestellt mit weichem Schatten heraus. Farben stehen
auch in lib/game/game_mode.dart und sollten dort zusammenpassen.
"""
import math
import os
import sys

import bpy
import numpy as np
from mathutils import Vector
from PIL import Image

args = [a for a in sys.argv[1:] if a != '--preview']
PREVIEW = '--preview' in sys.argv
FONT, OUT, NAMES = args[0], args[1], args[2:]

COLORS = {
    'pantomime': '2F62FF', 'draw': 'F0408C', 'explain': '17A866', 'taboo': '7A35E0',
    'sound': 'FFB21E', 'mix': '2FC0EA', 'wavelength': 'B4DC2A', 'pokerface': '2F2C78', 'hush': '0B7F86', 'home': 'FF5420', 'neutral': 'DDDDE6',
}


def lin(h):
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple(v / 12.92 if v <= .04045 else ((v + .055) / 1.055) ** 2.4 for v in c)


def mat(color, rough=.22, coat=.6):
    m = bpy.data.materials.new('m')
    m.use_nodes = True
    b = m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = (*color, 1)
    b.inputs['Roughness'].default_value = rough
    b.inputs['Coat Weight'].default_value = coat
    b.inputs['Coat Roughness'].default_value = .08
    b.inputs['Subsurface Weight'].default_value = .1
    b.inputs['Subsurface Radius'].default_value = (.3, .12, .08)
    return m


def puff(o, voxel, it, m):
    """Verschmilzt und rundet ein Objekt, als wäre es aufgeblasen."""
    r = o.modifiers.new('r', 'REMESH')
    r.mode, r.voxel_size, r.use_smooth_shade = 'VOXEL', voxel, True
    s = o.modifiers.new('s', 'SMOOTH')
    s.iterations, s.factor = it, .5
    o.data.materials.clear()
    o.data.materials.append(m)
    return o


def only(o):
    bpy.ops.object.select_all(action='DESELECT')
    o.select_set(True)
    bpy.context.view_layer.objects.active = o


def bake():
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    return bpy.context.object


def join(obs):
    bpy.ops.object.select_all(action='DESELECT')
    for o in obs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = obs[0]
    bpy.ops.object.join()
    return bake()


def ball(r, at=(0, 0, 0), scale=(1, 1, 1)):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=r, location=at, segments=48, ring_count=24)
    bpy.context.object.scale = scale
    return bake()


def ring(big, small, at=(0, 0, 0), rot=(math.pi / 2, 0, 0)):
    bpy.ops.mesh.primitive_torus_add(location=at, rotation=rot, major_radius=big, minor_radius=small,
                                     major_segments=72, minor_segments=24)
    return bake()


def tube(r, depth, at=(0, 0, 0), rot=(0, 0, 0), top=None):
    bpy.ops.mesh.primitive_cone_add(radius1=r, radius2=r if top is None else top, depth=depth,
                                    location=at, rotation=rot, vertices=72)
    return bake()


def box(size, at=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(size=1, location=at)
    bpy.context.object.scale = size
    return bake()


def rod(a, b, r):
    a, b = Vector(a), Vector(b)
    d = b - a
    bpy.ops.mesh.primitive_cylinder_add(radius=r, depth=d.length, location=(a + b) / 2, vertices=32,
                                        rotation=d.to_track_quat('Z', 'Y').to_euler())
    return [bake(), ball(r, a), ball(r, b)]


WHITE = lambda: mat((.9, .88, .86), .3, .4)
INK = lambda: mat((.02, .01, .03))


def letter(ch, base):
    c = bpy.data.curves.new(ch, 'FONT')
    c.body, c.font, c.size, c.extrude = ch, bpy.data.fonts.load(FONT), 1, .17
    c.align_x = c.align_y = 'CENTER'
    o = bpy.data.objects.new(ch, c)
    bpy.context.scene.collection.objects.link(o)
    only(o)
    bpy.ops.object.convert(target='MESH')
    o = bpy.context.object
    bpy.ops.object.origin_set(type='ORIGIN_GEOMETRY', center='BOUNDS')
    puff(o, .014, 26, base)
    o.location = (0, 0, 0)
    o.rotation_euler = (math.pi / 2 - .1, 0, 0)
    o.scale = (3.6,) * 3
    return []


def glove(base):
    w = WHITE()
    hand = [ball(.5, scale=(1, .55, 1.05))]
    for a, b in [((-.3, 0, .3), (-.46, 0, .98)), ((0, 0, .4), (0, 0, 1.16)),
                 ((.29, 0, .3), (.45, 0, .96)), ((.36, 0, -.08), (.88, -.05, .3))]:
        hand += rod(a, b, .175)
    return [puff(join(hand), .03, 9, w),
            puff(ring(.33, .17, (0, 0, -.6), (0, 0, 0)), .03, 4, w),
            puff(tube(.36, .7, (0, 0, -1.02)), .03, 8, base)]


def pencil(base):
    w = WHITE()
    return [puff(tube(.4, 2, (0, 0, .15)), .03, 9, base),
            puff(tube(.4, .66, (0, 0, -1.16), (math.pi, 0, 0), .1), .03, 7, w),
            puff(ball(.16, (0, 0, -1.48)), .03, 2, INK()),
            puff(tube(.44, .5, (0, 0, 1.3)), .03, 9, w)]


def bubble(base):
    tail = tube(.02, .9, (-.62, 0, -.95), (0, .5, 0), .34)
    b = puff(join([box((2.7, .8, 1.75), (0, 0, .15)), tail]), .04, 34, base)
    w = WHITE()
    return [b] + [puff(ball(.2, (x, -.42, .18), (1, .6, 1)), .03, 2, w) for x in (-.68, 0, .68)]


def ban(base):
    r = 1.0
    d = r * .7
    sign = join([ring(r, .27)] + rod((-d, 0, d), (d, 0, -d), .24))
    return [puff(sign, .03, 8, base), puff(ball(.8, (0, .28, 0), (1, .3, 1)), .03, 2, WHITE())]


def speaker(base):
    w, k = WHITE(), INK()
    out = [puff(box((2.0, 1.1, 2.9)), .035, 40, base)]
    for z, r in ((-.52, .78), (.9, .4)):
        out += [puff(ring(r, .13, (0, -.52, z)), .03, 3, w),
                puff(ball(r * .92, (0, -.45, z), (1, .3, 1)), .03, 3, k),
                puff(ball(r * .36, (0, -.72, z), (1, .6, 1)), .03, 2, base)]
    return out


def dice(base):
    w, k, out = WHITE(), INK(), []
    for m, pm, at, rot, size, pips in (
            (base, w, (-.42, -.1, .42), (.25, .3, .45), 1.5, ((-1, 1), (1, -1), (0, 0), (-1, -1), (1, 1))),
            (w, k, (.78, -.35, -.8), (.2, -.35, -.5), 1.12, ((-1, 1), (1, -1), (0, 0)))):
        bpy.ops.object.empty_add()
        e = bpy.context.object
        parts = [puff(box((size,) * 3), .035, 34, m)]
        h, q = size / 2, size * .25
        parts += [puff(ball(size * .1, (x * q, -h, z * q), (1, .45, 1)), .02, 1, pm) for x, z in pips]
        side = -1 if rot[2] > 0 else 1
        parts += [puff(ball(size * .1, (side * h, y * q, z * q), (.45, 1, 1)), .02, 1, pm)
                  for y, z in ((-1, -1), (1, 1))]
        parts += [puff(ball(size * .1, (0, 0, h), (1, 1, .45)), .02, 1, pm)]
        for p in parts:
            p.parent = e
        e.location, e.rotation_euler = at, rot
        out.append(e)
    return out


def dial(base):
    disc = tube(1.45, .6, rot=(math.pi / 2, 0, 0))
    only(disc)
    bpy.ops.object.mode_set(mode='EDIT')
    bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.mesh.bisect(plane_co=(0, 0, -.15), plane_no=(0, 0, 1), clear_inner=True, use_fill=True)
    bpy.ops.object.mode_set(mode='OBJECT')
    w, k = WHITE(), INK()
    out = [puff(disc, .035, 16, base)]
    for i in range(5):
        a = math.pi * (.1 + .2 * i)
        d = Vector((math.cos(a), 0, math.sin(a)))
        at = d * .88 + Vector((0, -.3, 0))
        out.append(puff(join(rod(at, d * 1.12 + Vector((0, -.3, 0)), .07)), .02, 1, w))
    a = math.pi * .36
    tip = Vector((math.cos(a) * .98, -.46, math.sin(a) * .98))
    out.append(puff(join(rod((0, -.46, 0), tip, .1)), .025, 2, k))
    out.append(puff(ball(.27, (0, -.44, 0), (1, .7, 1)), .03, 1, k))
    return out


def cup(base):
    gold, w = mat(lin('FFC21A')), WHITE()
    body = join([ball(.86, (0, 0, .45), (1, .85, 1.1)), tube(.16, .9, (0, 0, -.7)),
                 tube(.7, .28, (0, 0, -1.2), top=.55)])
    only(body)
    bpy.ops.object.mode_set(mode='EDIT')
    bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.mesh.bisect(plane_co=(0, 0, .95), plane_no=(0, 0, 1), clear_outer=True, use_fill=True)
    bpy.ops.object.mode_set(mode='OBJECT')
    out = [puff(body, .03, 10, gold), puff(ring(.74, .11, (0, 0, .96), (0, 0, 0)), .03, 2, w)]
    return out + [puff(ring(.4, .11, (s * .92, 0, .45)), .03, 2, gold) for s in (-1, 1)]


def clock(base):
    w, k, c = WHITE(), INK(), mat(lin('FF5420'))
    out = [puff(tube(1.05, .6, rot=(math.pi / 2, 0, 0)), .035, 14, w),
           puff(ring(1.05, .19, (0, -.12, 0)), .03, 2, c)]
    out += [puff(join(rod((0, -.42, 0), p, .08)), .025, 1, k) for p in ((0, -.42, .62), (.42, -.42, .16))]
    for s in (-1, 1):
        out.append(puff(ball(.38, (s * .82, 0, 1.12), (1, .8, .75)), .03, 2, c))
        out.append(puff(join(rod((s * .7, 0, -.85), (s * .98, 0, -1.3), .13)), .03, 1, c))
    return out


def check(base):
    pts = ((-1.05, 0, .05), (-.3, 0, -.75), (1.1, 0, .85))
    return [puff(join(rod(pts[0], pts[1], .32) + rod(pts[1], pts[2], .32)), .035, 6, WHITE())]


def mask(base):
    w, k, band = WHITE(), INK(), mat(lin('FF5420'))
    out = [puff(ball(1.18, (0, 0, 0), (1, .42, 1.12)), .035, 6, w),
           puff(join([ball(.56, (s * .52, -.24, .3), (1.12, .62, .82)) for s in (-1, 1)]
                     + rod((-1.12, .02, .36), (1.12, .02, .36), .2)
                     + rod((-.4, -.4, .34), (.4, -.4, .34), .24)), .03, 8, band)]
    for s in (-1, 1):
        out.append(puff(ball(.31, (s * .5, -.5, .3), (1, .5, .95)), .025, 2, w))
        out.append(puff(ball(.155, (s * .5 + .13, -.65, .27), (1, .5, 1)), .02, 1, k))
    # Schiefes Grinsen: eine Seite höher
    pts = [(x, -.5 + .16 * x * x, -.62 + .5 * (x - .02) ** 2 + (.22 * x if x > 0 else 0))
           for x in (-.4 + .1 * i for i in range(11))]
    smile = [o for a, b in zip(pts, pts[1:]) for o in rod(a, b, .07)]
    return out + [puff(join(smile), .02, 3, k)]


def hush(base):
    w, k, tape = WHITE(), INK(), mat(lin('FF5420'))
    out = [puff(ball(1.18, (0, 0, 0), (1, .42, 1.12)), .035, 6, w)]
    for s in (-1, 1):
        out.append(puff(ball(.2, (s * .44, -.46, .38), (.85, .5, 1.25)), .02, 2, k))
        out.append(puff(ball(.06, (s * .44 - .05, -.57, .48), (1, .5, 1)), .015, 1, w))
        # Pflaster über Kreuz auf dem Mund
        a, b = (-.6, -.34, -.38 - s * .27), (.6, -.34, -.38 + s * .27)
        mid = (0, -.52 - (.03 if s > 0 else 0), -.38)
        out.append(puff(join(rod(a, mid, .15) + rod(mid, b, .15)), .025, 8, tape))
    return out


# Name: (Bauplan, Farbe, Neigung, Größe)
OBJECTS = {
    'pantomime': (glove, 'pantomime', (.1, .25, .15), 1.12),
    'draw': (pencil, 'draw', (.15, .62, 0), .98),
    'explain': (bubble, 'explain', (.1, -.1, .3), 1),
    'taboo': (ban, 'taboo', (.12, 0, .35), 1.05),
    'sound': (speaker, 'sound', (.12, .2, -.38), .94),
    'mix': (dice, 'mix', (0, 0, 0), 1.02),
    'wavelength': (dial, 'wavelength', (.12, -.12, .25), 1.02),
    'pokerface': (mask, 'pokerface', (.08, .1, .28), 1.02),
    'hush': (hush, 'hush', (.08, .1, .28), 1.02),
    'win': (cup, 'home', (.18, .12, -.2), 1.02),
    'timeup': (clock, 'home', (.05, -.14, .25), .98),
    'right': (check, 'neutral', (.1, 0, .2), 1.1),
}


def area(at, energy, size):
    light = bpy.data.lights.new('l', 'AREA')
    light.energy, light.size = energy, size
    o = bpy.data.objects.new('l', light)
    bpy.context.scene.collection.objects.link(o)
    o.location = at
    o.rotation_euler = (-Vector(at)).to_track_quat('-Z', 'Y').to_euler()


def soften(im, color, edge=110):
    """Färbt den Schatten im Ton der Wand und lässt ihn zum Bildrand auslaufen."""
    a = np.asarray(im).astype(float)
    tint = np.array([int(color[i:i + 2], 16) for i in (0, 2, 4)]) * .3
    shadow = np.clip(1 - a[..., :3].max(-1) / 60, 0, 1) * (a[..., 3] < 253)
    a[..., :3] += tint * shadow[..., None]
    n = a.shape[0]
    d = np.minimum(np.arange(n), np.arange(n)[::-1]) / edge
    f = np.clip(np.minimum.outer(d, d), 0, 1)
    a[..., 3] *= f * f * (3 - 2 * f)
    return Image.fromarray(a.round().astype('uint8'))


def render(name):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    tint = lin(COLORS['home' if name.startswith('letter_') or name == 'icon' else OBJECTS[name][1]])
    if name == 'icon':
        letter('P', mat(lin(COLORS['home'])))
    elif name.startswith('letter_'):
        letter(name[-1].upper(), mat(lin(COLORS['home'])))
    else:
        build, color, rot, size = OBJECTS[name]
        parts = build(mat(lin(COLORS[color])))
        bpy.ops.object.empty_add()
        root = bpy.context.object
        for p in parts:
            p.parent = root
        root.rotation_euler, root.scale = rot, (size,) * 3
    # Wand hinter dem Objekt, von der nur der Schatten übrig bleibt
    bpy.ops.mesh.primitive_plane_add(size=60, location=(0, .95, 0), rotation=(math.pi / 2, 0, 0))
    bpy.context.object.is_shadow_catcher = True

    area((-4, -7, 7.5), 620, 3)
    area((5, -8, .5), 170, 6)
    area((0, -9, -5.5), 80, 5)
    world = sc.world = bpy.data.worlds.new('w')
    world.use_nodes = True
    world.node_tree.nodes['Background'].inputs[0].default_value = (*(.3 + .7 * v for v in tint), 1)
    world.node_tree.nodes['Background'].inputs[1].default_value = .55

    cam = bpy.data.cameras.new('c')
    cam.lens, cam.sensor_width = 36 * 17.5 / 5.2, 36
    co = bpy.data.objects.new('c', cam)
    sc.collection.objects.link(co)
    co.location, co.rotation_euler = (.25, -17.5, -.25), (math.pi / 2, 0, 0)
    sc.camera = co

    sc.render.engine = 'CYCLES'
    sc.cycles.samples = 12 if PREVIEW else 64
    sc.cycles.use_denoising = True
    sc.view_settings.view_transform = 'Standard'
    sc.render.film_transparent = True
    sc.render.resolution_x = sc.render.resolution_y = 260 if PREVIEW else 1500 if name == 'icon' else 900
    png = os.path.join(OUT, name + '.png')
    sc.render.filepath = os.path.abspath(png)
    bpy.ops.render.render(write_still=True)
    if name == 'icon':
        icon(Image.open(png).convert('RGBA'))
        os.remove(png)
    elif not PREVIEW:
        soften(Image.open(png), COLORS['home' if name.startswith('letter_') or name == 'icon' else OBJECTS[name][1]]).save(png[:-4] + '.webp', quality=90, alpha_quality=95, method=6)
        os.remove(png)


def icon(im):
    """Setzt das P mittig auf Gelb. Die Vordergrund-Datei ist für Android."""
    a = np.asarray(im).astype(float)
    ys, xs = np.where(a[..., 3] > 252)
    cx, cy, h = (xs.min() + xs.max()) / 2, (ys.min() + ys.max()) / 2, ys.max() - ys.min()
    # Warmer statt grauer Schatten
    shadow = np.clip(1 - a[..., :3].max(-1) / 60, 0, 1) * (a[..., 3] < 253)
    a[..., :3] += np.array([200, 70, 0]) * shadow[..., None]
    im = Image.fromarray(a.clip(0, 255).astype('uint8'))

    def place(share, dx=0, dy=0):
        s = 1024 * share / h
        c = Image.new('RGBA', (1024, 1024))
        c.paste(im.resize([round(v * s) for v in im.size], Image.LANCZOS), (round(512 + dx - cx * s), round(512 + dy - cy * s)))
        return c

    y = np.linspace(0, 1, 1024)[:, None, None]
    wall = np.array([255, 216, 48]) * (1 - y) + np.array([255, 184, 0]) * y
    wall = Image.fromarray(wall.repeat(1024, 1).round().astype('uint8')).convert('RGBA')
    wall.save(os.path.join(OUT, 'app_icon_background.png'))
    place(.43).save(os.path.join(OUT, 'app_icon_foreground.png'))
    wall.alpha_composite(place(.68))
    wall.convert('RGB').save(os.path.join(OUT, 'app_icon.png'))


for n in NAMES or [*OBJECTS, *('letter_' + c for c in 'panto')]:
    render(n)
