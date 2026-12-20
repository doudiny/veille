extends SceneTree
const Bell = preload("res://veille_visuals/bell_motion.gd")

func _initialize():
    var bell = Bell.new()
    var period := TAU/Bell.RATE
    assert(bell.joint_at(0,true).get_rotation()<0)
    assert(is_zero_approx(bell.joint_at(Bell.DELAY,true).get_rotation()))
    assert(is_equal_approx(bell.joint_at(Bell.DELAY+period/4,true).get_rotation(),Bell.SWING))
    assert(bell.joint_at(0,true).is_equal_approx(bell.joint_at(period,true)))
    assert(bell.joint_at(1,false)==Transform2D.IDENTITY)
    for layer in [bell.back,bell.front,bell.head]:
        assert(not Geometry2D.triangulate_polygon(layer).is_empty())
    # À droite, la tige doit rester visible au-dessus du bord de la cloche.
    var right := bell.joint_at(Bell.DELAY+period*.75,true)
    for y in range(1080,1165):
        var sample := Vector2(594,y)
        assert(not Geometry2D.is_point_in_polygon(sample,bell.front))
        assert(absf((right.affine_inverse()*sample).x-Bell.HINGE.x)<23)
    for i in 120:
        var joint := bell.joint_at(period*i/120.0,true)
        assert((joint*Bell.HINGE).is_equal_approx(Bell.HINGE))
        assert(is_equal_approx((joint*Bell.BALL).distance_to(Bell.HINGE),Bell.BALL.distance_to(Bell.HINGE)))
    print("OK / Cloche, trois plans, pivot fixe, longueur, retard et arrêt")
    quit()
