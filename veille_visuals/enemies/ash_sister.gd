extends "res://veille_visuals/enemies/engraving.gd"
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
    var stab:=pulse(.31,.50,.79) if clip=="strike" else 0.0
    var offer:=pulse(.08,.47,.91) if clip in ["purify","mend","rescue"] else 0.0
    var trail:=pulse(.43,.68,.99) if clip in actions else 0.0
    var breathe:=sin(t)*3
    var b:=Vector2(7+18*h+14*raise-22*send-10*stab,-171+breathe-14*raise+6*h+11*send).lerp(Vector2(-26,-67),f)
    var hand:=Vector2(-68+16*raise-28*send-15*stab+18*h,-122-36*raise-17*send-29*offer+15*h+sin(t-.28)*3).lerp(Vector2(-63,-67),f)
    var sw:=.09*sin(t-1.1)+.33*h-.52*raise+1.02*stab+.43*send-.26*trail
    var near:=hand+Vector2(15,5).rotated(sw*.23)
    var far:=hand+Vector2(-19,-10).rotated(sw*.23)
    var shoulder:=b+Vector2(27,12)
    var rear:=b+Vector2(-21,8)
    var elbow:=bent(b+Vector2(30-28*send,60-34*f-22*raise),near)
    var far_elbow:=bent(b+Vector2(-48,36-19*raise-5*f),far)
    var right:=wrist_at(far_elbow,far)
    var left:=wrist_at(elbow,near)
    habit(NUN,b+Vector2(6,-20),Vector2(16,-83),Vector2(11,2),224,14*trail)
    sleeve(16,rear,far_elbow,45,false)
    portrait(NUN,b+Vector2(-21,2),136,Vector2(.43,.74),.16*raise+.24*h-.19*send-.43*f+.032*sin(t-.4))
    forearm(false,rear,far_elbow,right,true)
    var origin:=hand+Vector2(0,52).rotated(sw)
    halo(origin,36+12*offer,FIRE,.8+raise)
    for side in [-1,1]:
        var take:=far if side<0 else near
        var anchor:=origin+Vector2(side*15,-12).rotated(sw)
        var top:=take+anchor.direction_to(take)*14
        line(K,[top.x,top.y,anchor.x,anchor.y],4.3)
        line(G,[top.x,top.y,anchor.x,anchor.y],1.8)
        disc(top.x,top.y,3.3,K)
        disc(top.x,top.y,2,G)
    part(13,origin+Vector2(0,-44).rotated(sw),Vector2(48,64),Vector2(.5,0),sw)
    grasp(false,right,far,far_elbow)
    sleeve(16,shoulder,elbow,67,true)
    forearm(true,shoulder,elbow,left,true)
    grasp(true,left,near,elbow)
    if ink_only: return
    # Le ruban de cendre part du brûleur, puis se défait dans son sillage.
    space(origin)
    for j in 18:
        var q:=fposmod(clock*.41+j/18.0,1.0)
        var drift:=sin(8*q-2*t)*9*q-20*q+23*q*sw
        var tone:=Color(SMOKE,(1-q)*.28)
        disc(drift,-q*86,1.5+q*5,tone)
        if j%4==0: disc(drift*1.5+6,-q*68,1.4,Color(FIRE,1-q))
    space()
    if clip in ["rescue","purify","mend","weaken"]:
        breath(origin)
    if stab>0: ripples(origin,(u-.42)*2.7,G,.68)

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
