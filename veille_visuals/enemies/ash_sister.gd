extends "res://veille_visuals/enemies/procession.gd"
const VEIL=Color("e9dfc3")
const FOLD=Color("afa79c")
const SMOKE=Color("ccbda6")
const FIRE=Color("ff9851")
func _init():
    actions=["rescue","purify","mend","weaken","strike"]

func _draw():
    var t:=clock*1.47
    var f:=fall()
    var h:=hurt()
    var raise:=pulse(0,.29,.86) if clip in actions else 0.0
    var send:=pulse(.25,.52,.98) if clip in actions else 0.0
    var stab:=float(clip=="strike")*send
    var breathe:=sin(t)*3
    var b:=Vector2(7+18*h+6*raise-14*send,-171+breathe-14*raise+6*h+11*send).lerp(Vector2(-26,-67),f)
    var hand:=Vector2(-62+12*raise-13*send-6*stab+18*h,-131-42*raise-12*send+15*h+sin(t-.28)*3).lerp(Vector2(-63,-67),f)
    var sw:=.09*sin(t-1.1)+.33*h-.28*raise+.76*stab+.24*send
    var wrist:=hand+Vector2(14,4)
    var elbow:=b+Vector2(25-21*send,68-34*f-17*raise)
    arm_segment(16,b+Vector2(-21,8),hand+Vector2(-10,0),46,.21,18,Color("8b8693"))
    part(9,Vector2(5,3),Vector2(228,-b.y-2),Vector2(.5,1))
    cape(5,b,Vector2(155,142-68*f),Vector2(.45,.25),-.09)
    part(1,b+Vector2(-19,3),Vector2(118,112),Vector2(.47,.82),.14*raise+.22*h-.18*send-.41*f+.025*sin(t))
    arm_segment(16,elbow,wrist,47,.22,15)
    arm_segment(16,b+Vector2(27,12),elbow,69,.22,31)
    space(hand,sw)
    for side in [-1,1]:
        line(K,[side*9,-4,side*13,34],5)
        line(G,[side*9,-4,side*13,34],2)
    line(K,[-11,-3,0,12,12,0],5)
    line(G,[-11,-3,0,12,12,0],2)
    part(13,hand+Vector2(0,4).rotated(sw),Vector2(48,64),Vector2(.5,0),sw)
    grip(hand+Vector2(-12,-4),-.18)
    grip(wrist,.22)
    if ink_only: return
    for j in 4:
        var q:=fposmod(clock*.46+j*.25,1)
        disc(hand.x-24+sin(q*8)*6,hand.y+18-q*63,2+q*4,Color(SMOKE,(1-q)*.65))
    if clip in ["rescue","purify","mend","weaken"]:
        breath(hand+Vector2(0,24).rotated(sw))

func breath(from:Vector2):
    var purge:=clip=="purify"
    var black:=clip=="weaken"
    var col:=C if black else SMOKE if purge else Color("fff5c8")
    var power:=1.5 if clip=="rescue" else 1.0
    for i in 24:
        var q:=float(i)/24
        var s:=(u-.22-.28*q)/.46
        if s<=0 or s>=1: continue
        var p:=from.lerp(goal,s)
        p.y-=sin(PI*s)*((98 if purge else 42)+sin(11*q)*14)
        p.y+=sin(18*q+8*s)*sin(PI*s)*(24 if black else 7)
        var size:=sin(PI*s)*power
        disc(p.x,p.y,(11 if black else 3.5)*size,Color(col,.77))
        if purge: line(col,[p.x+5,p.y-6,p.x+9,p.y-12],2)
        if not black and i%3==0: disc(p.x,p.y-12,size*2,VEIL)
