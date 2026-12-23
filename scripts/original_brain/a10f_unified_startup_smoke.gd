extends SceneTree
const Port = preload("res://scripts/original_brain/original_master_unified_startup_stage46.gd")
var passed: int = 0
var port: RefCounted
func _ok(v: bool, label: String) -> bool:
    if v:
        passed += 1
        print("A10F_CHECK_PASS " + label)
        return true
    push_error("A10F_UNIFIED_STARTUP_SMOKE_FAILED " + label)
    if port != null: print("A10F_FORENSICS " + JSON.stringify(port.call("report")))
    quit(1)
    return false
func _data() -> Dictionary:
    return {"m_level":12,"m_name":"A10F_PRIVATE_FIXTURE","m_icon":145101001,
        "m_other_item_set":{"m_items":[{"m_item_id":8001,"m_quantity":3},{"m_item_id":655101001,"m_quantity":2},{"m_item_id":999999999,"m_quantity":1}]},
        "m_recipe_set":{"m_recipe_ids":[10001,10002]},
        "m_fight_counter_set":{"m_fight_counters":[{"m_scene_id":10001,"m_fight_idx":0,"m_fight_times":5,"m_reset_times":1}]},
        "m_card_set":{"m_cards":[{"m_card_id":145101001,"m_card_inst_id":901,"m_level":1,"m_slots":[{"m_slot_idx":2,"m_fabao":{"m_fabao_id":221111001,"m_fabao_inst_id":702,"m_level":1}}]}]},
        "m_fabao_set":{"m_fabaos":[{"m_fabao_id":221111001,"m_fabao_inst_id":701,"m_level":2,"m_host":0}]},
        "m_form_set":{"m_forms":[{"m_form_idx":0,"m_slots":[{"m_pos":0,"m_card_inst_id":901}]}]},
        "m_task_set":{"m_tasks":[{"m_task_id":1,"m_ongoing_step":2}]},
        "m_mail_box":{"m_mails":[{"m_sender_id":3,"m_content":"舰娘,hello,world"}]},
        "m_activity_set":{"m_activities":[{"m_activity_id":4,"m_activity_data":"50;90;0&100&2&3&6071,1,2#7011,1,5|"}]},
        "m_fabao_book":[65,160],"m_card_book":[129,255],"m_cardbook_damagestatus":[3,0],"m_first_card_id":145101001,"m_first_fabao_id":221111001,
        "m_copy_map_stars":[228,27],"m_level2_copy_map_stars":[255],"m_copy_map_rewards_taken_flags":[129,1],"m_level2_copy_map_rewards_taken_flags":[2],"m_country_fight_map_stars":{"m_country_map_stars":[{"m_scene_id":999,"m_country_one_map_stars":[1,2,3]}]}}
func _initialize() -> void: call_deferred("_run")
func _run() -> void:
    port = Port.new()
    var data: Dictionary = _data()
    var before: Dictionary = data.duplicate(true)
    if not _ok(not port.call("run_once"),"UNPREPARED_BLOCKED"): return
    var invalid: RefCounted = Port.new()
    var bad: Dictionary = data.duplicate(true)
    bad.erase("m_task_set")
    if not _ok(not invalid.call("prepare_fixture",bad) and invalid.call("report").get("events")==[] and not invalid.call("run_once"),"MISSING_ROOT_PREFLIGHT"): return
    invalid.call("close_fixture")
    invalid = Port.new()
    bad = data.duplicate(true)
    bad["m_fabao_set"]["m_fabaos"][0]["m_fabao_inst_id"] = 702
    if not _ok(not invalid.call("prepare_fixture",bad) and invalid.call("report").get("events")==[],"DUPLICATE_ASSET_PREFLIGHT_NO_EVENTS"): return
    invalid.call("close_fixture")
    invalid = Port.new()
    bad = data.duplicate(true)
    bad["m_copy_map_stars"] = [256]
    if not _ok(not invalid.call("prepare_fixture",bad) and invalid.call("report").get("events")==[],"LATE_LOADER_BAD_BYTE_PREFLIGHT_NO_EVENTS"): return
    invalid.call("close_fixture")
    if not _ok(port.call("prepare_fixture",data) and not port.call("prepare_fixture",data) and port.call("report").get("events")==[],"PREPARE_ONCE_NO_EVENTS"): return
    var bus: RefCounted = port.get("_bus")
    var owner: RefCounted = port.get("_owner")
    var pure: RefCounted = port.get("_pure")
    var remaining: RefCounted = port.get("_remaining")
    var rec: RefCounted = port.get("_record")
    var guard: RefCounted = port.get("_guard")
    var item: RefCounted = port.get("_item")
    var chip: RefCounted = port.get("_chip")
    var recipe: RefCounted = port.get("_recipe")
    var wire: Dictionary = port.get("_wire")
    if not _ok(is_same(rec.get("m_info"),wire) and not is_same(wire,data) and not guard.call("is_packet_bound"),"PRIVATE_ROOT_AND_DISTINCT_UNBOUND_GUARD"): return
    if not _ok(is_same(bus,rec.get("_dispatcher")) and is_same(bus,owner.get("_bus")) and is_same(bus,pure.call("fixture_dispatcher")) and is_same(bus,remaining.call("fixture_dispatcher")) and is_same(bus,item.get("_bus")) and is_same(bus,chip.get("_bus")) and is_same(bus,recipe.get("_bus")),"ONE_PRIVATE_OBSERVATION_BUS"): return
    if not _ok(port.call("run_once"),"FOURTEEN_LOADERS_RETURN"): return
    var report: Dictionary = port.call("report")
    if not _ok(report["completed"]==Port.ORDER and report["phase"]=="COMPLETE_PRIVATE_ONLY" and report["source_intervals_not_executed"]==15,"ORDER_AND_15_UNEXECUTED_INTERVALS"): return
    if not _ok(report["events"].size()==90 and report["events"].count("Event_ChipList_Changed")==76,"90_EVENTS_INCLUDING_76_CHIP"): return
    if not _ok(report["mock_trace"]==[["SDKLogin.OnEnterGame"],["SCPay.OnEnterGame"],["TDCCAccount.setAccount","A10F_PRIVATE_ACCOUNT"],["TDCCAccount.setLevel",12],["TDCCAccount.setAccountName","A10F_PRIVATE_FIXTURE"]],"BASE_SERVICE_MOCK_ORDER"): return
    var states: Dictionary = report["event_states"]
    if not _ok(states["Event_BaseInfo_Changed"]=={"icon":145101001,"item_loaded":false} and states["Event_ItemList_Loaded"]=={"quantity":3,"chip_loaded":false},"BASE_AND_ITEM_EVENT_STATE"): return
    if not _ok(is_same(item.call("get_item",1),wire["m_other_item_set"]["m_items"][0]) and is_same(chip.call("get_chip_by_id",655101001),wire["m_other_item_set"]["m_items"][1]) and is_same(recipe.call("get_recipe_infos"),wire["m_recipe_set"]["m_recipe_ids"]) and report["unknown_items"]==[999999999],"ITEM_CHIP_RECIPE_PACKET_ALIAS_AND_UNKNOWN"): return
    if not _ok(chip.call("get_chip_num",655101001)==2 and recipe.call("get_recipes_num")==2,"INVENTORY_VALUES"): return
    var counter: Dictionary = pure.call("snapshot","SCFightCounter")
    var stars: Dictionary = remaining.call("snapshot","SCFightStar")
    if not _ok(counter["m_counters"][10001]=={1:5} and stars["m_stars"][0][0]==0 and stars["m_stars"][0][3]==3 and stars["m_stars"][999]=={0:1,1:2,2:3},"COUNTER_AND_STARS_INTEGRATION"): return
    var cs: Dictionary = states["Event_CardList_Changed"]
    var fs: Dictionary = states["Event_FabaoList_Changed"]
    if not _ok(cs["first_card"]["hp"]==569 and cs["first_card"]["m_slots"][0]["m_fabao"]["power"]==84 and not cs["first_bag"].has("power") and cs["runtime_forms"]==0 and fs["first_bag"]["power"]==88 and fs["runtime_forms"]==0 and states["Event_Form_Changed"]=={1:901},"OWNER_EVENT_INTERMEDIATE_STATES"): return
    var card: Dictionary = owner.call("card_alias",901)
    if not _ok(is_same(card["m_slots"][0]["m_fabao"],owner.call("lookup_fabao",702)) and not is_same(card,wire["m_card_set"]["m_cards"][0]),"OWNER_INTERNAL_ALIAS_AND_DECLARED_COPY_BOUNDARY"): return
    if not _ok(states["Event_TaskList_Changed"]["tip_remaining_ms"]==-1 and remaining.call("status").get("tip_remaining_ms")==1500,"TASK_EVENT_BEFORE_WAIT"): return
    var mail: Dictionary = pure.call("snapshot","SCMail")
    var active: Dictionary = remaining.call("snapshot","SCActive")
    var book: Dictionary = pure.call("snapshot","SCBook")
    if not _ok(mail["m_mails"][0]["m_sender_name"]=="舰娘" and mail["m_mails"][0]["m_content"]=="hello,world" and active["m_activities"][0]["m_activity_detail"]["consumed"]==50 and book["m_card_book"][145101001]==1 and book["m_fabao_book"][1]==1,"MAIL_ACTIVE_BOOK_INTEGRATION"): return
    if not _ok(data==before and not guard.call("is_packet_bound") and not port.call("can_activate_master") and report["master_blocked"]==14,"CALLER_UNCHANGED_MASTER_LOCKED"): return
    if not _ok(not port.call("run_once") and port.call("report")["events"]==report["events"],"NO_STARTUP_REPLAY"): return
    if not _ok(port.call("close_fixture") and bus.call("listener_count","Event_BaseInfo_Changed")==0 and bus.call("listener_count","Event_ChipList_Changed")==0 and rec.get("m_info")==null and remaining.call("status").get("tip_remaining_ms")==-1 and owner.call("status").get("phase")=="CLOSED" and not port.call("run_once"),"CLOSE_LISTENER_AND_PENDING_TASK_CLEANUP"): return
    port = Port.new()
    if not _ok(port.call("prepare_fixture",data,true) and not port.call("run_once"),"MOCK_TDCC_FAILURE_AFTER_BASE_EVENT"): return
    var failed: Dictionary = port.call("report")
    if not _ok(failed["phase"]=="PARTIAL_FAILURE_NO_RETRY" and failed["completed"].is_empty() and failed["events"]==["Event_BaseInfo_Changed"] and not port.call("run_once") and not port.get("_item").call("is_loaded"),"FAILURE_STOPS_CHAIN_NO_REPLAY"): return
    if not _ok(port.call("close_fixture") and data==before,"FAILED_LIFECYCLE_CLOSE"): return
    print("A10F_UNIFIED_STARTUP_SMOKE_PASS checks="+str(passed)+" models=14 events=90 master_blocked=14")
    quit(0)
