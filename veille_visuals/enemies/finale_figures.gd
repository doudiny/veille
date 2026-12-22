extends "event_figures.gd"

# Attache du pan de manche sur le coude. La pointe reste en bas
# pendant le lever du bras et prend du retard au retour.
func train(joint: Vector2, near: bool, cloth: Color, trim: Color, length: float, sway: float):
	var h := minf(length,-joint.y-4)
	if h < 8: return
	var edge := Vector2(sway,h)
	var side := 1 if near else -1
	a.draw_set_transform_matrix(Transform2D(Vector2(side,0),edge/100,joint))
	shape(cloth.darkened(.46),[-16,-4,13,-8,18,23,16,39,25,85,14,79,8,98,2,82,-13,100,-9,55,-17,67,-12,28],3)
	shape(cloth,[7,5,14,13,12,34,21,78,12,68,8,90,1,57,4,70,0,16,6,32])
	shape(K,[-13,2,-3,21,-6,50,0,38,-10,89,-7,44,-14,54])
	line(trim,[14,23,13,36,22,81,13,74,8,93],2.1)

# La flamme pivote autour de sa mèche. Les deux contours ont des
# fréquences différentes. À l'arrêt, tout dépend de la même horloge.
func flame(p: Vector2, size: float, color: Color, time: float, tilt := 0.0):
	if size < .015: return
	var curl := 5*sin(time*2.3)+2*cos(time*4)
	var tip := -31+3*sin(time*3.3)
	if not a.ink_only: glow(p+Vector2(0,-12*size),27*size,color,.62)
	at(p,tilt,size)
	shape(color.darkened(.29),[-2,1,-8,-4,-10,-13,-7,-10,-6,-20,curl,tip,curl*.3+2,-19,
		5,-12,7,-17,10,-9,8,-4,4,1],1.8)
	shape(color,[-1,1,-7,-5,-6,-12,-4,-9,curl*.65-1,-23,2,-12,5,-7,7,-10,6,-3])
	shape(Color("fff9d5"),[0,1,-4,-4,-1,-13,1,-8,3,-10,4,-4])

# Les motifs de la famille peuvent aussi voyager vers le bénéficiaire.
# Le point d'arrivée, déjà déterminé, est dans le repère de l'acteur.
func trail(p: Vector2, target: Vector2, hue: Color, progress: float, width: float):
	if a.ink_only or progress <= 0 or progress >= 1: return
	for i in 7:
		var f := clampf(progress*1.34-.052*i,0,1)
		if f == 0 or f == 1: continue
		var d := p.lerp(target,f)+Vector2(0,-55*sin(f*PI))
		var angle := (target-p+Vector2(0,-55*PI*cos(f*PI))).angle()
		at(d,angle,(1-.09*i)*width*sin(PI*f))
		shape(Color(hue,1-.09*i),[-28,0,-3,-5,8,0,-3,5])
		shape(IVORY,[-8,0,-2,-2,6,0,-2,2])
