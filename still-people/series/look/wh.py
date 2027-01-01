"""Weller House look test: small building kit on top of Blender's Python module (pip install bpy). Metres, Z up, people face -Y."""
import bpy, bmesh, math, random
from mathutils import Matrix, Vector, Euler, noise
V=Vector; D=math.radians
def hexc(h): # '#rrggbb' as scene-linear
    c=[int(h[i:i+2],16)/255 for i in (1,3,5)]; return tuple(x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4 for x in c)+(1,)
MATS={}
def mat(h,kind='paint',**k):
    key=(h,kind,tuple(sorted(k.items())))
    if key in MATS: return MATS[key]
    m=bpy.data.materials.new(kind+h); m.use_nodes=True; n=m.node_tree.nodes; l=m.node_tree.links; b=n['Principled BSDF']; c=hexc(h); S=b.inputs
    S['Base Color'].default_value=c; S['Roughness'].default_value={'paint':.55,'cloth':.95,'skin':.62,'hair':.7,'wood':.42,'metal':.28,'gloss':.22,'eye':.12}.get(kind,.6)
    if kind=='metal': S['Metallic'].default_value=.9
    if kind=='glow': S['Emission Color'].default_value=c; S['Emission Strength'].default_value=k.get('e',5.); return MATS.setdefault(key,m)
    if kind=='skin': S['Subsurface Weight'].default_value=.12; S['Subsurface Radius'].default_value=(.012,.005,.003); S['Subsurface Scale'].default_value=1.
    co=n.new('ShaderNodeTexCoord'); amt={'cloth':.16,'skin':.07,'hair':.18,'wood':.0,'paint':.05}.get(kind,0)
    if amt: # colour that was mixed and painted by a person
        x=n.new('ShaderNodeTexNoise'); x.inputs['Scale'].default_value={'cloth':7,'skin':9,'hair':14}.get(kind,3); x.inputs['Detail'].default_value=4; l.new(co.outputs['Object'],x.inputs['Vector']); r=n.new('ShaderNodeMapRange'); r.inputs['From Min'].default_value=.3; r.inputs['From Max'].default_value=.7; r.inputs['To Min'].default_value=1-amt; r.inputs['To Max'].default_value=1+amt; l.new(x.outputs['Fac'],r.inputs['Value'])
        h2=n.new('ShaderNodeHueSaturation'); h2.inputs['Color'].default_value=c; l.new(r.outputs['Result'],h2.inputs['Value']); l.new(h2.outputs['Color'],S['Base Color'])
    if kind in('cloth','paint','skin'):
        x=n.new('ShaderNodeTexNoise'); x.inputs['Scale'].default_value={'cloth':420,'paint':60,'skin':160}[kind]; x.inputs['Detail'].default_value=2; l.new(co.outputs['Object'],x.inputs['Vector']); bp=n.new('ShaderNodeBump'); bp.inputs['Strength'].default_value={'cloth':.35,'paint':.06,'skin':.07}[kind]; bp.inputs['Distance'].default_value=.002; l.new(x.outputs['Fac'],bp.inputs['Height']); l.new(bp.outputs['Normal'],S['Normal'])
    if kind=='wood':
        mp=n.new('ShaderNodeMapping'); g=k.get('grain','z'); mp.inputs['Scale'].default_value={'z':(26,26,1.6),'x':(1.6,26,26),'y':(26,1.6,26)}[g]; l.new(co.outputs['Object'],mp.inputs['Vector']); x=n.new('ShaderNodeTexNoise'); x.inputs['Scale'].default_value=1.4; x.inputs['Detail'].default_value=7; x.inputs['Distortion'].default_value=.6; l.new(mp.outputs['Vector'],x.inputs['Vector']); cr=n.new('ShaderNodeValToRGB'); e=cr.color_ramp.elements; e[0].position=.32; e[1].position=.70; e[0].color=tuple(q*.55 for q in c[:3])+(1,); e[1].color=tuple(min(1,q*1.25) for q in c[:3])+(1,); l.new(x.outputs['Fac'],cr.inputs['Fac']); l.new(cr.outputs['Color'],S['Base Color'])
    return MATS.setdefault(key,m)
def image_mat(path,rough=.85,alpha=False):
    m=bpy.data.materials.new('img'); m.use_nodes=True; n=m.node_tree.nodes; l=m.node_tree.links; t=n.new('ShaderNodeTexImage'); t.image=bpy.data.images.load(path); b=n['Principled BSDF']; l.new(t.outputs['Color'],b.inputs['Base Color']); b.inputs['Roughness'].default_value=rough
    return m
def obj(name,verts,faces,m,bevel=0.,smooth=False,uv=None,par=None):
    me=bpy.data.meshes.new(name); me.from_pydata([tuple(v) for v in verts],[],faces); bm=bmesh.new(); bm.from_mesh(me); bmesh.ops.recalc_face_normals(bm,faces=bm.faces); bm.to_mesh(me); bm.free(); o=bpy.data.objects.new(name,me); bpy.context.scene.collection.objects.link(o); me.materials.append(m)
    if uv:
        L=me.uv_layers.new(); 
        for p in me.polygons:
            for i in p.loop_indices: L.data[i].uv=uv(me.vertices[me.loops[i].vertex_index].co)
    if smooth:
        for p in me.polygons: p.use_smooth=True
    if bevel: b=o.modifiers.new('b','BEVEL'); b.width=bevel; b.segments=2; b.limit_method='ANGLE'; b.angle_limit=D(18)
    if par: o.parent=par
    return o
def box(c,s,m,bevel=.004,rot=None,par=None,name='box',uv=None):
    h=V(s)/2; R=(rot if isinstance(rot,Matrix) else Euler([D(a) for a in rot]).to_matrix()) if rot is not None else Matrix.Identity(3); v=[V(c)+R@V((x*h.x,y*h.y,z*h.z)) for x in(-1,1) for y in(-1,1) for z in(-1,1)]; return obj(name,v,[(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)],m,bevel,par=par,uv=uv)
def loft(rings,m,bevel=.0025,par=None,name='loft',smooth=False):
    n=len(rings[0]); v=[p for r in rings for p in r]; f=[tuple(range(n))[::-1],tuple(range(len(v)-n,len(v)))]
    for j in range(len(rings)-1):
        for i in range(n): k=(i+1)%n; f.append((j*n+i,j*n+k,(j+1)*n+k,(j+1)*n+i))
    return obj(name,v,f,m,bevel,smooth,par=par)
def oval(c,rx,ry,n=8,ph=.5,tilt=None):
    R=tilt or Matrix.Identity(3); return [V(c)+R@V((math.sin(math.tau*(i+ph)/n)*rx,-math.cos(math.tau*(i+ph)/n)*ry,0)) for i in range(n)]
def lump(c,r,m,rot=(0,0,0),sub=2,par=None,jit=0.,seed=0,bevel=0.,smooth=False):
    bm=bmesh.new(); bmesh.ops.create_icosphere(bm,subdivisions=sub,radius=1); R=Euler([D(a) for a in rot]).to_matrix(); rd=random.Random(seed); v=[V(c)+R@V((q.co.x*r[0],q.co.y*r[1],q.co.z*r[2]))*(1+jit*(rd.random()-.5)) for q in bm.verts]; f=[[w.index for w in p.verts] for p in bm.faces]; bm.free(); return obj('lump',v,f,m,bevel,smooth,par=par)
def ball(c,r,m,par=None,seg=20,half=None): # smooth ellipsoid; half='up' keeps the top half
    bm=bmesh.new(); bmesh.ops.create_uvsphere(bm,u_segments=seg,v_segments=seg//2,radius=1)
    if half: bmesh.ops.delete(bm,geom=[q for q in bm.verts if q.co.z<-.01],context='VERTS')
    bm.verts.index_update(); v=[V((q.co.x*r[0]+c[0],q.co.y*r[1]+c[1],q.co.z*r[2]+c[2])) for q in bm.verts]; f=[[w.index for w in p.verts] for p in bm.faces]; bm.free(); return obj('ball',v,f,m,0,True,par=par)
def rod(a,b,r,m,par=None,n=10,bevel=0): a,b=V(a),V(b); d=(b-a); q=d.to_track_quat('Z','Y').to_matrix(); return loft([[a+q@V((math.cos(math.tau*i/n)*r,math.sin(math.tau*i/n)*r,z)) for i in range(n)] for z in (0,d.length)],m,bevel,par=par,smooth=False)
def empty(name='e',par=None): o=bpy.data.objects.new(name,None); bpy.context.scene.collection.objects.link(o); o.parent=par; return o
def area(loc,to,size,watt,col,sy=None,spread=180):
    d=bpy.data.lights.new('a','AREA'); d.energy=watt; d.color=hexc(col)[:3]; d.size=size; d.spread=D(spread)
    if sy: d.shape='RECTANGLE'; d.size_y=sy
    o=bpy.data.objects.new('a',d); bpy.context.scene.collection.objects.link(o); o.location=loc; o.rotation_euler=(V(to)-V(loc)).to_track_quat('-Z','Y').to_euler(); return o
def spot(loc,to,ang,watt,col,rad=.02,blend=.3):
    d=bpy.data.lights.new('s','SPOT'); d.energy=watt; d.color=hexc(col)[:3]; d.spot_size=D(ang); d.spot_blend=blend; d.shadow_soft_size=rad; o=bpy.data.objects.new('s',d); bpy.context.scene.collection.objects.link(o); o.location=loc; o.rotation_euler=(V(to)-V(loc)).to_track_quat('-Z','Y').to_euler(); return o
def point(loc,watt,col,rad=.05): d=bpy.data.lights.new('p','POINT'); d.energy=watt; d.color=hexc(col)[:3]; d.shadow_soft_size=rad; o=bpy.data.objects.new('p',d); bpy.context.scene.collection.objects.link(o); o.location=loc; return o
def start(w=540,h=960,spp=24):
    bpy.ops.wm.read_factory_settings(use_empty=True); MATS.clear(); s=bpy.context.scene; s.render.engine='CYCLES'; c=s.cycles; c.device='CPU'; c.samples=spp; c.use_adaptive_sampling=True; c.adaptive_threshold=.03; c.use_denoising=True; c.denoiser='OPENIMAGEDENOISE'; c.max_bounces=5; c.diffuse_bounces=3; c.glossy_bounces=2; c.transmission_bounces=2; c.caustics_reflective=False; c.caustics_refractive=False; c.sample_clamp_indirect=4; s.render.use_persistent_data=True
    s.render.resolution_x=w; s.render.resolution_y=h; s.render.image_settings.file_format='PNG'; s.view_settings.view_transform='AgX'; s.view_settings.look='AgX - Medium High Contrast'; wd=bpy.data.worlds.new('w'); s.world=wd; wd.use_nodes=True
    cd=bpy.data.cameras.new('c'); o=bpy.data.objects.new('c',cd); s.collection.objects.link(o); s.camera=o; cd.sensor_fit='VERTICAL'; cd.clip_start=.02; return s
def world(col,e): b=bpy.context.scene.world.node_tree.nodes['Background']; b.inputs[0].default_value=hexc(col); b.inputs[1].default_value=e
def cam(loc,to,fov,focus=None,f=2.8,roll=0):
    o=bpy.context.scene.camera; o.location=loc; o.rotation_euler=(V(to)-V(loc)).to_track_quat('-Z','Y').to_euler(); o.rotation_euler.rotate_axis('Z',D(roll)); o.data.angle=D(fov)
    o.data.dof.use_dof=focus is not None
    if focus is not None: o.data.dof.focus_distance=focus; o.data.dof.aperture_fstop=f
def ss(a,b,t): u=min(max((t-a)/(b-a),0),1); return u*u*(3-2*u)
def key(t,K): # [[t,v],...] eased between holds
    if t<=K[0][0]: return K[0][1]
    for (a,x),(b,y) in zip(K,K[1:]):
        if t<=b: u=ss(a,b,t); return x+(y-x)*u if not isinstance(x,(tuple,list)) else tuple(p+(q-p)*u for p,q in zip(x,y))
    return K[-1][1]
