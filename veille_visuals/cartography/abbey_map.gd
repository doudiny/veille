extends Control

signal node_requested(id: String)
signal node_hovered(id: String)

const FONT = preload("res://veille_visuals/Lora_700Bold.ttf")
const PAPER = preload("registre.png")
const ICONS = {
    "start": preload("icons/start.svg"),
    "combat": preload("icons/combat.svg"),
    "event": preload("icons/event.svg"),
    "elite": preload("icons/elite.svg"),
    "miniboss": preload("icons/miniboss.svg"),
    "forge": preload("icons/forge.svg"),
    "shop": preload("icons/shop.svg"),
    "rest": preload("icons/rest.svg"),
    "shrine": preload("icons/shrine.svg"),
    "boss": preload("icons/boss.svg"),
    "secret": preload("icons/secret.svg"),
    "unknown": preload("icons/unknown.svg"),
}
# Les maquettes autonomes antérieures ne fournissent pas de légende.
const NAMES = {"start":"Départ","combat":"Combat","event":"Événement","elite":"Élite",
    "miniboss":"Mini-boss","forge":"Forge","shop":"Marchand","rest":"Halte",
    "shrine":"Sanctuaire","boss":"Boss","secret":"Sacristie","unknown":"Brume"}
const INK = Color("101c24")
const WAX = Color("ffca73")
const BONE = Color("f0e5ca")
const DIM = Color("9fb0b0")
const SCARLET = Color("853338")
var model := {}
var places := {}
var coords := {}
var targets := {}
var hot := ""
var legend := true
var zoom := false
var panel := 240.0
var field := 1040.0
var gap := 42.0
var fog_texture: ImageTexture
var toggle: Button
var loupe: Button

func _ready():
    mouse_filter = MOUSE_FILTER_IGNORE
    toggle = _button()
    loupe = _button()
    toggle.pressed.connect(func(): legend = not legend; _layout())
    loupe.pressed.connect(func(): zoom = not zoom; _layout())
    resized.connect(_layout)
    fog_texture = _mist()
    _layout()

func _button() -> Button:
    var b := Button.new()
    b.flat = true
    b.mouse_default_cursor_shape = CURSOR_POINTING_HAND
    b.add_theme_font_override("font",FONT)
    b.add_theme_font_size_override("font_size",15)
    b.add_theme_color_override("font_color",WAX)
    for key in ["normal","pressed","hover","focus","disabled","hover_pressed"]:
        b.add_theme_stylebox_override(key,StyleBoxEmpty.new())
    b.focus_entered.connect(queue_redraw)
    b.focus_exited.connect(queue_redraw)
    add_child(b)
    return b

# Texture de présentation déterministe, sans accès au générateur du jeu.
static func _mist() -> ImageTexture:
    var noise := FastNoiseLite.new()
    noise.seed = 93
    noise.frequency = .028
    noise.fractal_octaves = 4
    var im := Image.create(320,180,false,Image.FORMAT_RGBA8)
    for y in 180:
        for x in 320:
            var density := clampf(.40+noise.get_noise_2d(x,y*2.7),0,1)
            im.set_pixel(x,y,Color(.66,.75,.75,.22*density*(1-smoothstep(.65,1,y/180.0))))
    return ImageTexture.create_from_image(im)

func present_map(snapshot: Dictionary) -> void:
    var refocus := targets.values().any(func(b): return b.has_focus())
    if hot!="": _inspect("")
    for b in targets.values():
        remove_child(b)
        b.queue_free()
    targets.clear()
    places.clear()
    model = snapshot.duplicate(true)
    if not model.has("legend"):
        model.legend = NAMES.duplicate()
        if not model.get("legacy_mini",false): model.legend.erase("miniboss")
        if not model.get("nodes",[]).any(func(n): return n.icon=="secret"): model.legend.erase("secret")
    for n in model.get("nodes",[]):
        var id := str(n.id)
        if n.state in ["fog","closed"] and n.icon!="boss":
            n.icon = "unknown"
            n.label = ""
        places[id] = n
        if n.state in ["fog","closed"] and n.icon!="boss": continue
        var button := _button()
        targets[id] = button
        button.accessibility_name = _caption(n)
        button.mouse_entered.connect(_inspect.bind(id))
        button.mouse_exited.connect(_leave.bind(id))
        if n.state=="available":
            button.focus_entered.connect(_inspect.bind(id))
            button.focus_exited.connect(_leave.bind(id))
            button.pressed.connect(_request.bind(id))
        else:
            button.focus_mode = FOCUS_NONE
            button.mouse_default_cursor_shape = CURSOR_ARROW
    _layout()
    if refocus:
        for id in targets:
            if places[id].state=="available" and targets[id].visible:
                targets[id].grab_focus()
                break

func _caption(n:Dictionary) -> String:
    if n.icon=="boss": return model.get("boss_label",n.label)
    return n.label if n.label!="" else model.legend.get(n.icon,"")

func _request(id:String):
    if places.has(id) and places[id].state=="available":
        node_requested.emit(id)

func _inspect(id:String):
    if id==hot: return
    hot=id
    queue_redraw()
    node_hovered.emit(id)

func _leave(id:String):
    if id==hot: _inspect("")

func _layout():
    if not is_node_ready() or toggle==null: return
    panel = clampf(size.x*.193,200,275)
    field = size.x-panel
    var h := size.y
    var steps := maxi(1,int(model.get("total_steps",15)))
    gap = (h-88)/steps
    var center := 0.5
    for n in places.values():
        if n.state=="current": center=n.x
    var base_y := h-32
    if zoom:
        gap *= 1.65
        base_y += clampf(gap*model.get("step",0)-h*.23,0,gap*steps-h+88)
    coords.clear()
    var rows := {}
    for id in places:
        var n: Dictionary = places[id]
        if not rows.has(n.rank): rows[n.rank]=[]
        rows[n.rank].append(id)
    for rank in rows:
        var ids:Array=rows[rank]
        ids.sort_custom(func(a,b): return places[a].x<places[b].x)
        var last := -INF
        for i in ids.size():
            var id:String=ids[i]
            var u := clampf(float(places[id].x),0,1)
            if zoom: u=clampf(.5+(u-center)*.95,.0,1.0)*.42+u*.58
            var x := field*lerpf(.135,.865,u)
            var y := base_y-float(rank)*gap
            if rank!=0 and rank!=steps:
                y += sin(float(rank)*3.7+i*4.1)*minf(3,gap*.06)
            x = clampf(x,last+47,field-32-(ids.size()-1-i)*47)
            last = x
            coords[id]=Vector2(x,y)
            if targets.has(id):
                var b:Button=targets[id]
                var d:=minf(44,gap*.84)
                if places[id].state=="available": d=minf(46,gap*1.06)
                else: d=minf(d,gap*.68)
                b.size=Vector2(46,d)
                b.position=coords[id]-b.size*.5
                b.visible=y>=10 and y<=h-10
    toggle.text = "Légende    −" if legend else "Légende    +"
    loupe.text = "Vue complète" if zoom else "Agrandir"
    for b in [toggle,loupe]:
        b.position=Vector2(field+18, h-52 if b==loupe else h*(.47 if model.has("boss_id") else .254))
        b.size=Vector2(panel-36,35)
    queue_redraw()

func _text(s:String,x:float,y:float,w:float,px:int,c:Color,align:=HORIZONTAL_ALIGNMENT_LEFT):
    draw_string(FONT,Vector2(x,y),s,align,w,px,c)

func _edge(e:Dictionary):
    if not coords.has(e.from) or not coords.has(e.to): return
    var a:Vector2=coords[e.from]
    var b:Vector2=coords[e.to]
    var state:String=e.state
    var c:Color={"available":WAX,"traveled":Color("cd9450"),"visible":Color("e1d4ae"),"fog":Color("8ea29fce"),"closed":Color("76817e73")}[state]
    var active := state in ["available","traveled"]
    var pts := PackedVector2Array()
    var delta := b-a
    var normal := delta.normalized().orthogonal()
    var seed := float((str(e.from)+"/"+str(e.to)).hash()%73)
    var pieces:=maxi(32,ceili(delta.length()/2.5))
    for j in pieces+1:
        var u:=float(j)/pieces
        var v:=lerpf(u,smoothstep(0,1,u),.62)
        var wobble:=sin(PI*u)*(sin(seed+u*6.28)*2.3+1.1*sin(seed*2+u*19))
        pts.append(Vector2(lerpf(a.x,b.x,v),lerpf(a.y,b.y,u))+normal*wobble)
    if active:
        draw_polyline(pts,Color("11181cbb"),5,true)
        draw_polyline(pts,c,2.8 if e.to!=hot else 4.0,true)
    else:
        var length := 0.0
        draw_polyline(pts,Color(c,c.a*.25),1,true)
        for j in pieces:
            length+=pts[j].distance_to(pts[j+1])
            if fmod(length,10)<6.3:
                draw_line(pts[j],pts[j+1],c,1.85 if state=="visible" else 1.45,true)

func _node(n:Dictionary):
    var p:Vector2=coords[n.id]
    var s:String=n.state
    var boss:bool=n.icon=="boss"
    var focus:bool=n.id==hot or (targets.has(n.id) and targets[n.id].has_focus())
    var pick:=s=="available"
    var here:=s=="current"
    var r:=minf(gap*.34,16.0)
    if boss: r=minf(gap*.43,20)
    if s=="visited": r*=.77
    if not boss and s in ["fog","closed"]:
        var tint := Color("94a9a8") if s=="fog" else Color("677879")
        draw_circle(p,7,INK)
        draw_texture_rect(ICONS.unknown,Rect2(p-Vector2.ONE*7,Vector2.ONE*14),false,tint)
        return
    var c := BONE
    if s=="visited": c=Color("b88b56")
    if pick or boss: c=WAX
    if focus: c=Color("fffae3")
    if pick:
        for k in 6:
            draw_circle(p,r+5+k*2,Color(1,.62,.19,.055 if focus else .034))
        draw_arc(p,r+3.6,0,TAU,48,c,2 if focus else 1.35,true)
        for j in [0,PI]:
            var offset := Vector2(r+6,0).rotated(j)
            draw_circle(p+offset,2.2,c)
    if here:
        for j in 18:
            draw_arc(p,r+3,j*TAU/18,(j+.55)*TAU/18,4,BONE,1.7,true)
        var mark:=p+Vector2(-r-13,0)
        draw_circle(mark,9,INK)
        draw_circle(mark+Vector2(0,-4),3,WAX)
        draw_colored_polygon(PackedVector2Array([mark+Vector2(0,-3),mark+Vector2(6,6),mark+Vector2(-6,6)]),WAX)
    if boss:
        for j in 12:
            draw_circle(p+Vector2(r-2,0).rotated(j*TAU/12),5,SCARLET)
    draw_circle(p,r,SCARLET if boss else (Color("593616") if pick else INK),true,-1,true)
    draw_arc(p,r,0,TAU,48,c,1.6 if pick or here or focus else 1.05,true)
    var side:=r*1.48
    draw_texture_rect(ICONS.get(n.icon,ICONS.unknown),Rect2(p-Vector2.ONE*side/2,Vector2.ONE*side),false,c)
    if s=="visited":
        draw_line(p+Vector2(-r,r),p+Vector2(r,-r),c,2,true)

func _draw():
    if model.is_empty(): return
    var h:=size.y
    draw_texture_rect(PAPER,Rect2(0,0,field,h),false)
    var border:=Color("b5a17585")
    draw_rect(Rect2(10,10,field-20,h-20),border,false,1)
    for e in model.edges:
        if e.state not in ["traveled","available"]: _edge(e)
    var mist_end:=0.0
    for n in places.values():
        if n.state=="fog" and n.icon!="boss":
            mist_end=maxf(mist_end,coords[n.id].y+gap*1.65)
            _node(n)
    if mist_end>0:
        draw_texture_rect(fog_texture,Rect2(0,0,field,mist_end),false)
    for e in model.edges:
        if e.state in ["traveled","available"]: _edge(e)
    for n in places.values():
        if n.state!="fog" or n.icon=="boss": _node(n)
    var x:=field+panel*.5
    draw_rect(Rect2(field,0,panel,h),Color("101920"))
    draw_line(Vector2(field,0),Vector2(field,h),border,2)
    _text("L’ABBAYE",field,h*.067,panel,23,WAX,HORIZONTAL_ALIGNMENT_CENTER)
    _text("Étape %02d   /   %02d"%[model.step,model.total_steps],field,h*.118,panel,17,BONE,HORIZONTAL_ALIGNMENT_CENTER)
    _text("Rencontre finale" if model.get("legacy_mini",false) else "Boss de l’abbaye",field,h*.171,panel,13,DIM,HORIZONTAL_ALIGNMENT_CENTER)
    var name_px:=clampi(int((panel-22)*16/maxf(1,FONT.get_string_size(model.boss_label,0,-1,16).x)),11,17)
    _text(model.boss_label,field,h*.217,panel,name_px,BONE,HORIZONTAL_ALIGNMENT_CENTER)
    for b in [toggle,loupe]:
        draw_rect(b.get_rect(),Color("243039"))
        draw_rect(b.get_rect(),WAX if b.has_focus() or b.is_hovered() else border,false,1)
    if legend:
        var top:=toggle.position.y+45
        var pitch:=(h-top-66)/maxi(1,model.legend.size())
        var y:=top+pitch*.5
        for key in model.legend:
            var d:=minf(26,pitch*.87)
            var tint:=WAX if key=="boss" else BONE
            draw_texture_rect(ICONS[key],Rect2(x-70,y-d*.5,d,d),false,tint)
            _text(model.legend[key],x-32,y+5,120,clampi(int(pitch*.7),12,16),tint)
            y+=pitch
    if hot!="" and places.has(hot) and targets[hot].visible:
        var title:=_caption(places[hot])
        var w:=minf(field-24,FONT.get_string_size(title,0,-1,16).x+32)
        var p:Vector2=coords[hot]
        var rect:=Rect2(clampf(p.x-w*.5,10,field-w-10),p.y-64 if p.y>72 else p.y+26,w,34)
        draw_rect(rect,INK)
        draw_rect(rect,WAX,false,1)
        _text(title,rect.position.x,rect.position.y+23,w,16,BONE,HORIZONTAL_ALIGNMENT_CENTER)


