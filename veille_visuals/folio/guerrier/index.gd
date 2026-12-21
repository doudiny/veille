extends RefCounted
const FALLBACK=preload("warrior.fallback.png")
const IMAGES={
    "warrior.c01":preload("warrior.c01.png"),
    "warrior.c02":preload("warrior.c02.png"),
    "warrior.c03":preload("warrior.c03.png"),
    "warrior.c04":preload("warrior.c04.png"),
    "warrior.c05":preload("warrior.c05.png"),
    "warrior.c06":preload("warrior.c06.png"),
    "warrior.c07":preload("warrior.c07.png"),
    "warrior.c08":preload("warrior.c08.png"),
    "warrior.c09":preload("warrior.c09.png"),
    "warrior.c10":preload("warrior.c10.png"),
    "warrior.c11":preload("warrior.c11.png"),
    "warrior.c12":preload("warrior.c12.png"),
    "warrior.r01":preload("warrior.r01.png"),
    "warrior.r02":preload("warrior.r02.png"),
    "warrior.r03":preload("warrior.r03.png"),
    "warrior.r04":preload("warrior.r04.png"),
    "warrior.r05":preload("warrior.r05.png"),
    "warrior.r06":preload("warrior.r06.png"),
    "warrior.r07":preload("warrior.r07.png"),
    "warrior.r08":preload("warrior.r08.png"),
    "warrior.l01":preload("warrior.l01.png"),
    "warrior.l02":preload("warrior.l02.png"),
    "warrior.l03":preload("warrior.l03.png"),
    "warrior.l04":preload("warrior.l04.png"),
}
# Appeler après les banques existantes, uniquement pour la classe Guerrier.
static func illustration(id:String)->Texture2D:
    return IMAGES.get(id,FALLBACK) if id.begins_with("warrior.") else null
