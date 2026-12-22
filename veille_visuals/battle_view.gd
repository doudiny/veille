extends Node2D
## Présentation seule. Une unité locale représente un pixel du cadre 1280 × 720.
const RACES = ["human","elf","dwarf","orc","goblin"]
const HERO_HEIGHTS = [1.0,1.05,0.80,1.12,0.73]
const LENGTHS = {"strike":0.8,"guard":0.38,"enemy":1.08,"lost":1.55,"won":1.0}
const face = preload("res://veille_visuals/Lora_700Bold.ttf")
const images = {
    "abbey": preload("res://veille_visuals/abbey.png"),
    "bell": preload("res://veille_visuals/bell.png"),
    "quay": preload("res://veille_visuals/quay.png"),
    "heads": preload("res://veille_visuals/heads.png"),
    "watch": preload("res://veille_visuals/watch.png"),
    "parts": preload("res://veille_visuals/parts.png"),
    "left_arm": preload("res://veille_visuals/left_arm.png"),
}
@export var motion := true
@export_range(0.1,4.0) var speed := 1.0
var bell_motion = preload("res://veille_visuals/bell_motion.gd").new()
var poses = JSON.parse_string(FileAccess.get_file_as_string("res://veille_visuals/poses.json"))
var race := 0
var phase := "ready"
var time := 0.0
var age := 0.0
var shield := 0
var held := false
var hit := false
var damage := 0
var pop := ""
var critical_pop := false
var popx := 0
var popage := 1.0
var px := 0.0
var py := 0.0
const ink="#10141e"
const white="#fff1d3"
const gold="#edc886"

const MageActor = preload("res://veille_visuals/mage/mage.gd")
const RogueActor = preload("res://veille_visuals/rogue/rogue.gd")
var mage_actor: MageActor
var rogue_actor: RogueActor
var active_actor: Node2D
var show_mage: bool:
    get: return active_actor != null and active_actor == mage_actor

func set_hero_class(class_id: String) -> void:
    if active_actor:
        active_actor.hide()
    match class_id:
        "mage":
            if not mage_actor:
                mage_actor = MageActor.new()
                add_child(mage_actor)
            active_actor = mage_actor
        "rogue":
            if not rogue_actor:
                rogue_actor = RogueActor.new()
                add_child(rogue_actor)
            active_actor = rogue_actor
        _:
            active_actor = null
    if active_actor:
        active_actor.position = Vector2(286,431)
        active_actor.show()
    update_actor()
    queue_redraw()

func update_actor() -> void:
    if not active_actor:
        return
    if active_actor.race != race:
        active_actor.configure(race)
    var clip := 1 if shield>0 else 0
    var seconds := fmod(time,4.0)
    match phase:
        "strike":
            clip = 3 if held else 2
            seconds = age
        "guard":
            if not held:
                clip = 7
                seconds = age
        "enemy":
            clip = 1 if held else 0
            if hit:
                clip = 4 if damage==0 else 5
                seconds = maxf(0,age-0.52)
        "lost":
            clip = 6
            seconds = age
    active_actor.pose(clip,seconds)

func sync_state(race_id:String, armor:int, outcome:String="ready") -> void:
    race = maxi(0,RACES.find(race_id))
    shield = maxi(0,armor)
    phase = outcome if outcome in ["lost","won"] else "ready"
    age = 5.0
    hit = false
    held = shield>0
    popage = 1.0
    critical_pop = false
    update_actor()
    queue_redraw()

## Déclencher sur un événement déjà résolu. Une animation plus récente a priorité.
func present(action:String, armor_before:int, armor_after:int, hp_lost:int=0, caption:String="", critical:bool=false) -> void:
    if not LENGTHS.has(action):
        return
    phase = action
    shield = maxi(0,armor_after)
    held = armor_before>0
    damage = maxi(0,hp_lost)
    age = 0.0
    hit = false
    critical_pop = critical
    pop = caption
    popx = 968 if action=="strike" else 290
    popage = 1.0
    update_actor()
    queue_redraw()

func _process(delta):
    var dt = minf(delta,0.1)*speed
    time += delta
    # La pose finale est conservée. La chute entière tient en 0,9 s.
    age += dt * (1.8 if phase == "lost" else 1.15 if phase == "won" else 1.0)
    popage += dt
    if motion:
        var mouse = get_local_mouse_position()
        var k = 1.0-exp(-5*delta)
        px = lerpf(px,clampf(mouse.x/640-1,-1,1),k)
        py = lerpf(py,clampf(mouse.y/360-1,-1,1),k)
    if not hit and phase in ["guard","strike","enemy"] and age >= {"guard":0.0,"strike":0.4,"enemy":0.52}[phase]:
        hit = true
        if not pop.is_empty():
            popage = 0.0
    if not ended() and phase!="ready" and age>=LENGTHS[phase]:
        phase="ready"
    update_actor()
    queue_redraw()

func pick(flag,a,b):
    return a if flag else b

func ended():
    return phase=="won" or phase=="lost"

func _draw():
    stage()
    actors()

func stage():
    var dx = pick(motion,px,0)
    var dy = pick(motion,py,0)
    var t = pick(motion,time,0)
    pic("abbey",-26-dx*4,-12-dy*2,1332,734)
    for i in range(11):
        var u = i*118+sin(t+i)*16
        ln(u,405+i%4*4,u+34+cos(i+t)*14,405+i%4*4,"#bbebf058",1)
    bell_motion.paint(self,images["bell"],Vector2(602-dx*10,-11-dy*4),t,motion)
    pic("quay",0,-28,1280,748)
    for i in range(24):
        var xx = fmod(i*137+t*6,1280)
        var yy = 412-fmod(i*57+t*11,330)
        dot(xx,yy,1.3+0.6*sin(t+i),"#fff1c29c")
    for x in [51,1229]:
        glow(x,378,34+3*sin(t*7+x),"#fab444")
    oval(286,431,110,5,"#0b1018ca")
    oval(965,431,150,6,"#0b1018ca")

func hero(id,x,y,s,mode,f,alpha):
    var clip = poses.clips[mode]
    var at = clampf(f,0,1)*(len(clip)-1)
    var j = int(min(floor(at),len(clip)-2))
    var sx = s*[1,0.95,1.04,1.10,0.80][id]
    var sy = s*HERO_HEIGHTS[id]
    for i in range(len(poses.parts)):
        var p = poses.parts[i]
        var k = i*3
        var a = clip[j]
        var b = clip[j+1]
        var xx = x+sx*lerpf(a[k],b[k],at-j)
        var yy = y+sy*lerpf(a[k+1],b[k+1],at-j)
        var rot = lerpf(a[k+2],b[k+2],at-j)
        if p[0]=="Head" and id>0:
            var z = [1,0.51,0.55,0.5,0.57][id]
            var ox = [0,381,888,312,885][id]
            var oy = [0,449,379,1086,1101][id]
            var rx = pick(id%2==0,630,0)
            var ry = pick(id>2,638,0)
            cut("heads",[rx,ry,rx+624,ry,rx+624,ry+615,rx,ry+615],xx,yy,rot,ox,oy,sx*z,sy*z,alpha)
        else:
            cut(p[1],p[2],xx,yy,rot,p[3],p[4],sx*p[5],sy*p[5],alpha)

func watcher():
    var wind = 0.0
    var push = 0.0
    var stun = 0.0
    var fade = 1.0
    if phase=="enemy":
        wind = smoothstep(0,0.30,age)-smoothstep(0.30,0.52,age)
        push = smoothstep(0.32,0.52,age)-smoothstep(0.53,1,age)
    if phase=="strike" and hit:
        stun = sin(clampf((age-0.4)/0.4,0,1)*PI)
    if phase=="won":
        fade = 1-smoothstep(0,1.0,age)
    if fade>0.001:
        var t = pick(motion,time,0)
        var lean = 0.013*sin(t*1.7)+0.09*wind-0.11*push+0.1*stun
        var scale_y = 0.273*(0.986+0.014*sin(t*1.7))*fade
        var sx = 908+wind*14-push*29+stun*18
        var sy = 294+sin(t*1.7)*4-wind*41+push*12+95*(1-fade)
        var rot = -0.13+wind*0.35-push*0.36+0.025*sin(t*1.3)
        cut("watch",[830,0,1254,0,1254,1200,1072,1200,1040,322,830,322],sx,sy,rot,1110,469,0.21,0.21,fade)
        cut("watch",[0,0,813,0,816,845,1081,1220,1080,1254,0,1254],966,434,lean,510,1212,0.273,scale_y,fade)
        var lx = sx-34*cos(rot)+47*sin(rot)
        var ly = sy-34*sin(rot)-47*cos(rot)
        var sw = sin(t*2)*0.09+wind*0.37-push*0.65
        if fade>0.45:
            glow(lx-31*sin(sw),ly+32,48+wind*47+sin(t*6)*4,"#ffad32")
        cut("watch",[844,395,1023,395,1023,758,844,758],lx,ly,sw,932,445,0.21,0.21,fade)
        if phase=="enemy" and age>0.28 and age<0.53:
            var a = smoothstep(0.28,0.52,age)
            var tx = lerpf(lx,325,a)
            var ty = lerpf(ly+35,336,a)-sin(a*PI)*58
            glow(tx,ty,37,"#ffa935")
            dot(tx,ty,6,"#fff7b0")

func paint_hero():
    var mode = pick(shield>0,1,0)
    var f = fmod(time/4.0,1.0)
    var alpha = 1.0
    if phase=="strike":
        mode = pick(held,3,2)
        f = age/0.8
    elif phase=="guard" and not held:
        mode = 7
        f = age/0.38
    elif phase=="enemy":
        mode = pick(held,1,0)
        if hit:
            mode = pick(damage==0,4,5)
            f = (age-0.52)/0.52
    elif phase=="lost":
        mode = 6
        f = age/1.3
        alpha = 1-smoothstep(0.6,1.55,age)
    if not active_actor and alpha>0.001:
        hero(race,286,431,0.304,mode,f,alpha)

func actors():
    watcher()
    paint_hero()
    if motion and ended() and not (active_actor and phase=="lost"):
        var x = pick(phase=="lost",285,960)
        var start = pick(phase=="lost",0.55,0.1)
        for i in range(26):
            var t = age-start-0.017*i
            if t>0 and t<2.6:
                var xx = x+sin(i*73)*t*89+cos(i*17)*57+sin(t*4+i)*31
                var yy = 405-i%6*14-t*(66+i%8*14)
                var wing = abs(sin(t*13+i))*5+1
                oval(xx-wing,yy,wing,3,"#ffcb60")
                oval(xx+wing,yy,wing,3,"#ffe492")
    if popage<0.83:
        var y = 238-popage*93
        var fs := 35 if critical_pop else 27
        txt(pop,popx+2,y+2,fs,ink)
        txt(pop,popx,y,fs,"#ffcf52" if critical_pop else white)
        if motion and popage<0.24:
            for i in range(9):
                var a = i*2.4
                var d = popage*238
                var x = popx+pick(popx<500,0,-16)
                ln(x+cos(a)*d,330+sin(a)*d,x+cos(a)*(d+12),330+sin(a)*(d+12),gold,2)

func txt(s,x,y,fs,col):
    var w=face.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
    draw_string(face,Vector2(round(x-w/2),round(y)),s,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,Color(col))

func box(x,y,w,h,col):
    draw_rect(Rect2(x,y,w,h),Color(col))

func border(x,y,w,h,col,th):
    draw_rect(Rect2(x,y,w,h),Color(col),false,th,true)

func ln(x,y,x2,y2,col,th):
    draw_line(Vector2(x,y),Vector2(x2,y2),Color(col),th,true)

func dot(x,y,r,col):
    draw_circle(Vector2(x,y),r,Color(col),true,-1,true)

func oval(x,y,w,h,col):
    draw_set_transform(Vector2(x,y),0,Vector2(w,h))
    draw_circle(Vector2.ZERO,1.0,Color(col))
    draw_set_transform(Vector2.ZERO)

func glow(x,y,r,col):
    for i in range(1,11):
        draw_circle(Vector2(x,y),r*i/10.0,Color(Color(col),0.053))

func pic(id,x,y,w,h):
    draw_texture_rect(images[id],Rect2(x,y,w,h),false)

func sprite(id,x,y,w,h,u,v,rot):
    draw_set_transform(Vector2(x,y),rot)
    pic(id,-w*u,-h*v,w,h)
    draw_set_transform(Vector2.ZERO)

func region(id,sx,sy,sw,sh,x,y,w,h):
    draw_texture_rect_region(images[id],Rect2(x,y,w,h),Rect2(sx,sy,sw,sh))

func cut(id,pts,x,y,rot,ox,oy,sx,sy,alpha):
    var tex=images[id]
    var coords=PackedVector2Array()
    var uv=PackedVector2Array()
    for i in range(0,len(pts),2):
        var point=Vector2(pts[i],pts[i+1])
        coords.append(((point-Vector2(ox,oy)).rotated(rot))*Vector2(sx,sy)+Vector2(x,y))
        uv.append(point/tex.get_size())
    draw_colored_polygon(coords,Color(1,1,1,alpha),uv,tex)
