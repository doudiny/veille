extends SceneTree

func _initialize():
    call_deferred("run")

func run():
    var view = load("res://veille_visuals/battle_view.tscn").instantiate()
    root.add_child(view)
    view.set_process(false)
    view.motion = false
    view.set_hero_class("rogue")
    var actor = view.rogue_actor
    for id in 5:
        view.sync_state(view.RACES[id], 0)
        assert(actor.race == id and actor.visible)
        var fixed: Transform2D = actor.joints.Bottes.global_transform
        assert(fixed.origin.is_equal_approx(Vector2(286, 431)))
        for event in [["guard",0,5,0], ["strike",5,5,0], ["enemy",5,0,0],
                      ["strike",0,0,0], ["enemy",0,0,6], ["lost",0,0,0]]:
            view.present(event[0],event[1],event[2],event[3])
            for step in ceili(view.LENGTHS[event[0]]*60)+1:
                view._process(1.0/60)
                assert(actor.joints.Bottes.global_transform.is_equal_approx(fixed))
                assert(actor.joints.Poigne.global_position.is_equal_approx(actor.joints.AvantBrasPelle.global_position))
                if event[0]=="strike" and step==23:
                    assert(actor.joints.Dague.global_position.x > 330)
            await process_frame
        assert(actor.skeleton.self_modulate.a==0)
        for wing in actor.petals.get_children():
            assert(not wing.visible)
        view.sync_state(view.RACES[id],0,"lost")
        assert(actor.skeleton.self_modulate.a==0)
        view.sync_state(view.RACES[id],0)
        assert(actor.skeleton.self_modulate.a==1 and not actor.petals.visible)
        view.set_hero_class("mage")
        assert(view.show_mage and view.mage_actor.visible and not actor.visible)
        view.set_hero_class("warrior")
        assert(view.active_actor==null and not actor.visible and not view.mage_actor.visible)
        view.set_hero_class("rogue")
        assert(view.active_actor==actor and actor.visible and not view.mage_actor.visible)
    print("OK / Déterreur, cinq peuples, appuis, prise de pelle, estoc, disparition et changements de classe")
    quit()
