extends SceneTree

func _initialize():
    call_deferred("run")

func run():
    var view = load("res://veille_visuals/battle_view.tscn").instantiate()
    root.add_child(view)
    view.set_process(false)
    view.motion = false
    view.set_hero_class("mage")
    for id in 5:
        view.sync_state(view.RACES[id],0)
        assert(view.mage_actor.race == id)
        assert(view.mage_actor.visible)
        for action in ["strike","guard","enemy","lost","won"]:
            view.present(action,0,0)
            for i in 17:
                view._process(.1)
                await process_frame
            if action=="lost":
                assert(view.mage_actor.skeleton.self_modulate.a == 0)
        view.sync_state(view.RACES[id],0,"lost")
        assert(view.mage_actor.skeleton.self_modulate.a == 0)
        view.sync_state(view.RACES[id],5)
        assert(view.mage_actor.skeleton.self_modulate.a == 1)
    view.set_hero_class("warrior")
    assert(not view.mage_actor.visible)
    print("OK Reliquaire C2 · 5 peuples, événements, reprise et retour au Guerrier")
    quit()
