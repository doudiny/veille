extends Node2D
# Toutes les coordonnées dessinées sont locales aux pieds.
signal arm_drawn(near: bool, shoulder: Vector2, elbow: Vector2, wrist: Vector2)
signal hand_drawn(near: bool, wrist: Vector2, contact: Vector2)

const K = Color("120f18")
const B = Color("9e653b")
const G = Color("efbd71")
const P = Color("e2c69d")
const S = Color("ab7c63")
const C = Color("372736")
var actions: Array = []
var clip := ""
var seconds := 0.0
var length := 1.08
var clock := 0.0
var phase := 1
var stance := ""
var u := 0.0
var goal := Vector2.ZERO
var motion := true
var targeting := Rect2(-122,-317,244,321)
var offset_time := 0.0
var ink_only := false
var opacity := 1.0

func pigment(color:Color) -> Color:
    return Color(K if ink_only else color,color.a*opacity)

func place(slot:int,count:int):
    var x := 928.0 if count==1 else 436.0+(slot+.5)*828.0/count
    var width := minf(244,828.0/count-4)
    scale=Vector2.ONE*minf(.68,2.65/count)
    position=Vector2(x,432)
    $Intent.position=Vector2(0,-232/scale.y)
    targeting=Rect2(x-width/2,115,width,321)
    offset_time=slot*.79

func sync_state(unit:Dictionary):
    var ai:Dictionary=unit.get("ai",{})
    phase=int(ai.get("phase",1))
    stance=""
    if "knell" in actions:
        match int(unit.get("action",0))%3:
            1: stance="lift"
            2: stance="knell"
    clip=""
    goal=Vector2.ZERO
    seconds=0
    clock=offset_time
    u=0
    modulate=Color.WHITE
    visible=unit.get("hp",1)>0
    queue_redraw()

# Destination dans le repère du parent. Aucune notification de résolution.
func play_action(key:String, destination:=Vector2(325,336), duration:=1.08) -> bool:
    if not visible or (not key in actions and key not in ["hurt","death"]): return false
    # Une réaction peut arriver avant la dernière image au ralenti.
    # Garder les mains libérées et la pose de la nouvelle phase.
    if clip in ["free","cracked","command","mourn","rip"] and key!=clip:
        seek_action(length)
    # Marche, hurlement et couverture appartiennent aussi à d'autres acteurs.
    if "free" in actions:
        if key in ["claws","frenzy","howl"] and phase!=2: return false
        if key in ["march","bash","cover","free"] and phase!=1: return false
    goal=transform.affine_inverse()*destination
    clip=key
    length=maxf(.001,duration)
    modulate=Color.WHITE
    seek_action(0)
    return true

func seek_action(elapsed:float):
    seconds=maxf(0,elapsed)
    u=minf(seconds/length,1)
    if clip=="death": modulate.a=1-smoothstep(.72,1,u)
    if u>=1:
        if clip=="death": hide()
        if clip=="free": phase=2
        if clip in ["lift","knell","rest"]: stance=clip
        clip=""
        u=0
    queue_redraw()

func _process(delta:float):
    if not is_visible_in_tree(): return
    if motion: clock+=delta
    if clip!="": seek_action(seconds+delta)
    elif motion: queue_redraw()

func pulse(a:float,b:float,c:float) -> float:
    return smoothstep(a,b,u)-smoothstep(b,c,u)

func hurt() -> float:
    return pulse(0,.19,1) if clip=="hurt" else 0.0

func fall() -> float:
    return smoothstep(.06,.72,u) if clip=="death" else 0.0

func space(at:=Vector2.ZERO,angle:=0.0):
    draw_set_transform(at,angle)

func points(a:Array) -> PackedVector2Array:
    var path:=PackedVector2Array()
    for i in range(0,a.size(),2): path.append(Vector2(a[i],a[i+1]))
    return path

func fill(col:Color,a:Array,w:=0.0):
    var path:=points(a)
    draw_colored_polygon(path,pigment(col))
    if w>0:
        path.append(path[0])
        draw_polyline(path,pigment(K),w,true)

func line(col:Color,a:Array,w:=2.4):
    draw_polyline(points(a),pigment(col),w,true)

func disc(x:float,y:float,r:float,col:Color):
    draw_circle(Vector2(x,y),r,pigment(col),true,-1,true)

const OFFICE=preload("office.png")
const LIMBS=preload("membres.png")
# Boîtes sources en pixels, sans découpe destructive des deux planches.
const PARTS=[
    [30,5,246,314],[329,39,280,273],[644,27,273,288],[956,21,263,296],
    [43,323,234,292],[346,328,258,288],[655,330,248,285],[958,329,262,295],
    [2,638,316,280],[321,647,346,273],[690,637,189,282],[912,644,341,275],
    [91,923,137,321],[358,943,208,301],[673,922,185,322],
    [39,9,265,429],[349,14,265,426],[680,13,246,426],[985,17,235,440],
    [85,467,167,341],[341,546,250,187],[666,470,196,330],[1007,455,170,357],
    [39,838,252,249],[326,826,260,417],[721,827,101,411],[970,827,221,410]
]

func _ready():
    texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func part(id:int,at:Vector2,size:Vector2,pivot:=Vector2(.5,.5),r:=0.0,tint:=Color.WHITE):
    var src:Array=PARTS[id]
    var region:=Rect2(src[0],src[1],src[2],src[3])
    space(at,r)
    draw_texture_rect_region(OFFICE if id<15 else LIMBS,Rect2(-pivot*size,size),region,pigment(tint),false,true)
    space()

func arm_segment(id:int,a:Vector2,b:Vector2,w:float,slant:float,extra:=16.0,tint:=Color.WHITE):
    var d:=b-a
    var length:=d.length()
    var angle:=d.angle()-PI/2-atan2(slant*w,maxf(length,1))
    part(id,a,Vector2(w,length+extra),Vector2(.5+slant*.5,.14),angle,tint)

func grip(at:Vector2,r:=0.0):
    part(20,at,Vector2(35,26),Vector2(.36,.52),r)


# L’ourlet suit les grands plis de la pèlerine, au-dessus de la jupe.
func cape(id:int,at:Vector2,size:Vector2,pivot:Vector2,r:float):
    var border:=[0,0,1,0,1,.93,.85,.74,.9,.98,.62,.76,.67,.91,.44,.70,.33,.85,.24,.73,.03,.88,0,.82]
    if id==5: border=[0,0,1,0,1,.94,.78,.75,.81,.87,.57,.66,.53,.78,.30,.67,.06,.75,0,.72]
    if id==7: border=[0,0,1,0,1,.98,.79,.76,.82,.96,.70,.79,.62,.97,.51,.72,.44,.94,.36,.68,.22,.89,.17,.75,0,.94]
    var poly:=PackedVector2Array()
    var uv:=PackedVector2Array()
    var box:Array=PARTS[id]
    for v in points(border):
        poly.append((v-pivot)*size)
        uv.append((Vector2(box[0],box[1])+Vector2(box[2],box[3])*v)/OFFICE.get_size())
    space(at,r)
    draw_colored_polygon(poly,pigment(Color.WHITE),uv,OFFICE)
    space()
