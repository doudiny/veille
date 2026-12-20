extends "res://veille_visuals/enemies/bell_ringer.gd"
const WATER=Color("93d4d4")

func _init():
    super()
    wet=true

func drops(at:Vector2):
    var height:=maxf(0,-at.y-4)
    if height<11: return
    for i in 3:
        var q:=fposmod(clock*1.22+i*.33,1)
        var p:=at+Vector2(6*sin(i*2.4),height*q*q)
        space(p)
        fill(WATER,[0,-9,-3,0,0,4,3,0],1.3)
    space()


