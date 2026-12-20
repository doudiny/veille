extends "res://veille_visuals/enemies/procession.gd"
const GREY=Color("948074")
const PALE=Color("d3bd97")

func _init():
    actions=["march","cover","bash","free","claws","frenzy","howl"]

func _draw():
    var t:=clock*2
    var f:=fall()
    var hit:=hurt()
    var letgo:=smoothstep(.05,.23,u) if clip=="free" else float(phase==2)
    var drop:=smoothstep(.21,.55,u) if clip=="free" else float(phase==2)
    var tall:=smoothstep(.53,.93,u) if clip=="free" else float(phase==2)
    var lid:=pulse(.55,.66,.87) if clip=="free" else 0.0
    var fade:=smoothstep(.78,.99,u) if clip=="free" else float(phase==2)
    var shield:=pulse(.04,.44,.99) if clip=="cover" else pulse(.05,.47,.94) if clip=="bash" else 0.0
    var ram:=pulse(.26,.51,.84) if clip=="bash" else 0.0
    var walk:=pulse(.07,.53,1) if clip=="march" else 0.0
    var cry:=pulse(.14,.44,.93) if clip=="howl" else 0.0
    var swipe:=0.0
    var other:=0.0
    if clip in ["claws","frenzy"]:
        swipe=pulse(.07,.30,.46)
        other=pulse(.36,.56,.73)
        if clip=="frenzy": swipe+=pulse(.62,.8,.99)
    var reach:=swipe+other
    var pelvis:=Vector2(7+hit*11-17*walk+10*minf(1,shield),-93-tall*40-6*walk).lerp(Vector2(14,-56),f)
    var spine:=Vector2(-23+28*tall+15*hit-15*walk-15*reach+18*shield-24*ram+19*cry,-176-70*tall+sin(t)*4+hit*8+reach*25+9*ram+letgo*(1-tall)*10)
    spine=spine.lerp(Vector2(-20,-91),f)
    var foot:=Vector2(-30-20*walk,-12*pulse(.08,.3,.49) if clip=="march" else 0.0)
    leg(pelvis-Vector2(18,0),Vector2(-59-8*walk,-65-16*tall+21*f),foot)
    leg(pelvis+Vector2(20,0),Vector2(41+15*f,-57-10*tall),Vector2(71,0))
    var pivot:=spine+Vector2(58,76-47*f)
    pivot=pivot.lerp(Vector2(-61-20*ram,-53),shield)
    var tilt:=.29+.05*sin(t)*.24-.34*shield+.11*letgo
    pivot=pivot.lerp(Vector2(-84,-46),drop)
    pivot.x=minf(pivot.x,138-188*sin(tilt+(PI/2-tilt)*drop+.17))
    tilt=lerpf(tilt,PI/2,drop)
    var far:=spine+Vector2(-53,51)
    var front:=spine+Vector2(-3,50)
    far=far.lerp(spine+Vector2(-64+9*sin(t),122-65*cry-83*f),letgo)
    front=front.lerp(spine+Vector2(40+5*sin(t-.6),144-80*cry-96*f),letgo)
    far=far.lerp(Vector2(-88,-168),other)
    front=front.lerp(Vector2(-92,-153),swipe)
    front.y=minf(front.y,-57)
    far.y=minf(far.y,-56)
    var guard:=shield>.54
    if not guard and fade<1: coffin(pivot,tilt,lid,fade)
    arm(spine+Vector2(-23,4),far,other,letgo,false)
    body(spine,pelvis,letgo,t)
    face(spine+Vector2(-28,-4),-.29+.32*tall+.51*cry-.29*reach-.5*f+.3*hit,cry)
    if letgo<.5: grip(far,.35)
    if guard:
        coffin(pivot,tilt,lid,fade)
        front=pivot+Vector2(30,-91).rotated(tilt)
    if lid>0:
        # Le linceul se déverse par la fente, côté spectateur.
        space(pivot+Vector2(137,-46))
        var hem:=lid*69
        fill(P,[-11,0,21,-4,39,hem*.25,46,hem,27,hem*.87,10,hem+3,7,hem*.5],3)
        fill(GREY,[7,0,22,hem*.51,26,hem*.84,16,hem*.66])
        line(S,[21,0,33,hem*.42,38,hem*.76],2)
        space()
    arm(spine+Vector2(26,4),front,swipe,letgo,true)

func leg(top:Vector2,knee:Vector2,foot:Vector2):
    arm_segment(23,top,knee,56,.25,23)
    # La semelle reste horizontale tandis que le tibia suit le genou.
    var dy:=foot.y-knee.y+16
    var poly:=PackedVector2Array()
    var uv:=PackedVector2Array()
    for v in [Vector2(0,0),Vector2(1,0),Vector2(1,.74),Vector2(1,1),Vector2(0,1),Vector2(0,.74)]:
        var x:=lerpf(knee.x,foot.x,minf(1,v.y/.74))
        poly.append(Vector2(x+62*(v.x-.63),foot.y-dy*(1-v.y)))
        uv.append((Vector2(326,826)+Vector2(260,417)*v)/LIMBS.get_size())
    draw_colored_polygon(poly,pigment(Color.WHITE),uv,LIMBS)

func body(b:Vector2,pelvis:Vector2,loose:float,t:float):
    part(10,pelvis,Vector2(107,93-32*fall()),Vector2(.48,.19))
    var length:=b.distance_to(pelvis)
    part(6,b,Vector2(121,length+50),Vector2(.52,.22),(pelvis-b).angle()-PI/2)
    for s in [-1,1]:
        var start:=b+Vector2(s*22,8)
        var end:=Vector2(pelvis.x-s*23,pelvis.y-4).lerp(Vector2(b.x+s*32+sin(t+s)*7,minf(pelvis.y+51,-10)),loose)
        arm_segment(25,start,end,18,0,10)

func face(p:Vector2,angle:float,cry:float):
    part(2,p,Vector2(90,89),Vector2(.49,.74),angle)
    if cry>0 and not ink_only:
        space(p,angle)
        for i in 3:
            var x:=-46-21*cry
            line(Color(G,cry),[x,-12+i*8,x-16*cry,-19+i*15],2)
        space()

func arm(b:Vector2,hand:Vector2,claw:float,loose:float,near:bool):
    var joint:=b.lerp(hand,.52)+Vector2((30 if near else -17)*(1-claw),20+19*(1-loose)-14*fall())
    var tint:=Color.WHITE if near else Color("a99ea2")
    arm_segment(17,b,joint,60,.3,19,tint)
    arm_segment(22,joint,hand,33,.28,15,tint)
    if loose<.5:
        if near: grip(hand,(joint-hand).angle())
    else:
        part(21,hand,Vector2(37,59),Vector2(.63,.09),claw*1.19+.19,tint)

func coffin(p:Vector2,r:float,open:float,fade:float):
    opacity=1.0-fade
    part(14,p,Vector2(99,188),Vector2(.5,.98),r)
    part(26,p+Vector2(-10,-3).rotated(r),Vector2(77,177),Vector2(.5,.98),r-.25*open)
    opacity=1.0
