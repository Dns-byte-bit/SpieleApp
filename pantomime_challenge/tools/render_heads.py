"""Rendert die Teile der Spielerköpfe (assets/heads) mit Blender.

  pip install bpy pillow
  python tools/render_heads.py ZIEL [--preview] name ...

Ein Kopf besteht aus Schichten, die in der App übereinander liegen:
skin_0..4, face_*, hair_* und extra_*. Haare kommen hellgrau heraus und werden
in der App gefärbt. Jede Schicht ist dort ausgespart, wo der Kopf sie verdeckt.
Die Listen stehen auch in lib/game/look.dart.
"""
import math
import os
import sys

# Bausteine wie ball, ring und puff kommen aus render_objects.py.
_argv = sys.argv
sys.argv = [_argv[0], '', '']
_src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'render_objects.py')).read()
exec(compile(_src.split('\nfor n in NAMES or')[0], 'render_objects.py', 'exec'))

PREVIEW = '--preview' in _argv
OUT, *NAMES = [a for a in _argv[1:] if a != '--preview']

SKINS = ['F9D2B4', 'E9B088', 'C98A5B', '9C6540', '774A32']
HAIR = lambda: mat((.62, .62, .62), .34, .35)


def head(m):
    parts = [ball(1, (0, 0, 0), (.98, .92, 1.08))]
    parts += [ball(.21, (s * .97, .05, -.04), (.6, .8, 1)) for s in (-1, 1)]
    return [puff(join(parts), .035, 4, m), puff(ball(.135, (0, -.95, -.1), (1.05, .8, .9)), .02, 2, m)]


def on(x, z, out=0.0):
    """Punkt auf der Vorderseite des Kopfes."""
    r = 1 - (x / .98) ** 2 - (z / 1.08) ** 2
    return (x, -.92 * math.sqrt(max(r, 0)) - out, z)


def line(pts, r, m):
    return puff(join([o for a, b in zip(pts, pts[1:]) for o in rod(a, b, r)]), .02, 3, m)


def eyes(k, size=(.115, .15), z=.14):
    out = []
    for s in (-1, 1):
        x, y, z_ = on(s * .36, z)
        out.append(puff(ball(1, (x, y, z_), (size[0], .06, size[1])), .014, 2, k))
        out.append(puff(ball(.036, (x + .035, y - .075, z_ + .055)), .01, 1, WHITE()))
    return out


def brows(k, lift=0.0, tilt=0.0):
    return [line([on(s * x, .42 + lift + tilt * (x - .36), .02) for x in (.24, .36, .48)], .035, k) for s in (-1, 1)]


def face(kind):
    k, w = INK(), WHITE()
    if kind == 'smile':
        return eyes(k) + brows(k) + [line([on(x, -.44 + .75 * x * x, .01) for x in [-.3 + .06 * i for i in range(11)]], .042, k)]
    if kind == 'happy':
        arcs = [line([on(s * .36 + x, .2 - 3.4 * x * x, .01) for x in [-.13 + .026 * i for i in range(11)]], .042, k) for s in (-1, 1)]
        x, y, z = on(0, -.42)
        o = ball(1, (x, y + .02, z), (.34, .1, .26))
        only(o)
        bpy.ops.object.mode_set(mode='EDIT')
        bpy.ops.mesh.select_all(action='SELECT')
        bpy.ops.mesh.bisect(plane_co=(0, 0, z + .05), plane_no=(0, 0, 1), clear_outer=True, use_fill=True)
        bpy.ops.object.mode_set(mode='OBJECT')
        t = ball(1, (x, y - .055, z - .13), (.17, .05, .07))
        return arcs + brows(k, .06) + [puff(o, .018, 4, mat(lin('5A0F1E'))), puff(t, .014, 2, mat(lin('FF6B7A')))]
    # shock
    out = []
    for s in (-1, 1):
        x, y, z = on(s * .36, .16)
        out += [puff(ball(1, (x, y + .02, z), (.2, .09, .22)), .016, 2, w), puff(ball(.075, (x, y - .08, z), (1, .5, 1)), .012, 1, k)]
    x, y, z = on(0, -.46)
    return out + brows(k, .14) + [puff(ball(1, (x, y, z), (.13, .07, .17)), .014, 2, mat(lin('5A0F1E')))]


def cap(m, front=.46, back=-.5, grow=1.1, top=1.0):
    """Haarkappe: Ei um den Kopf, schräg abgeschnitten, das Gesicht bleibt frei."""
    o = ball(1, (0, .04, .03), (.98 * grow, .92 * grow, 1.08 * grow * top))
    only(o)
    bpy.ops.object.mode_set(mode='EDIT')
    bpy.ops.mesh.select_all(action='SELECT')
    n = Vector((0, -(front - back) / 2, -1)).normalized()
    bpy.ops.mesh.bisect(plane_co=(0, 0, (front + back) / 2), plane_no=(-n.x, -n.y, -n.z), clear_inner=True, use_fill=True)
    bpy.ops.object.mode_set(mode='OBJECT')
    return o


def hair(kind):
    m = HAIR()
    if kind == 'short':
        quiff = [ball(.3, (x, -.72 + .25 * abs(x), .82), (1.2, .8, .62)) for x in (-.42, -.1, .22, .5)]
        return [puff(join([cap(m, .6, -.4)] + quiff), .035, 7, m)]
    if kind == 'spiky':
        sp = []
        for x, y, h in [(-.75, -.1, .5), (-.45, -.4, .62), (-.1, -.5, .7), (.28, -.45, .66), (.6, -.3, .56), (.82, .05, .45), (-.2, .1, .75), (.3, .1, .7)]:
            d = Vector((x * .8, y * .5, 1)).normalized()
            at = Vector((x, y, .72 - .3 * abs(x))) + d * h * .4
            sp.append(tube(.27, h * 1.25, at, d.to_track_quat('Z', 'Y').to_euler(), .05))
        return [puff(join([cap(m, .62, -.35)] + sp), .03, 5, m)]
    if kind == 'curls':
        rnd, pts = 0, [cap(m, .55, -.5, 1.12)]
        for i in range(70):
            z = 1 - (i + .5) / 70 * 1.55
            r, a = math.sqrt(max(1 - z * z, 0)), i * 2.39996
            p = Vector((r * math.cos(a) * 1.13, r * math.sin(a) * 1.06 + .1, z * 1.2 + .06))
            if p.y < -.25 and p.z < .62:
                continue
            pts.append(ball(.27, p))
        return [puff(join(pts), .032, 2, m)]
    if kind == 'long':
        side = [ball(1, (s * .93, .12, -.3), (.3, .5, .95)) for s in (-1, 1)] + [ball(1, (0, .5, -.5), (1.16, .45, 1.08))]
        fr = [ball(1, (-.4, -.66, .74), (.62, .34, .3)), ball(1, (.56, -.55, .72), (.45, .36, .3))]
        return [puff(join([cap(m, .62, -1.3, 1.13)] + side + fr), .035, 9, m)]
    if kind == 'bob':
        side = [ball(1, (s * .93, .02, -.12), (.28, .58, .72)) for s in (-1, 1)] + [ball(1, (0, .5, -.25), (1.14, .45, .92))]
        fringe = [ball(1, (x, -.72 + .22 * abs(x), .66), (.27, .26, .3)) for x in (-.6, -.3, 0, .3, .6)]
        return [puff(join([cap(m, .6, -1.0, 1.13)] + side + fringe), .035, 7, m)]
    if kind == 'buns':
        b = [ball(.42, (s * .82, .1, 1.02)) for s in (-1, 1)]
        fr = [ball(1, (s * .36, -.66, .74), (.5, .3, .26)) for s in (-1, 1)]
        return [puff(join([cap(m, .64, -.7)] + b + fr), .033, 5, m)]
    if kind == 'bun':
        fr = [ball(1, (.18, -.62, .8), (.75, .32, .24))]
        return [puff(join([cap(m, .66, -.7), ball(.46, (0, .12, 1.34), (1.1, 1, .92))] + fr), .033, 5, m)]
    if kind == 'pony':
        tail = [ball(.34, (.98, .35, .72)), ball(.36, (1.24, .35, .4), (.9, .9, 1.1)), ball(.3, (1.34, .35, -.02), (.8, .8, 1.2)), ball(.18, (1.32, .35, -.42), (.8, .8, 1.3))]
        fr = [ball(1, (-.25, -.64, .76), (.75, .32, .26))]
        return [puff(join([cap(m, .64, -.7)] + tail + fr), .033, 7, m)]
    if kind == 'scarf':
        wrap = ring(.93, .2, (0, -.12, -.06), (math.pi / 2, 0, 0))
        wrap.scale = (1.03, 1.6, 1.16)
        only(wrap)
        bake()
        return [puff(join([cap(m, .66, -1.3, 1.16), wrap, ball(1, (0, -.1, -1.16), (.8, .75, .34))]), .035, 9, m)]
    if kind == 'beanie':
        roll = ring(.86, .17, (0, .03, .6), (.1, 0, 0))
        return [puff(join([cap(m, .55, .45, 1.06, 1.06), ball(.27, (0, .05, 1.3))]), .033, 4, m), puff(roll, .03, 3, m)]
    # cap
    brim = ball(1, (0, -.98, .7), (.76, .6, .1))
    brim.rotation_euler = (-.12, 0, 0)
    only(brim)
    bake()
    return [puff(cap(m, .6, .3, 1.1), .033, 4, m), puff(brim, .025, 4, m), puff(ball(.1, (0, .05, 1.24)), .02, 1, m)]


def extra(kind):
    k = INK()
    if kind in ('glasses', 'shades'):
        out = []
        for s in (-1, 1):
            x, y, z = on(s * .37, .14, .1)
            if kind == 'glasses':
                out.append(puff(ring(.25, .042, (x, y, z)), .016, 1, k))
            else:
                out.append(puff(ball(1, (x, y + .02, z - .02), (.31, .08, .24)), .018, 3, k))
            out.append(line([(s * .6, y + .06, z + .04), (s * 1.0, -.1, z + .04)], .036, k))
        return out + [line([(-.13, on(.13, .14, .1)[1], .18), (.13, on(.13, .14, .1)[1], .18)], .04, k)]
    if kind == 'beard':
        m = HAIR()
        pts = []
        for i in range(17):
            a = math.pi * (1.0 + i / 16)
            pts.append(ball(.25, (math.cos(a) * .82, -.42 - .3 * abs(math.sin(a)), math.sin(a) * .84 - .08)))
        pts += [ball(.24, on(x, z, -.06)) for x, z in ((-.36, -.72), (-.12, -.78), (.12, -.78), (.36, -.72), (-.55, -.5), (.55, -.5))]
        pts += [ball(.13, on(x, -.27 - .25 * abs(x), .02), (1.3, .7, .8)) for x in (-.3, -.12, .12, .3)]
        return [puff(join(pts), .03, 4, m)]
    if kind == 'tache':
        m = HAIR()
        return [puff(join([ball(r, on(s * x, z, .04), (1.2, .7, .85)) for s in (-1, 1) for x, z, r in ((.1, -.27, .13), (.25, -.29, .12), (.39, -.25, .08))]), .018, 3, m)]
    if kind == 'headphones':
        c = mat(lin('FF5420'))
        band = [rod((math.cos(a) * 1.2, .05, math.sin(a) * 1.32), (math.cos(b) * 1.2, .05, math.sin(b) * 1.32), .085)
                for a, b in [(math.pi * i / 16, math.pi * (i + 1) / 16) for i in range(16)]]
        return [puff(join([o for r in band for o in r]), .025, 2, k)] + [puff(ball(1, (s * 1.16, 0, -.02), (.2, .36, .42)), .025, 3, c) for s in (-1, 1)]
    if kind == 'earrings':
        g = mat(lin('FFC21A'))
        return [puff(ring(.15, .045, (s * 1.05, -.05, -.38)), .014, 1, g) for s in (-1, 1)]
    if kind == 'flower':
        c, y = mat(lin('FF4F9A')), mat(lin('FFCF24'))
        at = Vector((-.74, -.62, .72))
        pet = [ball(.15, at + Vector((math.cos(a) * .19, 0, math.sin(a) * .19)), (1, .5, 1)) for a in [math.tau * i / 5 for i in range(5)]]
        return [puff(join(pet), .018, 2, c), puff(ball(.11, at + Vector((0, -.08, 0)), (1, .7, 1)), .016, 1, y)]
    # Agenten-Maske für die Auflösung
    c, out = mat(lin('FF5420')), []
    lobes = [ball(1, on(s * .37, .16), (.36, .13, .28)) for s in (-1, 1)]
    strap = [rod(on(s * .6, .18, .02), (s * 1.0, .1, .22), .09) for s in (-1, 1)] + [rod(on(-.2, .17, .03), on(.2, .17, .03), .12)]
    out = [puff(join(lobes + [o for r in strap for o in r]), .025, 4, c)]
    for s in (-1, 1):
        x, y, z = on(s * .37, .16, .1)
        out += [puff(ball(1, (x, y, z), (.19, .07, .17)), .014, 2, WHITE()), puff(ball(.085, (x + .07, y - .06, z - .01), (1, .5, 1)), .012, 1, k)]
    return out


def render_layer(name):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    kind, what = name.split('_')
    if kind == 'skin':
        parts, block = head(mat(lin(SKINS[int(what)]), .38, .3)), []
    else:
        parts, block = {'face': face, 'hair': hair, 'extra': extra}[kind](what), head(WHITE())
    bpy.ops.object.empty_add()
    root = bpy.context.object
    for p in parts + block:
        p.parent = root
    for p in block:
        p.is_shadow_catcher = True
    root.rotation_euler, root.scale = (.06, 0, .2), (1.12,) * 3
    root.location = (0, 0, -.12)

    area((-4, -7, 7.5), 620, 3)
    area((5, -8, .5), 200, 6)
    area((0, -9, -5.5), 100, 5)
    world = sc.world = bpy.data.worlds.new('w')
    world.use_nodes = True
    world.node_tree.nodes['Background'].inputs[0].default_value = (.85, .85, .9, 1)
    world.node_tree.nodes['Background'].inputs[1].default_value = .55
    cam = bpy.data.cameras.new('c')
    cam.lens, cam.sensor_width = 36 * 17.5 / 3.9, 36
    co = bpy.data.objects.new('c', cam)
    sc.collection.objects.link(co)
    co.location, co.rotation_euler = (0, -17.5, 0), (math.pi / 2, 0, 0)
    sc.camera = co
    sc.render.engine = 'CYCLES'
    sc.render.threads_mode, sc.render.threads = 'FIXED', 1
    sc.cycles.samples = 8 if PREVIEW else 48
    sc.cycles.use_denoising = True
    sc.view_settings.view_transform = 'Standard'
    sc.render.film_transparent = True
    sc.render.resolution_x = sc.render.resolution_y = 200 if PREVIEW else 480
    png = os.path.abspath(os.path.join(OUT, name + '.png'))
    sc.render.filepath = png
    bpy.ops.render.render(write_still=True)
    if not PREVIEW:
        Image.open(png).save(png[:-4] + '.webp', quality=88, alpha_quality=95, method=6)
        os.remove(png)


ALL = [f'skin_{i}' for i in range(5)] + ['face_' + n for n in ('smile', 'happy', 'shock')] + [
    'hair_' + n for n in ('short', 'spiky', 'curls', 'long', 'bob', 'buns', 'bun', 'pony', 'scarf', 'beanie', 'cap')] + [
    'extra_' + n for n in ('glasses', 'shades', 'beard', 'tache', 'headphones', 'earrings', 'flower', 'mask')]
if __name__ == '__main__':
    for n in NAMES or ALL:
        render_layer(n)
