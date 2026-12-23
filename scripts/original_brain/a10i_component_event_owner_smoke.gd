extends SceneTree
const Port = preload("res://scripts/original_brain/original_component_event_owner_stage49.gd")
var passed: int = 0
var port: RefCounted
var observed: Array = []
func _ok(v: bool, label: String) -> bool:
    if v:
        passed += 1
        print("A10I_CHECK_PASS " + label)
        return true
    push_error("A10I_COMPONENT_EVENT_OWNER_SMOKE_FAILED " + label)
    if port != null: print("A10I_FORENSICS " + JSON.stringify(port.call("owner_report")))
    quit(1)
    return false
func _event(args: Variant, label: String) -> void:
    observed.append([label,args])
func _data() -> Dictionary:
    var d: Dictionary = {"m_level":12,"m_name":"A10F_PRIVATE_FIXTURE","m_icon":145101001,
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
    d.merge({"m_christmas_begin_time":"a","m_christmas_end_time":"b","m_christmas_mask":[1,2],"m_country_fight_times":4,"m_yuanzhengbi":30,"m_explition_rob_times":3,"m_rob_times":2,"m_rob_times_restore_left":17,"m_get_vip_card":false,"m_is_get_today_gold":true,"m_next_explition_card_type":"12345,0|23451,1|34512,0|45123,1","m_MyExplitionInfo":{"m_info":[]},"m_trade_infos":{"m_trade_info":[]},"m_MyId":123,"m_icon_list":[145101001],"m_continuecharge_info":{"m_chargeinfo":[{"m_charged_num":10,"misCanGet":[true,false]}],"m_continuecharge_num":2,"m_cur_day":1},"m_continue_charge_begin_time":"c","m_continue_charge_end_time":"d","m_hatch_info":{"m_target_item_id":7011,"m_quantity":2,"m_begin_time":123},"m_search_times":8,"m_GetGoldMask":5,"m_maintain_data":{"m_cards":[{"m_slot":0,"m_card_inst_id":901,"m_remain_second":8,"m_Hp_Init_":400}]},"m_waitmaintain_data":{"m_cards":[{"m_card_inst_id":901,"m_slot_opened":true,"m_idx":2}]} })
    var c: Dictionary = d["m_card_set"]["m_cards"][0]
    c["m_NowHp"] = 400
    c["m_NowDamagedState"] = 2
    c["m_slots"][0] = {"m_slot_idx":1,"m_fabao":{"m_fabao_id":221111001,"m_fabao_inst_id":702,"m_level":1,"m_enchant_level":1,"m_enchant_prop_id1":600,"m_enchant_prop_id2":75,"m_enchant_prop_id3":200}}
    d["m_card_set"]["m_cards"].append({"m_card_id":151102002,"m_card_inst_id":902,"m_level":1,"m_slots":[],"m_NowHp":3000,"m_NowDamagedState":2})
    d["m_total_gold_charged"] = 1200
    d["m_maintain_data"]["m_cards"][0]["m_slot"] = 3
    d["m_waitmaintain_data"]["m_cards"] = [{"m_card_inst_id":902,"m_slot_opened":true,"m_idx":2},{"m_card_inst_id":0,"m_slot_opened":false,"m_idx":0}]
    d["m_task_set"]["m_tasks"] = [{"m_task_id":14,"m_ongoing_step":2},{"m_task_id":5,"m_ongoing_step":3}]
    d["m_activity_set"]["m_activities"].append({"m_activity_id":1,"m_activity_data": "1,2,3,4,1,2,3,4,1,2,3,4,1,2,3,4,1,2,3,4,1,2,3,4,7,5,6"})
    return d
func _initialize() -> void: call_deferred("_run")
func _run() -> void:
    var data: Dictionary = _data()
    var before: Dictionary = data.duplicate(true)
    port = Port.new()
    if not _ok(not port.call("run_once") and not port.call("emit_reset_fixture") and not port.call("emit_disconnect_fixture"),"ENTRY_FENCE"): return
    if not _ok(port.call("prepare_repair_fixture",data) and not port.call("prepare_repair_fixture",data),"PREPARE_ONCE"): return
    var base_bus: RefCounted = port.call("owner_bus","GBaseInfo")
    var master_bus: RefCounted = port.call("owner_bus","GMaster")
    var login_bus: RefCounted = port.call("owner_bus","Model.DBLogin.s_instance")
    var fight_bus: RefCounted = port.call("owner_bus","GFightCounter")
    var task_bus: RefCounted = port.call("owner_bus","GTask")
    var active_bus: RefCounted = port.call("owner_bus","GActive")
    var reset_name: String = "Event_ResetPoint_Enter"
    var disconnect_name: String = "Event_Main_Disconnected"
    var master_foreign: int = int(master_bus.call("add_listener",reset_name,Callable(self,"_event").bind("MASTER_FOREIGN")))
    var fight_foreign: int = int(fight_bus.call("add_listener","Event_FightCounter_Changed",Callable(self,"_event").bind("FIGHT")))
    var task_foreign: int = int(task_bus.call("add_listener","Event_TaskList_Changed",Callable(self,"_event").bind("TASK")))
    var active_foreign: int = int(active_bus.call("add_listener","Event_ActiveList_Changed",Callable(self,"_event").bind("ACTIVE")))
    if not _ok(not is_same(base_bus,master_bus) and master_foreign==1 and not port.call("emit_reset_fixture"),"SEPARATE_OWNER_BUSES"): return
    if not _ok(port.call("run_once"),"INTEGRATED_STARTUP"): return
    var r: Dictionary = port.call("report")
    if not _ok(r["completed"]==Port.ORDER and r["events"].size()==90 and r["search_events"].size()==1 and r["repair_runtime"]["restored"],"STARTUP_91_AND_REPAIR_UNCHANGED"): return
    if not _ok(port.call("owner_report")["live_leases"]==11 and base_bus.call("listener_count",reset_name)==3 and login_bus.call("listener_count",disconnect_name)==3,"ELEVEN_SCOPED_LEASES"): return
    var leases: Array = port.get("_leases")
    if not _ok(leases[0]["token"]==master_foreign and leases[0]["owner"]=="GBaseInfo","INTEGER_TOKEN_COLLISION_FIXTURE"): return
    var pure: RefCounted = port.get("_pure")
    var remaining: RefCounted = port.get("_remaining")
    var counters: Dictionary = pure.get("_models")["SCFightCounter"]
    var wire: Dictionary = port.get("_wire")
    var tasks: Array = wire["m_task_set"]["m_tasks"]
    var detail: Dictionary = wire["m_activity_set"]["m_activities"][1]["m_activity_detail"]
    var original_activity_data: String = wire["m_activity_set"]["m_activities"][1]["m_activity_data"]
    if not _ok(counters["m_counters"][10001][1]==5 and counters["m_resetcounters"][10001][1]==1 and tasks[0]["m_ongoing_step"]==2 and detail["m_leftwater"]==7,"INITIAL_MODEL_STATE"): return
    if not _ok(port.call("emit_reset_fixture"),"BASEINFO_RESET_DISPATCH"): return
    if not _ok(counters["m_counters"][10001][1]==0 and counters["m_resetcounters"][10001][1]==0,"COUNTER_RESET_EXISTING_KEYS"): return
    if not _ok(tasks[0]["m_ongoing_step"]==0 and tasks[1]["m_ongoing_step"]==3 and is_same(tasks,remaining.get("_models")["SCTask"]["m_tasks"]),"LOGIN_TASK_ONLY_SHARED_ALIAS"): return
    if not _ok(detail["m_leftwater"]==8 and wire["m_activity_set"]["m_activities"][1]["m_activity_data"]==original_activity_data,"ACTIVITY_WATER_DETAIL_ONLY"): return
    if not _ok(observed==[["FIGHT",null],["TASK",null],["ACTIVE",1]] and port.call("report")["events"].size()==90,"OWNER_SPECIFIC_EVENTS_NOT_STARTUP_BUS"): return
    if not _ok(port.call("emit_reset_fixture") and detail["m_leftwater"]==9 and observed.size()==6,"REPEATED_RESET_SOURCE_INCREMENT"): return
    if not _ok(port.call("emit_disconnect_fixture") and port.call("owner_report")["callbacks"].size()==9,"DISCONNECT_ROUTES_DEFERRED"): return
    if not _ok(port.call("source_remove_fixture") and not port.call("source_remove_fixture"),"SOURCE_REMOVE_ONCE"): return
    if not _ok(port.call("owner_report")["live_leases"]==3 and base_bus.call("listener_count",reset_name)==3 and login_bus.call("listener_count",disconnect_name)==0,"SOURCE_WRONG_OWNER_LEAVES_THREE"): return
    if not _ok(master_bus.call("listener_count",reset_name)==1 and not port.call("emit_reset_fixture"),"COLLIDING_FOREIGN_TOKEN_NOT_REMOVED"): return
    if not _ok(port.call("close_fixture") and port.call("owner_report")["live_leases"]==0 and base_bus.call("listener_count",reset_name)==0 and master_bus.call("listener_count",reset_name)==1,"CLOSE_CORRECT_OWNER_CLEANUP"): return
    master_bus.call("dispatch_event",reset_name)
    if not _ok(observed[-1]==["MASTER_FOREIGN",null] and fight_bus.call("listener_count","Event_FightCounter_Changed")==1 and task_bus.call("listener_count","Event_TaskList_Changed")==1 and active_bus.call("listener_count","Event_ActiveList_Changed")==1,"FOREIGN_LISTENERS_PRESERVED"): return
    master_bus.call("remove_listener",reset_name,master_foreign)
    fight_bus.call("remove_listener","Event_FightCounter_Changed",fight_foreign)
    task_bus.call("remove_listener","Event_TaskList_Changed",task_foreign)
    active_bus.call("remove_listener","Event_ActiveList_Changed",active_foreign)
    if not _ok(data==before and not port.call("can_activate_master") and port.call("tick_repair").is_empty(),"CALLER_AND_MASTER_FENCE"): return
    port = Port.new()
    var bad: Dictionary = data.duplicate(true)
    bad["m_activity_set"]["m_activities"].pop_back()
    if not _ok(port.call("prepare_repair_fixture",bad) and port.call("run_once") and not port.call("emit_reset_fixture") and port.get("_pure").get("_models")["SCFightCounter"]["m_counters"][10001][1]==5,"MISSING_ACTIVITY_PRECHECK_NO_PARTIAL_RESET"): return
    if not _ok(port.call("close_fixture") and port.call("owner_report")["live_leases"]==0,"NORMAL_CLOSE_WITHOUT_SOURCE_PROBE"): return
    port = Port.new()
    if not _ok(port.call("prepare_repair_fixture",data,1,true) and not port.call("run_once") and port.call("owner_report")["live_leases"]==0 and port.call("close_fixture"),"EARLY_FAILURE_NO_LISTENER_ATTACH"): return
    print("A10I_COMPONENT_EVENT_OWNER_SMOKE_PASS checks="+str(passed)+" routes=11 wrong_owner=3 master_blocked=14")
    quit(0)
