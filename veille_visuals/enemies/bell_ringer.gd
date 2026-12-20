extends "res://veille_visuals/enemies/procession.gd"

var wet := false

func _init():
    actions=["lift","knell","rest"]

func _draw():
    var t:=clock*1.72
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
    var sink:=minf(1,low+f)
    var hip:=Vector2(13+wind*10-press*21+hit*10,-120+13*wind+sink*23+f*34)
    var back:=Vector2(2+wind*19-strike*17+hit*21-11*sink+sin(t)*2,-222-9*wind+sink*46+brace*19+sin(t)*3+hit*8+strike*30+int(wet)*6)
    back=back.lerp(Vector2(-26,-79),f)
    var hand:=Vector2(-66+wind*26+hit*14-strike*6,-156-57*wind+brace*24+sin(t-.3)*4+strike*18)
    hand=hand.lerp(Vector2(-66,-103),sink).lerp(Vector2(-72,-49),f)
    var angle:=(.11*sin(t-.92)-.18*wind+.19*hit+.64*swing)*(1-sink)-f*1.62
    var far:=hand+Vector2(-15,-10).rotated(angle)
    var near:=hand+Vector2(14,1).rotated(angle)
    var kind:=3 if wet else 0
    var shoulder:=back+Vector2(30,9)
    var elbow:=back+Vector2(31-13*strike,74-18*wind-24*f)
    arm_segment(15+kind,back+Vector2(-20,6),far,48,.28,21,Color("96939c"))
    # La traîne garde le sol lorsque le torse se replie.
    part(8+kind,Vector2(hip.x-3,2),Vector2(204 if wet else 182,-hip.y+39),Vector2(.5,1))
    cape(4+kind,back,Vector2(131 if wet else 119,hip.y-back.y+56),Vector2(.46,.23),-.1-.13*sink)
    part(kind,back+Vector2(-26,-3),Vector2(96,110) if wet else Vector2(88,115),Vector2(.53,.74),-.17*sink-.30*f+.2*hit+.1*wind+.026*sin(t))
    arm_segment(22 if wet else 19,elbow,near,29,.22,13)
    arm_segment(15+kind,shoulder,elbow,63,.25,30)
    space(hand,angle)
    line(K,[-18,-14,-11,7,0,27,16,-5],9)
    line(B,[-18,-14,-11,7,0,27,16,-5],5)
    for i in 4: line(P,[-11+i*3,5+i*5,-7+i*3,3+i*5],2)
    var hook:=hand+Vector2(0,20).rotated(angle)
    part(12,hook,Vector2(39,83),Vector2(.5,0),angle)
    grip(far,angle-.25)
    grip(near,angle+.2)
    if wet: drops(at_tip(hand,angle))

func at_tip(hand:Vector2,r:float) -> Vector2:
    return hand+Vector2(0,100).rotated(r)

func drops(_at:Vector2): pass
