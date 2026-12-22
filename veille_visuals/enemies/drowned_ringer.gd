extends "res://veille_visuals/enemies/bell_ringer.gd"
const WATER=Color("93d4d4")

func _init():
    super()
    wet=true

func drops(at:Vector2):
    var height:=maxf(0,-at.y-4)
    if height<11 or ink_only: return
    for i in 3:
        var q:=fposmod(clock*1.22+i*.33,1)
        var p:=at+Vector2(6*sin(i*2.4),height*q*q)
        space(p)
        fill(WATER,[0,-9,-3,0,0,4,3,0],1.3)
    space()
    var rush:=pulse(.28,.37,.57)+pulse(.68,.77,1.0) if clip=="knell" else 0.0
    for side in [-1,1]:
        draw_set_transform(Vector2(at.x,-3),0,Vector2(1,.17))
        var k:=fposmod(clock*.72+side*.26,1)
        draw_arc(Vector2.ZERO,8+29*k+32*rush,0,TAU,28,pigment(Color(WATER,(1-k)*.6)),2,true)
    space()
