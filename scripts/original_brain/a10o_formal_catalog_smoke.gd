extends SceneTree
const Adapter = preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
var checks: int = 0
func check(ok: bool, label: String) -> bool:
    if not ok:
        push_error("A10O_CHECK_FAIL " + label)
        quit(2)
        return false
    checks += 1
    print("A10O_CHECK_PASS " + label)
    return true
func _initialize() -> void:
    call_deferred("_run")
# A11E2: exercise the XML input of the *current* native layer, not the
# former compatibility TextureButton. A hidden tab may exist but never be clicked.
func source_header_button(view: Node, source_id: String, require_visible: bool = true) -> Button:
    var layer: Control = view.get("native_scene") as Control
    if not is_instance_valid(layer) or not layer.is_inside_tree() or layer.is_queued_for_deletion() or layer.get_parent()!=view or layer.name!="OriginalLayer": return null
    var nodes: Dictionary = view.get("native_nodes")
    var owner: Control = nodes.get(source_id,null) as Control
    if not is_instance_valid(owner) or not owner.is_inside_tree() or owner.is_queued_for_deletion() or not layer.is_ancestor_of(owner): return null
    var input: Button = owner.get_node_or_null("NativeButtonInput") as Button
    if not is_instance_valid(input) or input.is_queued_for_deletion() or input.disabled or input.pressed.get_connections().size()!=1: return null
    if require_visible and (not owner.is_visible_in_tree() or not input.is_visible_in_tree() or input.mouse_filter!=Control.MOUSE_FILTER_STOP): return null
    return input

func single_source_return(view: Node) -> bool:
    var input: Button = source_header_button(view,"idNewClose")
    if not is_instance_valid(input) or view.get_node_or_null("idNewClose_MainlineReturn")!=null: return false
    var owner: Control = input.get_parent() as Control
    var picture: TextureRect = owner.get_node_or_null("OriginalTexture") as TextureRect
    if not is_instance_valid(picture) or not picture.is_visible_in_tree() or picture.texture==null or picture.texture.resource_path!="res://legacy_res/UIPlay/btn-back.png": return false
    var visible_returns: int = 0
    var layers: int = 0
    var pending: Array[Node] = [view]
    while not pending.is_empty():
        var n: Node = pending.pop_back()
        if n.get_parent()==view and n.get_meta("source_tag", "")=="Layer": layers+=1
        if n is CanvasItem and (n as CanvasItem).is_visible_in_tree() and n.name in ["idNewClose","idNewClose_MainlineReturn"]: visible_returns+=1
        for child in n.get_children(): pending.append(child)
    return layers==1 and visible_returns==1

func _run() -> void:
    var adapter: RefCounted = Adapter.new()
    var v: Dictionary = adapter.call("resolve_preview",156502004,1)
    if not check(v.get("hp")==597 and v.get("att")==301 and v.get("def")==150,"SOURCE_LV1"): return
    var maxv: Dictionary = adapter.call("resolve_preview",156502004,60)
    if not check(maxv.get("hp")==2190 and maxv.get("att")==1068 and maxv.get("def")==622,"SOURCE_LV60"): return
    if not check(not adapter.call("resolve_preview",156502005,1).get("ok",true) and not adapter.call("resolve_preview",156502004,0).get("ok",true) and not adapter.call("resolve_preview",156502004,61).get("ok",true),"CONFIG_FENCE"): return
    if not check(v.get("owned_instance")==false and v.get("guild_status")=="BASELINE_ZERO_NOT_LIVE" and v.get("master_blocked")==14,"NO_FAKE_INSTANCE"): return
    if not check(adapter.call("catalog_count","Cards")==2461 and adapter.call("catalog_count","CardDesc")==2455 and adapter.call("catalog_count","Fabaos")==2106,"FULL_CATALOG_COUNTS"): return
    var missing: Array = [136501605,136501606,141102324,141102325,141102326,146501028]
    var omissions_ok: bool = true
    for cid in missing:
        if adapter.call("config","Cards",cid).is_empty() or not adapter.call("config","CardDesc",cid).is_empty():
            omissions_ok=false
    var talent: Dictionary = adapter.call("config","CardDesc",156502004).get("talentList",{})
    if not check(omissions_ok and talent.get("$n:1",{}).get("type")=="break" and not adapter.call("config","Fabaos",221112201).has("id"),"SOURCE_GAPS_AND_NUMERIC_KEYS"): return
    var cfg: Dictionary = adapter.call("config","Cards",156502004)
    cfg["hp"] = -1
    if not check(adapter.call("config","Cards",156502004).get("hp")==570 and adapter.call("base_card",145101001,1).get("hp")==569 and adapter.call("base_fabao",221111001,2).get("power")==88,"GENERIC_BASE_AND_COPY"): return
    var state: Dictionary = {"card_instances":[{"m_card_inst_id":1001,"m_card_id":156502004,"m_level":2},{"m_card_inst_id":1002,"m_card_id":156502004,"m_level":5}]}
    var original: Dictionary = state.duplicate(true)
    var first: Dictionary = adapter.call("query_snapshot",state,1001)
    var second: Dictionary = adapter.call("query_snapshot",state,1002)
    if not check(first.get("hp")==624 and second.get("hp")==705 and first.get("instance_id")==1001 and second.get("instance_id")==1002 and state==original and first.get("equipment_status")=="NOT_PROJECTED","SAME_CONFIG_DISTINCT_INSTANCES"): return
    var dup: Dictionary = {"card_instances":[state["card_instances"][0],state["card_instances"][0]]}
    if not check(adapter.call("query_snapshot",dup,1001).get("reason")=="GM_DUPLICATE_INSTANCE_ID" and adapter.call("query_snapshot",state,999).get("reason")=="GM_INSTANCE_NOT_FOUND" and not adapter.call("query_snapshot",{"card_instances":[{"m_card_inst_id":1.5,"m_card_id":156502004,"m_level":1}]},1).get("ok",true),"GM_IDENTITY_FENCE"): return
    var qual: Dictionary = adapter.call("gm_qualification")
    var real_ok: bool = not qual.get("ok",false) and qual.has("reason")
    if qual.get("ok",false):
        real_ok = int(qual["rows"])==int(qual["base_supported"])+int(qual["base_blocked"])
        var live: Dictionary = adapter.call("_read_gm")
        if not live.get("ok",false):
            real_ok=false
        else:
            var real_rows: Array = live["state"]["card_instances"]
            if not real_rows.is_empty():
                var row: Dictionary = real_rows[0]
                var result: Dictionary = adapter.call("read_gm_instance",int(row["m_card_inst_id"]))
                var expected_base: Dictionary = adapter.call("base_card",int(row["m_card_id"]),int(row["m_level"]))
                real_ok = real_ok and result.get("ok",false)==expected_base.get("ok",false)
                if result.get("ok",false):
                    real_ok = real_ok and result.get("instance_id")==int(row["m_card_inst_id"]) and result.get("hp")==expected_base.get("hp")
    print("A10O_GM_QUALIFICATION " + JSON.stringify(qual))
    if not check(real_ok,"REAL_GM_READONLY_STATUS"): return
    var scene: PackedScene = load("res://Main.tscn")
    var main: Node = scene.instantiate()
    root.add_child(main)
    await process_frame
    main.call("_open_signin_shell")
    await process_frame
    var page: Node = main.get("native_page_layer")
    var runtime: Node = page.get_node_or_null("R010A6_SignInRuntime")
    if not check(is_instance_valid(runtime),"FORMAL_SIGNIN_ENTRY"): return
    var data: Dictionary = runtime.get("data")
    var rows: Array = data.get("months",{}).get("11",[])
    var items: Dictionary = data.get("items",{})
    var reward: Dictionary = {}
    var day: int = -1
    for i in range(rows.size()):
        if int(rows[i].get("item_id",0)) == 156502004:
            reward = rows[i]
            day = i+1
            break
    if not check(day==3 and int(items.get("156502004",{}).get("runtime_type",-1))==0,"ORIGINAL_NOVEMBER_DAY3"): return
    var saved: Dictionary = (runtime.get("state") as Dictionary).duplicate(true)
    var mode: String = "NONCLAIM_DETAIL_ROUTE"
    if int(runtime.get("displayed_month"))==11 and day-1!=int(saved.get("step",0)):
        var button: BaseButton = page.find_child("SignInDay%02d" % day,true,false) as BaseButton
        if not is_instance_valid(button):
            push_error("A10O_CHECK_FAIL MISSING_SIGNIN_BUTTON")
            quit(2)
            return
        button.pressed.emit()
        mode = "REAL_NONCLAIM_BUTTON"
    else:
        # Never click the claimable day or alter the actual month/save.
        runtime.call("_open_native_detail",reward,items["156502004"],int(runtime.call("_reward_quantity",reward)))
    print("A10O_ROUTE " + mode)
    await process_frame
    var dialog: Node = page.find_child("A6D_Native_CardDesc",true,false)
    var view: Node = page.find_child("A8C_Formal_CardDesc_156502004",true,false)
    if not check(is_instance_valid(dialog) and is_instance_valid(view) and view.has_meta("a10n_card_preview") and view.get_meta("a10o_catalog_bound", "")=="A10O_FULL_SOURCE_CATALOG","FORMAL_CARDDESC_BOUND"): return
    var fields: Dictionary = view.get("info_source_bindings")
    var expected: Dictionary = {"idLV":"Lv.1","idTujian_zi_A_07":"兵力 597","idTujian_zi_A_08":"攻击 301","idTujian_zi_A_09":"防御 150"}
    var fx: Array = view.get("_fx_nodes")
    var matched: bool = fx.size()==2
    if matched:
        for key in expected:
            var owner: Node = fx[1].call("_original_node",key)
            var lbl: Label = owner.find_child("A7J_LuaBound_"+str(key),false,false) as Label if is_instance_valid(owner) else null
            if not is_instance_valid(lbl) or lbl.text!=expected[key] or fields.get(key,{}).get("origin")!="A10N_SOURCE_VIRTUAL_LV1_GUILD_BASELINE_ZERO":
                matched=false
    if not check(matched,"FOUR_ORIGINAL_TIMELINE_FIELDS"): return
    # Wait for the original deferred header synchronization, then use the
    # actual visible XML tab. Reacquire after every native layer rebuild.
    for frame in range(3): await process_frame
    var gear: Button = source_header_button(view,"idPage2")
    var hidden_detail: Button = source_header_button(view,"idPage1",false)
    if not check(is_instance_valid(gear) and is_instance_valid(hidden_detail) and not hidden_detail.is_visible_in_tree() and single_source_return(view),"EXISTING_TABS"): return
    gear.pressed.emit()
    for frame in range(3): await process_frame
    var detail: Button = source_header_button(view,"idPage1")
    if not check(int(view.get("current_page"))==3 and is_instance_valid(detail) and single_source_return(view),"EQUIPMENT_ROUTE"): return
    detail.pressed.emit()
    for frame in range(3): await process_frame
    if not check(int(view.get("current_page"))==1 and view.get("info_source_bindings").get("idTujian_zi_A_07",{}).get("text")=="兵力 597" and is_instance_valid(source_header_button(view,"idPage2")) and single_source_return(view),"DETAIL_REBIND"): return
    if not check(runtime.get("state")==saved,"NO_CLAIM_STATE_CHANGE"): return
    var close: Button = source_header_button(view,"idNewClose")
    if not check(is_instance_valid(close) and single_source_return(view),"EXISTING_CLOSE"): return
    print("A11E2_NATIVE_SIGNIN_RETURN path=",str(close.get_path())," input_connections=",close.pressed.get_connections().size())
    close.pressed.emit()
    for frame in range(3): await process_frame
    if not check(not is_instance_valid(dialog) and is_instance_valid(runtime) and runtime.is_inside_tree() and page.find_child("A6D_Native_CardDesc",true,false)==null and runtime.get("state")==saved,"RETURN_TO_SIGNIN"): return
    print("A10O_FORMAL_CATALOG_SMOKE_PASS checks=%d master_blocked=14" % checks)
    main.queue_free()
    await process_frame
    quit(0)
