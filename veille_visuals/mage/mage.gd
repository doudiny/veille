extends Node2D
## Acteur autonome. Origine entre les bottes, unités du cadre 1280 × 720.
const BODY = preload("augure-c2.png")
const HEADS = preload("res://veille_visuals/heads.png")
const PEOPLES = ["Humain", "Elfe", "Nain", "Orc", "Gobelin"]
const ACTIONS = ["Repos", "Garde", "Incantation", "Incantation en garde", "Blocage", "Recul", "Chute", "Levée de garde"]
const TIMES = [4.0, 4.0, 0.8, 0.8, 0.52, 0.52, 1.55, 0.38]
const SIZES = [Vector2.ONE, Vector2(.95,1.05), Vector2(1.04,.8), Vector2(1.10,1.12), Vector2(.8,.73)]
const INK = "160f11"
const ROOT = Vector2(468,1655)
const HIP = Vector2(480,970)
const NECK = Vector2(474,372)
const ELBOW = Vector2(721,775)
const WRIST = Vector2(780,500)
const SHOULDER = Vector2(339,576)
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
    skeleton.scale = SIZES[id]*.16
    petals = Node2D.new()
    add_child(petals)
    var skin:String = ["ffffff","fff4ee","e6e1e0","aebbd0","b0c691"][id]
    # Bottes fixes, cuisses sous les pans du manteau.
    var feet := bone("Bottes",skeleton,ROOT,ROOT)
    piece(feet,ROOT,[25,1655,25,1470,115,1430,135,1298,250,1228,363,1241,395,1297,364,1325,336,1385,279,1420,214,1510,225,1655])
    piece(feet,ROOT,[606,1284,618,1190,685,1121,754,1110,820,1296,956,1655,650,1655,648,1490,592,1383])
    var skirt := bone("Tunique",skeleton,HIP,ROOT)
    piece(skirt,HIP,[206,906,552,751,649,805,702,946,784,1103,740,1117,658,1152,603,1236,525,1210,402,1290,340,1302,357,1250,246,1238,175,1255,184,1219,210,1149,154,1100,116,1133,92,1320,35,1187,72,1030],null,INK)
    piece(skirt,HIP,[57,1160,101,1029,213,987,172,1067,101,1184,88,1282],null,"734d66")
    piece(skirt,HIP,[282,920,620,815,688,937,758,1100,621,1125,442,1244,299,1206,171,1236],null,"70485f")
    piece(skirt,HIP,[312,1140,383,1109,521,940,553,812,629,804,679,856,809,1106,748,1111,678,1129,624,1183,598,1305,580,1521,351,1455,370,1383,420,1301,350,1300,359,1250,256,1234,174,1269,148,1231,216,1105,275,1087])
    var body := bone("Buste",skeleton,HIP,ROOT)
    # Doublure et bras arrière sous la manche mobile.
    piece(body,HIP,[276,532,568,474,665,530,708,824,630,927,486,984,224,1020,176,836],null,INK)
    piece(body,HIP,[216,665,301,566,362,610,324,979,153,1091,43,1124,86,961,158,833],null,INK)
    piece(body,HIP,[233,668,293,589,333,684,248,878,270,805,157,1021,62,1101,123,915,193,849,169,854],null,"68425c")
    piece(body,HIP,[315,563,616,583,657,730,514,921,273,913],null,"432d43")
    var arm := bone("Bras",body,Vector2(593,573),HIP)
    piece(arm,Vector2(593,573),[517,522,654,534,757,614,808,783,679,870,576,756],null,INK)
    piece(arm,Vector2(593,573),[587,560,651,560,738,626,767,750,681,809,622,690],null,"69445c")
    var sleeve := bone("Manche",arm,ELBOW,Vector2(593,573))
    var hand := bone("Main",sleeve,WRIST,ELBOW)
    piece(hand,WRIST,[683,246,841,246,837,465,798,529,779,587,742,522,745,475,686,448],BODY,skin)
    piece(sleeve,ELBOW,[640,744,674,568,707,529,738,476,753,473,752,516,780,573,811,496,900,533,910,1020,782,1014,696,917,643,821])
    piece(sleeve,ELBOW,[738,548,752,506,779,574,800,510,820,553,816,687,766,615],null,INK)
    # Ceinture et col arrière.
    piece(body,HIP,[490,791,575,718,637,705,649,771,644,809,489,815])
    piece(body,HIP,[308,360,404,338,426,353,516,399,537,367,646,404,619,471,301,483])
    var head := bone("Tete",body,NECK,HIP)
    if id == 0:
        piece(head,NECK,[298,74,643,74,642,358,543,351,516,405,415,362,406,346,300,342])
    else:
        var offset:Vector2 = [Vector2.ZERO,Vector2(381,449),Vector2(913,379),Vector2(312,1086),Vector2(932,1101)][id]
        var x := 630 if id%2 == 0 else 0
        var y := 638 if id>2 else 0
        var size:float = [1,.65,.85,.69,.78][id]
        var rect := [x,y,x+624,y,x+624,y+616,x,y+616]
        piece(head,offset,rect,HEADS,"ffffff",size)
    # Le livre reste solidaire de la main gauche.
    var book := bone("Livre",body,SHOULDER,HIP)
    piece(book,SHOULDER,[5,937,104,731,213,614,315,547,420,574,565,649,615,674,522,751,493,807,558,864,383,1129,350,1162,276,1096,205,1141,157,1062,51,1131,0,1082])
    piece(body,HIP,[194,588,292,520,387,534,432,588,344,564,272,568,222,605],null,INK)
    var collar := bone("Col",body,NECK,HIP)
    piece(collar,NECK,[135,591,230,453,285,391,346,368,409,355,476,382,530,404,607,419,624,448,684,489,699,549,670,616,620,666,510,641,414,590,322,552,265,558,194,608])
    if id == 2:
        # Les trois anneaux restent devant le col.
        var beard := bone("Barbe",body,NECK,HIP)
        piece(beard,Vector2(913,379),[925,284,989,221,1126,247,1232,339,1232,620,944,620,951,459,921,396],HEADS,"ffffff",.85)
    # La manche reste sous le col. Couverture et doigts suivent le même pivot.
    var cover := bone("Couverture",body,SHOULDER,HIP)
    # Même profondeur que le CanvasGroup pour partager le fondu.
    piece(cover,SHOULDER,[345,718,382,716,558,864,384,1130,339,1114,282,1063,267,940,286,817])
    # Main gauche sur la couverture.
    piece(cover,SHOULDER,[194,954,221,922,249,920,295,960,322,1031,295,1044,288,1076,201,1063,191,1012],BODY,skin)
    pose(0,0)


func pulse(t:float, peak:float, hold:float, end:float) -> float:
    return smoothstep(0,peak,t)*(1.0-smoothstep(hold,end,t))

## Échantillonnage absolu en secondes. Aucune logique de combat.
func pose(mode:int, seconds:float):
    var t := clampf(seconds / TIMES[mode],0,1)
    var breath := 0.0
    var guard := 1.0 if mode in [1,3,4] else 0.0
    var load_back := 0.0
    var reach := 0.0
    var hit := 0.0
    var drop := 0.0
    var trail := 0.0
    if mode < 2:
        breath = pulse(t,.39,.42,.94)
    elif mode in [2,3]:
        load_back = pulse(t,.28,.31,.5)
        reach = smoothstep(.31,.50,t)*(1.0-smoothstep(.56,1,t))
        trail = smoothstep(.40,.59,t)*(1.0-smoothstep(.64,1,t))
        guard *= 1.0-pulse(t,.32,.65,1)
    elif mode in [4,5]:
        hit = pulse(t,.23,.26,1)*(0.38 if mode==4 else 1.0)
        trail = -.4*pulse(t,.38,.42,1)
    elif mode == 6:
        drop = smoothstep(.07,.79,t)
        load_back = pulse(t,.13,.15,.35)
    else:
        guard = smoothstep(0,1,t)
    var sway := -16*load_back+29*reach-32*hit+15*drop
    var sink := 7*load_back+13*reach+21*hit+124*drop+9*guard
    joints.Tunique.position = HIP-ROOT+Vector2(sway*.48,sink*.60)
    joints.Tunique.rotation_degrees = -2*trail+2*hit
    joints.Buste.position = HIP-ROOT+Vector2(sway,sink-12*breath)
    joints.Buste.rotation_degrees = -1.15*breath-7*load_back+11*reach-12*hit+35*drop+3*guard
    joints.Tete.rotation_degrees = 1.6*breath+4*load_back-9*reach-6*hit+17*drop-4*guard
    if race==2:
        joints.Barbe.rotation = joints.Tete.rotation
    joints.Col.rotation_degrees = .6*breath-2*trail+2*hit
    joints.Bras.rotation_degrees = 3*breath-17*load_back-58*reach+12*hit-12*guard+6*drop
    joints.Manche.rotation_degrees = -2*breath+21*load_back+115*reach+18*hit+26*guard+97*drop
    joints.Main.rotation_degrees = -3*breath-8*load_back+18*reach+8*trail+8*guard+22*drop
    joints.Livre.rotation_degrees = -1*breath-39*guard-9*load_back+6*reach-5*trail-7*hit+9*drop
    joints.Livre.position = SHOULDER-HIP+Vector2(37*guard,-97*guard-6*breath+11*trail)
    joints.Couverture.transform = joints.Livre.transform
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





