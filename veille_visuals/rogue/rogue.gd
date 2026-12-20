extends Node2D
## Acteur autonome. Origine entre les bottes, unités du cadre 1280 × 720.
const BODY = preload("deterreur.png")
const HEADS = preload("res://veille_visuals/heads.png")
const PEOPLES = ["Humain", "Elfe", "Nain", "Orc", "Gobelin"]
const ACTIONS = ["Repos", "Garde", "Coup précis", "Estoc en garde", "Blocage", "Recul", "Chute", "Mise en garde"]
const TIMES = [4.0, 4.0, 0.8, 0.8, 0.52, 0.52, 1.55, 0.38]
const SIZES = [Vector2.ONE, Vector2(.95,1.05), Vector2(1.04,.8), Vector2(1.10,1.12), Vector2(.8,.73)]
const INK = "160f11"
const ROOT = Vector2(263,772)
const HIP = Vector2(272,380)
const NECK = Vector2(303,183)
const SHOULDER = Vector2(244,285)
const ELBOW = Vector2(208,395)
const WRIST = Vector2(299,451)
const REST = Vector2(318,201)
const GRIP = Vector2(403,251)
const KEYS = Vector2(221,449)
const BAG = Vector2(267,461)
static var textures := {}
var joints := {}
var race := 0
var skeleton: Node2D
var petals: Node2D

func bone(id:String, parent:Node2D, pivot:Vector2, base:Vector2) -> Node2D:
    var j := Node2D.new()
    j.name = id
    j.position = pivot-base
    parent.add_child(j)
    joints[id] = j
    return j

func piece(j:Node2D, pivot:Vector2, coords:Array, tex:Texture2D = BODY, tint:String = "ffffff", ratio := 1.0):
    var poly := Polygon2D.new()
    var uv := PackedVector2Array()
    var points := PackedVector2Array()
    for i in range(0,coords.size(),2):
        var v := Vector2(coords[i],coords[i+1])
        uv.append(v)
        points.append((v-pivot)*ratio)
    poly.polygon = points
    poly.uv = uv
    if tex:
        if not textures.has(tex):
            var img := tex.get_image()
            img.generate_mipmaps()
            textures[tex] = ImageTexture.create_from_image(img)
        poly.texture = textures[tex]
        poly.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
    poly.color = Color(tint)
    j.add_child(poly)

func _ready():
    configure(0)

func configure(id:int):
    if skeleton:
        skeleton.free()
        petals.free()
    race = id
    joints.clear()
    skeleton = CanvasGroup.new()
    add_child(skeleton)
    skeleton.scale = SIZES[id]*.35
    petals = Node2D.new()
    add_child(petals)
    var skin:String = ["ffffff","fff4ee","e6e1e0","aebbd0","b0c691"][id]

    var feet := bone("Bottes",skeleton,ROOT,ROOT)
    piece(feet,ROOT,[22,772,44,684,90,605,126,577,163,493,210,498,252,542,229,590,153,675,140,770])
    piece(feet,ROOT,[343,454,373,453,485,525,512,684,548,772,365,772,371,608,387,572,345,553])
    var belt := bone("Bassin",skeleton,HIP,ROOT)
    # Doublure sous la ceinture, entre les cuisses.
    piece(belt,HIP,[156,506,205,358,327,351,369,450,408,482,342,532,257,556,210,517],null,INK)
    piece(belt,HIP,[177,459,223,396,300,387,361,435,395,471,357,478,332,503,264,479,232,491],null,"473730")
    piece(belt,HIP,[191,428,233,392,295,403,335,389,370,453,322,430,353,466,276,455],null,INK)
    piece(belt,HIP,[220,408,248,393,286,409,239,419,265,427,202,450],null,"634d42")

    piece(belt,HIP,[160,456,185,421,218,451,183,503,144,519])
    var body := bone("Buste",skeleton,HIP,ROOT)
    # Coude du bras arrière. La main est solidaire du manche.
    piece(body,HIP,[285,244,343,261,371,307,391,321,355,375,318,353,275,311],null,INK)
    var rear := bone("AvantBrasPelle",body,GRIP,HIP)
    piece(rear,GRIP,[346,315,376,278,387,264,415,279,393,341,355,372,334,355],BODY,skin)
    piece(body,HIP,[160,313,230,217,311,214,348,254,337,319,326,371,313,402,232,392,172,366],null,INK)
    piece(body,HIP,[214,301,259,247,326,250,344,287,316,353,248,352,233,339,201,341])
    piece(body,HIP,[176,367,229,347,282,347,326,348,337,398,275,410,211,396],null,INK)
    piece(body,HIP,[198,369,242,356,245,383,202,388],null,"614535")
    piece(body,HIP,[233,357,281,348,324,352,334,388,262,390,236,382])
    # Le haut de la bande de lin rejoint le pan qui tombe de la ceinture.
    var sash := bone("Lin",body,HIP,HIP)
    piece(sash,HIP,[279,387,325,387,344,512,348,598,321,584,316,658,282,633,251,651,285,494],null,INK)
    piece(sash,HIP,[295,395,305,396,305,441,311,395,319,396,338,511,341,584,322,576,312,581,310,642,282,626,260,639,292,484],null,"dfc7a3")
    piece(sash,HIP,[304,399,309,410,315,581,310,593],null,INK)
    var cape := bone("Cape",body,SHOULDER,HIP)
    piece(cape,SHOULDER,[40,349,145,227,217,233,245,268,203,330,157,376,155,474,132,528,64,617,28,567])
    var head := bone("Tete",body,NECK,HIP)
    var offset:Vector2 = [NECK,Vector2(381,449),Vector2(932,379),Vector2(312,1086),Vector2(932,1101)][id]
    var ratio:float = [1,.365,.376,.33,.38][id]
    if id==0:
        piece(head,NECK,[212,37,399,34,391,184,342,174,315,207,269,171,264,161,216,127])
    else:
        var x := 630 if id%2==0 else 0
        var y := 638 if id>2 else 0
        piece(head,offset,[x,y,x+624,y,x+624,y+616,x,y+616],HEADS,"ffffff",ratio)
    var spade := bone("Pelle",body,REST,HIP)
    piece(spade,REST,[22,0,206,0,202,102,221,127,270,159,261,175,178,124,114,157,22,113])
    # Le manche reste continu sous le fermoir, même au recul.
    piece(spade,REST,[186,110,402,246,394,267,173,125],null,INK)
    piece(spade,REST,[183,114,400,252,394,262,177,124],null,"93694a")
    piece(spade,REST,[357,204,394,185,465,242,550,296,550,366,494,353,411,289,369,263,378,243,355,225])
    piece(spade,REST,[344,206,388,233,379,248,343,225],null,INK)
    piece(spade,REST,[348,211,384,234,376,244,346,223],null,"946949")
    var grip := bone("Poigne",spade,GRIP,REST)
    piece(grip,GRIP,[373,249,391,218,403,216,436,239,438,256,425,259,413,286,387,281],BODY,skin)
    var bag := bone("Bourse",belt,BAG,HIP)
    piece(bag,BAG,[247,455,276,458,302,488,302,522,283,549,238,548,239,498])
    var keys := bone("Cles",belt,KEYS,HIP)
    piece(keys,KEYS,[204,447,224,435,242,451,236,482,232,500,238,538,207,541,185,516])
    var upper := bone("BrasDague",body,SHOULDER,HIP)
    piece(upper,SHOULDER,[184,330,224,289,255,287,251,372,213,414,178,404,165,374],null,INK)
    piece(upper,SHOULDER,[162,370,186,339,225,328,245,358,243,375,212,397,198,410,168,409])
    var fore := bone("AvantBras",upper,ELBOW,SHOULDER)
    piece(fore,ELBOW,[197,407,207,383,224,369,260,376,282,414,304,428,277,468,235,434],null,INK)
    piece(fore,ELBOW,[200,406,207,387,224,374,240,374,265,403,245,434],BODY,skin)
    piece(fore,ELBOW,[241,437,246,416,264,401,296,419,282,450,275,462])
    var dagger := bone("Dague",fore,WRIST,ELBOW)
    piece(dagger,WRIST,[272,448,291,425,322,426,337,418,347,425,472,365,482,382,362,456,366,469,329,484,307,487,294,470])
    piece(dagger,WRIST,[273,446,287,429,321,426,345,462,329,475,302,484,291,471],BODY,skin)
    # Col supérieur au bras, puis barbe par-dessus le fermoir.
    var collar := bone("Col",body,NECK,HIP)
    piece(collar,NECK,[99,297,145,250,126,225,179,187,183,164,244,160,298,194,311,201,333,183,356,206,347,227,356,262,343,285,319,249,304,266,247,312,234,293,192,327,154,336])
    if id==2:
        var beard := bone("Barbe",body,NECK,HIP)
        piece(beard,offset,[925,284,989,221,1126,247,1232,339,1232,620,944,620,951,459,921,396],HEADS,"ffffff",ratio)
    pose(0,0)

func pulse(t:float, peak:float, hold:float, end:float) -> float:
    return smoothstep(0,peak,t)*(1.0-smoothstep(hold,end,t))

# Temps absolu en secondes. La pointe atteint sa cible à 0,40 s.
func pose(mode:int, seconds:float):
    var t := clampf(seconds/TIMES[mode],0,1)
    var breath := pulse(t,.38,.41,.96) if mode<2 else 0.0
    var guard := 1.0 if mode in [1,3,4] else 0.0
    var prep := 0.0
    var thrust := 0.0
    var drag := 0.0
    var block := 0.0
    var hit := 0.0
    var fall := 0.0
    var swing := 0.0
    if mode in [2,3]:
        prep = pulse(t,.24,.28,.49)
        thrust = smoothstep(.285,.50,t)*(1-smoothstep(.565,.99,t))
        drag = smoothstep(.42,.62,t)*(1-smoothstep(.63,1,t))
        guard *= 1-pulse(t,.32,.65,.99)
        swing = 9*prep-23*thrust+31*drag-7*smoothstep(.66,.84,t)*(1-smoothstep(.84,1,t))
    elif mode in [4,5]:
        var recoil := pulse(t,.21,.26,1)
        block = recoil if mode==4 else 0.0
        hit = recoil if mode==5 else 0.0
        drag = -pulse(t,.38,.45,1)
        swing = (19*recoil+16*drag)*(1 if mode==5 else .55)
    elif mode==6:
        hit = pulse(t,.12,.16,.39)
        fall = smoothstep(.12,.78,t)
        swing = 17*hit-23*pulse(t,.56,.61,.92)
    elif mode==7:
        guard = smoothstep(0,1,t)
        swing = -8*pulse(t,.55,.58,1)
    var shift := Vector2(16*thrust-8*prep-17*hit-8*block,10*thrust+6*prep+12*guard+8*block+16*hit+66*fall)
    joints.Bassin.position = HIP-ROOT + shift*.58
    joints.Buste.position = HIP-ROOT + shift-Vector2(0,6*breath)
    var lean := -1.1*breath-8*prep+14*thrust+5*guard-6*block-17*hit+42*fall
    joints.Buste.rotation_degrees = lean
    joints.Lin.rotation_degrees = -lean*.90
    joints.Tete.rotation_degrees = -.78*lean-8*hit+49*fall
    if race==2: joints.Barbe.rotation = joints.Tete.rotation
    joints.Cape.rotation_degrees = 2*breath+5*prep-9*thrust+6*drag+9*hit-31*fall
    joints.Pelle.rotation_degrees = -.62*lean-4*guard-17*thrust+2*drag+10*hit-11*fall
    joints.AvantBrasPelle.position = joints.Pelle.transform*(GRIP-REST)
    joints.AvantBrasPelle.rotation_degrees = joints.Pelle.rotation_degrees*.34
    joints.BrasDague.rotation_degrees = 2*breath+32*prep-80*thrust-45*guard+12*block+18*hit+14*fall
    joints.AvantBras.rotation_degrees = -lean-joints.BrasDague.rotation_degrees-2*breath+8*prep-34*thrust-42*guard-12*block+21*hit+52*fall
    joints.Dague.rotation_degrees = 3*breath-14*prep+56*thrust-5*guard-13*block+16*hit+32*fall
    joints.Cles.rotation_degrees = 2*breath+swing
    joints.Bourse.rotation_degrees = swing*.43
    skeleton.self_modulate.a = 1.0-smoothstep(.6,1.55,seconds) if mode==6 else 1.0
    petals.visible = mode==6
    if mode==6:
        butterflies(seconds)

func butterflies(seconds:float):
    for i in 12:
        if petals.get_child_count() <= i:
            var wings := Node2D.new()
            petals.add_child(wings)
            for sign_x in [-1,1]:
                piece(wings,Vector2.ZERO,[0,0,6*sign_x,-4,5*sign_x,0,2*sign_x,1,3*sign_x,4,0,2],null,"efb95f")
        var m := petals.get_child(i)
        var u := (seconds-.55-i*.025)/.7
        m.visible = u>0 and u<1
        m.position = Vector2(sin(17*i)*35+sin(i+u*4)*25,-75-i%4*11-u*(76+i*5))
        m.rotation = sin(i+u*6)*.5
        m.scale.x = .22+.78*absf(sin(u*15+i))
        m.modulate.a = pulse(u,.18,.65,1)
