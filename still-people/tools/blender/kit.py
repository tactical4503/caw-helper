"""Shared low-poly modelling helpers (runs in Blender's bpy module).
Axes while authoring: +X character right, +Y the way it faces, +Z up. glTF export turns +Y into Godot's -Z (forward).
Material names carry data the engine reads:  "<texture layer>|<colour>"   colour = c1 / c2 (dyeable) or hex.
Layer "*" means "whatever material the player picked".  A trailing "!" fits the texture to each face (signs, doors).
"""
import bpy, math
from mathutils import Vector, Matrix, Euler
TAU = math.tau

class Part:
    def __init__(s, name, tile=1.0): s.name, s.tile, s.v, s.f, s.m, s.M = name, tile, [], [], [], [Matrix.Identity(4)]
    # transform stack
    def at(s, x=0, y=0, z=0, rx=0, ry=0, rz=0, sc=1.0):
        S = Matrix.Diagonal((*((sc,) * 3 if isinstance(sc, (int, float)) else sc), 1))
        s.M.append(s.M[-1] @ Matrix.Translation((x, y, z)) @ Euler([math.radians(a) for a in (rx, ry, rz)]).to_matrix().to_4x4() @ S); return s
    def __enter__(s): return s
    def __exit__(s, *a): s.M.pop()
    def poly(s, pts, faces, mat):
        b = len(s.v); s.v += [tuple(s.M[-1] @ Vector(p)) for p in pts]; flip = s.M[-1].determinant() < 0
        for f in faces: s.f.append([b + i for i in (reversed(f) if flip else f)]); s.m.append(mat)
        return s
    def box(s, c, d, mat, taper=(1, 1), front=None, top=None):
        (x, y, z), (w, l, h) = c, (d[0] / 2, d[1] / 2, d[2] / 2); tx, ty = taper
        p = [(x - w, y - l, z - h), (x + w, y - l, z - h), (x + w, y + l, z - h), (x - w, y + l, z - h), (x - w * tx, y - l * ty, z + h), (x + w * tx, y - l * ty, z + h), (x + w * tx, y + l * ty, z + h), (x - w * tx, y + l * ty, z + h)]
        fs = [(0, 3, 2, 1), (0, 1, 5, 4), (1, 2, 6, 5), (3, 0, 4, 7)]; s.poly(p, fs, mat); s.poly(p, [(2, 3, 7, 6)], front or mat); s.poly(p, [(4, 5, 6, 7)], top or mat); return s
    def loft(s, rings, mat, n=8, caps=True, start=0.0):
        """rings: (cx, cy, cz, rx, ry[, ry_back][, square 0..1])  stacked along z"""
        pts = []
        for r in rings:
            cx, cy, cz, rx, ry = r[:5]; back = r[5] if len(r) > 5 else ry; sq = r[6] if len(r) > 6 else 0
            for i in range(n):
                a = start + TAU * (i + .5) / n; ca, sa = math.cos(a), math.sin(a); k = 1 / max(abs(ca), abs(sa)); k = 1 + (min(k, 1.42) - 1) * sq
                pts.append((cx + ca * rx * k, cy + sa * (ry if sa > 0 else back) * k, cz))
        fs = [(j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i) for j in range(len(rings) - 1) for i in range(n)]
        if caps: fs += [tuple(reversed(range(n))), tuple((len(rings) - 1) * n + i for i in range(n))]
        if rings[-1][2] < rings[0][2]: fs = [tuple(reversed(f)) for f in fs]
        s.poly(pts, fs, mat); return s
    def cyl(s, c, r, h, mat, n=8, r2=None, caps=True): x, y, z = c; r2 = r if r2 is None else r2; return s.loft([(x, y, z, r, r), (x, y, z + h, r2, r2)], mat, n, caps)
    def ball(s, c, r, mat, n=8, rings=5, sq=(1, 1, 1)):
        x, y, z = c; R = []
        for i in range(rings + 1): t = -math.pi / 2 + math.pi * (i + (0.04 if i == 0 else -0.04 if i == rings else 0)) / rings; R.append((x, y, z + math.sin(t) * r * sq[2], math.cos(t) * r * sq[0], math.cos(t) * r * sq[1]))
        return s.loft(R, mat, n)
    def tube(s, path, radii, mat, n=6, caps=True):
        P = [Vector(p) for p in path]; radii = [radii] * len(P) if isinstance(radii, (int, float, tuple)) else radii; pts = []; up = Vector((0.013, .02, 1))
        for i, p in enumerate(P):
            d = (P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]).normalized(); a = d.cross(up); a = a.normalized() if a.length > .05 else Vector((1, 0, 0)); b = a.cross(d).normalized(); r = radii[i]; rx, ry = r if isinstance(r, tuple) else (r, r)
            for k in range(n): t = TAU * (k + .5) / n; pts.append(tuple(p + a * math.cos(t) * rx + b * math.sin(t) * ry))
        fs = [(j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i) for j in range(len(P) - 1) for i in range(n)]
        if caps: fs += [tuple(reversed(range(n))), tuple((len(P) - 1) * n + i for i in range(n))]
        s.poly(pts, [tuple(reversed(f)) for f in fs], mat); return s
    def slab(s, outline, y0, y1, mat, edge=None, xf=None):
        """outline in the XZ plane (counter-clockwise seen from the front), extruded from y0 (back) to y1 (front)"""
        n = len(outline); g = xf or (lambda x, y, z: (x, y, z)); p = [g(x, y1, z) for x, z in outline] + [g(x, y0, z) for x, z in outline]
        # viewed from +Y the X axis points left, so reverse for outward normals
        s.poly(p, [tuple(reversed(range(n)))], mat); s.poly(p, [tuple(range(n, 2 * n))], mat); s.poly(p, [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)], edge or mat); return s
    def quad(s, pts, mat, double=False): s.poly(pts, [(0, 1, 2, 3)] + ([(3, 2, 1, 0)] if double else []), mat); return s
    def mirror(s): s.M.append(s.M[-1] @ Matrix.Diagonal((-1, 1, 1, 1))); return s
    def build(s):
        me = bpy.data.meshes.new(s.name); me.from_pydata(s.v, [], s.f); mats = list(dict.fromkeys(s.m))
        for m in mats: me.materials.append(bpy.data.materials.get(m) or bpy.data.materials.new(m))
        uv = me.uv_layers.new(name='UVMap').data
        for p, m in zip(me.polygons, s.m):
            p.material_index = mats.index(m); n = p.normal; ax = max(range(3), key=lambda i: abs(n[i])); u_, v_ = [(1, 2), (0, 2), (0, 1)][ax]; sg = -1 if (ax == 0 and n[0] < 0) or (ax == 1 and n[1] > 0) else 1
            co = [(me.vertices[me.loops[li].vertex_index].co[u_] * sg, me.vertices[me.loops[li].vertex_index].co[v_]) for li in p.loop_indices]
            if '!' in m:
                a, b = min(c[0] for c in co), min(c[1] for c in co); w, h = max(c[0] for c in co) - a or 1, max(c[1] for c in co) - b or 1; co = [((c[0] - a) / w, (c[1] - b) / h) for c in co]
            else: co = [(c[0] / s.tile, c[1] / s.tile) for c in co]
            for li, c in zip(p.loop_indices, co): uv[li].uv = c
        me.validate(); o = bpy.data.objects.new(s.name, me); bpy.context.scene.collection.objects.link(o); return o

def reset(): bpy.ops.wm.read_factory_settings(use_empty=True)
def export(name, root):
    bpy.ops.wm.save_as_mainfile(filepath=f'{root}/assets/source/{name}.blend', compress=True)
    bpy.ops.export_scene.gltf(filepath=f'{root}/assets/models/{name}.glb', export_format='GLB', export_yup=True, export_animations=False, export_materials='EXPORT', export_normals=True, export_texcoords=True)
    t = sum(len(p.vertices) - 2 for o in bpy.data.objects for p in o.data.polygons); print(f'{name}: {len(bpy.data.objects)} parts, {t} tris')
