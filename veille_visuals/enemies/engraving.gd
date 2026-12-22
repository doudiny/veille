extends "res://veille_visuals/enemies/procession.gd"

# Planches intactes. Les découpes obliques isolent la pointe du voile de la Sœur
# et le bandeau du Porte-cercueil. Les coordonnées sont en pixels de l'atlas.
const PRINT = preload("res://veille_visuals/enemies/office_grave.png")
enum { SEXTON, NUN, CARRIER, DROWNED }
const FACES = [
    [10,44,279,44,279,498,10,498],
    [283,106,610,106,610,291,638,427,638,511,283,511],
    [613,113,920,113,920,466,656,466,614,285],
    [923,88,1254,88,1254,521,923,521]
]
const GARMENTS = [
    Rect2(2,531,297,682), Rect2(300,524,317,689),
    Rect2(619,525,307,686), Rect2(929,523,323,686)
]

func portrait(id:int, at:Vector2, width:float, pivot:Vector2, rot:float):
    var edge := points(FACES[id])
    var shape := PackedVector2Array()
    var uv := PackedVector2Array()
    var box := Rect2(edge[0],Vector2.ZERO)
    for p in edge: box = box.expand(p)
    for p in edge:
        shape.append((p-box.position-pivot*box.size)*width/box.size.x)
        uv.append(p/PRINT.get_size())
    space(at,rot)
    draw_colored_polygon(shape,pigment(Color.WHITE),uv,PRINT)
    space()

# Les pans reposent au sol tandis que les épaules et la ceinture suivent
# les articulations. L'ourlet retarde légèrement son retour après la frappe.
func habit(id:int, collar:Vector2, hips:Vector2, hem:Vector2, width:float, drag:float):
    var box:Rect2 = GARMENTS[id]
    var prev := PackedVector2Array()
    var prev_uv := PackedVector2Array()
    space()
    for row in 9:
        var q := row/8.0
        var axis := collar.lerp(hem,q)
        var bend := sin(q*PI)
        axis.x += bend*(hips.x-(collar.x+hem.x)*.5)+drag*q*bend
        var edge := PackedVector2Array([axis-Vector2(width*.5,0),axis+Vector2(width*.5,0)])
        var uv := PackedVector2Array()
        for x in [0,1]: uv.append((box.position+Vector2(x,q)*box.size)/PRINT.get_size())
        if row > 0:
            draw_colored_polygon(PackedVector2Array([prev[0],prev[1],edge[1],edge[0]]),
                pigment(Color.WHITE),PackedVector2Array([prev_uv[0],prev_uv[1],uv[1],uv[0]]),PRINT)
        prev = edge
        prev_uv = uv

# L'acteur fait face à gauche. Le spectateur voit le dos de sa gauche
# et les phalanges repliées de sa droite. Le manche passe par « contact ».
const REAR = Color("b5a6a2")
const BONE = Color("c5b1a6")

func bent(elbow:Vector2,contact:Vector2) -> Vector2:
    return contact + Vector2(maxf(elbow.x-contact.x,36),clampf(elbow.y-contact.y,-37,37))

func wrist_at(elbow:Vector2,contact:Vector2) -> Vector2:
    return contact + contact.direction_to(elbow)*14

func sleeve(id:int,shoulder:Vector2,elbow:Vector2,width:float,near:bool):
    var tint:=Color.WHITE if near else REAR
    var cloth:Color=[Color("5a1d2f"),C,Color("503124"),Color("374445")][id-15]
    space(elbow)
    disc(0,0,width*.205,K)
    disc(0,0,width*.163,cloth*tint)
    arm_segment(id,shoulder,elbow,width,.27,width*.43,tint)

# Les deux points de l'os gravé sont obliques dans la planche (coude et
# carpe). On les aligne sur les articulations, y compris au repli du bras.
func forearm(near:bool,shoulder:Vector2,elbow:Vector2,wrist:Vector2,cloth:=false):
    var tint:=Color.WHITE if near else REAR
    var length:=elbow.distance_to(wrist)
    var angle:=(elbow-wrist).angle()
    space(wrist,angle)
    # Le centre de la manche recouvre le pli du coude. Le carpe reste
    # sous la manchette, y compris quand le bras est vu en raccourci.
    line(K,[-2,0,length,0],10)
    if cloth:
        fill(Color("453d47")*tint,[-3,-7,length*.55,-12,length+5,-12,length+9,2,
            length,14,length*.48,9,0,8],2)
        fill(K,[2,5,length*.46,2,length-3,-8,length*.53,6,length-2,11])
        fill(K,[9,-6,length*.44,-4,length*.84,-8,length*.4,0])
        line(Color("998e85")*tint,[3,-6,length*.26,-8,length*.52,-9],1.5)
    else:
        var w:=33.0 if near else 29.0
        var h:=length+6
        var span:=Vector2(.34*w,-.91*h)
        space(wrist,angle-span.angle())
        draw_texture_rect_region(LIMBS,Rect2(-.305*w,-.99*h,w,h),
            Rect2(1007,455,170,263),pigment(tint))
    space()
    arm_drawn.emit(near,shoulder,elbow,wrist)

func binding(wrist:Vector2,elbow:Vector2,tint:Color):
    space(wrist,(elbow-wrist).angle())
    fill(Color("654332")*tint,[-2,-8,3,-8.6,4,-4,4,4,3,8.6,-2,8,-1,3,-1,-4],1.6)
    line(B*tint,[-.9,-6,1,-6.7,2,-5],1)
    disc(1,1,1.55,K)
    disc(1,1,1,G*tint)
    space()

func grasp(near:bool,wrist:Vector2,contact:Vector2,elbow:Vector2):
    space(contact,(wrist-contact).angle())
    if near:
        # Le pouce se ferme derrière l'index. Quatre têtes métacarpiennes
        # et les tendons donnent le relief du dos de la main.
        fill(Color("a3887a"),[-8,-5,-8,-10,-5,-13,-1,-13,7,-8,4,-4],1.5)
        line(BONE,[-7,-10,-5,-12,-2,-12],1.4)
        fill(BONE,[-10,-6,-7,-10,1,-10,9,-7,14,-6,16,6,10,6,3,10,
            -3,10,-7,9,-8,6,-10,5,-10,1,-11,-1,-10,-4],1.7)
        fill(Color("887166"),[-5,-8,1,-9,10,-6,14,-6,14,5,10,5,4,8,-3,9,
            -1,7,9,4,11,1,9,-3])
        line(Color("e5d7c9"),[12,-4,10,-4,8,-5],1.2)
        fill(Color("bca398"),[6,4,10,1,13,.4,13,3,9,3])
        fill(Color("876f64"),[-9,-5,-6,-8,-7,-4,-5,-2,-6,2,-4,5,-3,8,
            4,6,10,4,14,4,14,6,10,6,3,9,-5,9,-7,6,-9,5,-9,0,-10,-2])
        fill(Color("f1dec9"),[-6,-9,-1,-9,10,-6,1,-6,-4,-7])
        fill(K,[-8,-4,-6,-5,1,-5,9,-3,-2,-4])
        fill(K,[-9,1,-6,-.7,1,-1,10,-.3,-3,0])
        fill(K,[-8,6,-5,3.5,7,2,1,4,-4,5])
        for i in 4:
            var x:=-5.5+absf(1.4-i)*1.3
            var y:=-7+i*4.5
            line(Color("f2e1cb"),[x-1.5,y+1.1,x,y-.3,x+2,y+.1],1.12)
            line(Color("645049"),[x-2.7,y+1,x-1.5,y+1.8],.87)
    else:
        # Seule la paume est conservée. Le moignon rectangulaire de la
        # planche est remplacé par l'avant-bras commun aux deux prises.
        draw_texture_rect_region(LIMBS,Rect2(-11,-12,26,24),Rect2(341,546,177,187),pigment(REAR))
    binding(wrist,elbow,Color.WHITE if near else REAR)
    hand_drawn.emit(near,wrist,contact)

func halo(at:Vector2, radius:float, hue:Color, strength:float):
    if ink_only: return
    radius = minf(radius,maxf(0,-at.y))
    space(at)
    for j in 8:
        draw_circle(Vector2.ZERO,radius*(1-.11*j),pigment(Color(hue,.037*strength)))
    space()

func ripples(at:Vector2, amount:float, hue:Color, scale_factor:=1.0):
    if ink_only or amount<=0 or amount>=1: return
    space(at)
    for i in 3:
        var f := clampf(amount*1.5-i*.16,0,1)
        var alpha := sin(PI*f)
        if alpha>0:
            var reach := (9+f*83)*scale_factor
            var edge := PI-asin(clampf(-at.y/reach,0,1))
            draw_arc(Vector2.ZERO,reach,maxf(2.23+.08*i,edge),4.13-.08*i,22,
                pigment(Color(hue,alpha*.91)),(4.1-i)*scale_factor,true)
    space()
