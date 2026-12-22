extends "res://veille_visuals/enemies/engraving.gd"

var wet := false

func _init():
    actions=["lift","knell","rest"]

func _draw():
    var t:=clock*(1.23 if wet else 1.67)
    var f:=fall()
    var hit:=hurt()
    var wind:=float(stance=="lift")
    var low:=float(stance=="knell")
    var press:=0.0
    var strike:=0.0
    var swing:=0.0
    var brace:=0.0
    if clip=="lift":
        wind=smoothstep(.13,.82,u)+.06*pulse(.6,.8,1)
        brace=pulse(0,.18,.43)
    if clip=="knell":
        wind=1-smoothstep(.24,.50,u)
        low=smoothstep(.45,.83,u)
        press=pulse(.18,.42,.8)
        strike=pulse(.27,.51,.84)
        swing=pulse(.33,.55,.87)-.16*pulse(.62,.83,1)
        if wet:
            wind=1-smoothstep(.10,.31,u)+.62*pulse(.31,.47,.68)
            low=smoothstep(.67,.94,u)
            press=pulse(.07,.22,.46)+pulse(.45,.60,.9)
            strike=pulse(.11,.29,.46)+pulse(.48,.68,.92)
            swing=pulse(.16,.32,.5)+pulse(.54,.73,1)
    if clip=="rest": low=1-smoothstep(.42,.98,u)
    var drag:=pulse(.50,.68,.98) if clip=="knell" else 0.0
    var sink:=minf(1,low+f)
    var hip:=Vector2(13+wind*14-press*29+hit*10,-120+13*wind+sink*23+f*34)
    var back:=Vector2(2+wind*24-strike*32+hit*21-11*sink+sin(t)*2,-222-9*wind+sink*46+brace*19+sin(t)*3+hit*8+strike*30+int(wet)*6)
    back=back.lerp(Vector2(-26,-79),f)
    var hand:=Vector2(-66+wind*13+hit*14-strike*30,-151-64*wind+brace*24+sin(t-.3)*4+strike*18)
    hand=hand.lerp(Vector2(-66,-103),sink).lerp(Vector2(-72,-49),f)
    var angle:=(.11*sin(t-.92)-.18*wind+.19*hit+1.13*swing-.16*drag)*(1-sink*.7)-f*1.55
    # Le battant pivote sous la chape. Les deux poignées restent solidaires.
    var lean:=angle*.23
    var far:=hand+Vector2(-21,-14).rotated(lean)
    var near:=hand+Vector2(13,4).rotated(lean)
    var kind:=18 if wet else 15
    var shape:=DROWNED if wet else SEXTON
    var shoulder:=back+Vector2(29,11)
    var rear:=back+Vector2(-18,4)
    var elbow:=bent(back+Vector2(22-26*strike,73-13*wind-24*f),near)
    var far_elbow:=bent(back+Vector2(-46-18*strike,45-26*wind-22*f),far)
    var right:=wrist_at(far_elbow,far)
    var left:=wrist_at(elbow,near)
    habit(shape,back+Vector2(3,-22),hip,Vector2(18,2),167 if wet else 145,12*drag)
    sleeve(kind,rear,far_elbow,43,false)
    var bow:=.16*wind-.27*drag-.16*sink-.28*f+.25*hit+.028*sin(t-.25)
    portrait(shape,back+Vector2(-27,-2),110 if wet else 93,Vector2(.54,.73),bow)
    forearm(false,rear,far_elbow,right)
    space(hand,lean)
    var yoke:=[-28,-29,-21,-14,-2,26,13,4,21,-9]
    line(K,yoke,9)
    line(B,yoke,5.5)
    line(G,[-27,-28,-20,-14,-1,24,13,3,21,-9],1.6)
    for end in [Vector2(-28,-29),Vector2(21,-9)]:
        disc(end.x,end.y,5,K)
        disc(end.x,end.y,3.4,B)
        disc(end.x-.7,end.y-1,1.7,G)
    space()
    var hook:=hand+Vector2(-2,21).rotated(lean)
    var tip:=hook+Vector2(0,79).rotated(angle)
    var hue:=Color("8cd3d8") if wet else Color("ffbd55")
    halo(tip,29+23*wind,hue,.32+.9*wind)
    part(12,hook,Vector2(44,83),Vector2(.5,0),angle,Color("97bac3") if wet else Color.WHITE)
    grasp(false,right,far,far_elbow)
    sleeve(kind,shoulder,elbow,64,true)
    forearm(true,shoulder,elbow,left)
    grasp(true,left,near,elbow)
    if wet: drops(tip)
    if clip=="knell":
        if wet:
            ripples(tip,(u-.25)*3.1,hue,.77)
            ripples(tip,(u-.63)*2.8,hue,.92)
        else:
            ripples(tip,(u-.43)*2.1,hue)

func drops(_at:Vector2): pass
