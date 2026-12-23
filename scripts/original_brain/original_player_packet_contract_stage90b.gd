extends "res://scripts/original_brain/original_player_bootstrap_origin_stage90a.gd"
# Decoded Variant objects only, not a binary decoder or real account authority.
const PACKET_SCHEMA = {"m_server_guide_step":"UCHAR","m_client_guide_step":"UCHAR","m_client_guide_data":"STRING","m_disable_say":"BOOL","m_name":"STRING","m_icon":"UINT","m_camp":"UCHAR","m_card_id_creation":"UINT","m_level":"USHORT","m_exp":"UINT","m_activity":"UINT","m_money":"UINT","m_gold":"UINT","m_energy":"UCHAR","m_speed":"USHORT","m_prestige":"UCHAR","m_priesthood":"UCHAR","m_exploit":"UINT","m_reputation":"UINT","m_total_gold_charged":"UINT","m_first_time_charge":"BOOL","m_rp":"USHORT","m_ongoing_copy_map_id":"USHORT","m_ongoing_fight_idx":"UCHAR","m_level2_ongoing_copy_map_id":"USHORT","m_level2_ongoing_fight_idx":"UCHAR","m_num_card_slots":"USHORT","m_num_fabao_slots":"USHORT","m_buy_card_slot_times":"UCHAR","m_buy_fabao_slot_times":"UCHAR","m_energy_restore_seconds_left":"UINT","m_energy_buy_times":"UCHAR","m_copy_map_reset_times":"UCHAR","m_copy_map_reset_cost":"USHORT","m_camp_war_pve_points":"UCHAR","m_camp_war_pvp_points":"UCHAR","m_camp_war_pve_restore_seconds_left":"UINT","m_camp_war_pvp_restore_seconds_left":"UINT","m_continue_login_days":"UCHAR","m_level3_roll_burst_left":"UCHAR","m_level2_roll_card_cd":"UINT","m_level3_roll_card_cd":"UINT","m_first_time_level2_roll_card":"BOOL","m_first_time_level3_roll_card":"BOOL","m_order_num":"STRING","m_month_card_used":"BOOL","m_month_card_times_left":"UCHAR","m_priesthood_rewards_received":"BOOL","m_energy_sent_times":"UCHAR","m_energy_recv_times":"UCHAR","m_jing_ji_times":"UCHAR","m_dynamic_shop_queried":"BOOL","m_free_dynamic_shop_refresh_times":"UCHAR","m_dynamic_shop_refresh_times":"UCHAR","m_sign_in_step":"UCHAR","m_signed_in":"BOOL","m_batch_fight_times":"USHORT","m_money_buy_times":"UCHAR","m_money_buy_cost":"USHORT","m_has_daily_or_weekly_rewards":"BOOL","m_timed_shop_seconds_left":"UINT","m_ju_bao_pen_seconds_left":"UINT","m_ju_bao_pen_step":"UCHAR","m_energy_taken":"BOOL","m_charge_ranking_list_seconds_left":"UINT","m_card_set":{"m_cards":[{"m_card_inst_id":"UINT","m_card_id":"UINT","m_level":"UCHAR","m_bt_level":"UCHAR","m_exp":"UINT","m_protected":"BOOL","m_NowHp":"UINT","m_NowDamagedState":"UINT","m_NowMaxHp":"UINT","m_slots":[{"m_slot_idx":"UCHAR","m_fabao":{"m_fabao_inst_id":"UINT","m_fabao_id":"UINT","m_level":"UCHAR","m_enchant_exp":"UINT","m_enchant_level":"UCHAR","m_enchant_prop_id1":"USHORT","m_enchant_prop_id2":"USHORT","m_enchant_prop_id3":"USHORT"}}]}]},"m_fabao_set":{"m_fabaos":[{"m_fabao_inst_id":"UINT","m_fabao_id":"UINT","m_level":"UCHAR","m_enchant_exp":"UINT","m_enchant_level":"UCHAR","m_enchant_prop_id1":"USHORT","m_enchant_prop_id2":"USHORT","m_enchant_prop_id3":"USHORT"}]},"m_form_set":{"m_forms":[{"m_form_idx":"UCHAR","m_slots":[{"m_pos":"UCHAR","m_card_inst_id":"UINT"}]}]},"m_fight_counter_set":{"m_fight_counters":[{"m_scene_id":"SHORT","m_fight_idx":"UCHAR","m_fight_times":"UCHAR","m_reset_times":"UCHAR"}]},"m_other_item_set":{"m_items":[{"m_item_id":"UINT","m_quantity":"UINT"}]},"m_offline_item_set":{"m_items":[{"m_item_id":"UINT","m_quantity":"UINT"}]},"m_task_set":{"m_tasks":[{"m_task_id":"UCHAR","m_ongoing_step":"UCHAR"}]},"m_first_card_id":"UINT","m_card_book":["UCHAR"],"m_first_fabao_id":"UINT","m_fabao_book":["UCHAR"],"m_mail_box":{"m_mails":[{"m_msg_id":"STRING","m_sender_id":"UINT","m_sender_icon":"UINT","m_quantity":"UINT","m_content":"STRING","m_send_time":"STRING","m_read_time":"STRING","m_taken":"BOOL","m_item_list":"STRING"}]},"m_copy_map_stars":["UCHAR"],"m_copy_map_rewards_taken_flags":["UCHAR"],"m_level2_copy_map_stars":["UCHAR"],"m_level2_copy_map_rewards_taken_flags":["UCHAR"],"m_recipe_set":{"m_recipe_ids":["UINT"]},"m_activity_set":{"m_activities":[{"m_activity_id":"UINT","m_activity_data":"STRING"}]},"m_vip_gift_taken_set":{"m_gift_ids":["UINT"]},"m_maintain_data":{"m_cards":[{"m_card_inst_id":"UINT","m_remain_second":"UINT","m_Hp_Init_":"UINT","m_slot":"UCHAR"}]},"m_waitmaintain_data":{"m_cards":[{"m_card_inst_id":"UINT","m_slot_opened":"BOOL","m_idx":"UCHAR"}]},"m_cardbook_damagestatus":["UCHAR"],"m_search_times":"UINT","m_search_times_restore_left":"UINT","m_reset_search_times":"UINT","m_GetGoldMask":"UINT","m_rob_times":"UINT","m_rob_times_restore_left":"UINT","m_continuecharge_num":"UINT","m_continuecharge_info":{"m_continuecharge_num":"UINT","m_chargeinfo":[{"m_charged_num":"UINT","misCanGet":["BOOL"]}],"m_cur_day":"UINT"},"m_get_vip_card":"BOOL","m_is_get_today_gold":"BOOL","m_continue_charge_begin_time":"STRING","m_continue_charge_end_time":"STRING","m_explition_rob_times":"UINT","m_next_explition_card_type":"STRING","m_MyExplitionInfo":{"m_info":[{"m_explition_left_time":"UINT","m_robed_times":"UINT","m_card_type":"STRING","m_form_idx":"UINT","m_fight_cap":"UINT","m_target_cards":[{"m_pos":"UCHAR","m_inst_id":"UINT","m_id":"UINT","m_level":"UCHAR","m_bt_level":"UCHAR","m_target_fabaos":[{"m_pos":"UCHAR","m_id":"UINT","m_level":"UCHAR","m_enchant_level":"UCHAR","m_enchant_prop_id1":"USHORT","m_enchant_prop_id2":"USHORT","m_enchant_prop_id3":"USHORT"}]}],"m_add_gold":"UINT","m_add_money":"UINT","m_add_yuanzhengbi":"UINT","m_sea_id":"UINT"}]},"m_yuanzhengbi":"UINT","m_country_fight_times":"UINT","m_country_fight_map_stars":{"m_country_map_stars":[{"m_scene_id":"UINT","m_country_one_map_stars":["UCHAR"]}]},"m_trade_infos":{"m_trade_info":[{"m_trade_id":"UINT","m_info":[{"m_idx":"UINT","m_times":"UINT"}]}]},"m_MyId":"UINT","m_hatch_info":{"m_target_item_id":"UINT","m_quantity":"USHORT","m_begin_time":"UINT"},"m_icon_list":["UINT"],"m_christmas_begin_time":"STRING","m_christmas_end_time":"STRING","m_christmas_mask":["UINT"]}
const RefGraph = preload("res://scripts/original_brain/original_canonical_reference_graph_stage89b.gd")
const Shared = preload("res://scripts/original_brain/original_canonical_shared_resource_stage89c.gd")
const NUM_RANGES = {"UCHAR":[0,255],"USHORT":[0,65535],"UINT":[0,4294967295],"SHORT":[-32768,32767]}
const NODE_LIMIT = 500000 # local validation resource ceiling, not original network limit
var _packet_test_id: int=0
var _candidate: Dictionary={}
var _last_packet_error: String=""
func _packet_denied(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason,"real_player_bound":false,"migration_authorized":false,"master_blocked":14}
func _shape_reason(spec: Variant, v: Variant, path: String, budget: Array) -> String:
    budget[0]-=1
    if budget[0]<0: return "LOCAL_NODE_BUDGET:"+path
    if spec is Dictionary:
        if not v is Dictionary: return "OBJECT_REQUIRED:"+path
        for key in spec:
            if not v.has(key): return "MISSING:"+path+"."+key
            var error: String=_shape_reason(spec[key],v[key],path+"."+key,budget)
            if not error.is_empty(): return error
        if v.size()!=spec.size(): return "EXTRA_FIELD:"+path
    elif spec is Array:
        if not v is Array: return "ARRAY_REQUIRED:"+path
        if v.size()>65535: return "ARRAY_USHORT_LENGTH:"+path
        for i in v.size():
            var error: String=_shape_reason(spec[0],v[i],path+"["+str(i)+"]",budget)
            if not error.is_empty(): return error
    elif spec=="BOOL":
        if typeof(v)!=TYPE_BOOL: return "BOOL_REQUIRED:"+path
    elif spec=="STRING":
        if typeof(v)!=TYPE_STRING: return "STRING_REQUIRED:"+path
    elif NUM_RANGES.has(spec):
        if typeof(v)!=TYPE_INT: return "INTEGER_REQUIRED:"+path
        var bounds: Array=NUM_RANGES[spec]
        if v<bounds[0] or v>bounds[1]: return "INTEGER_RANGE:"+path
    else: return "UNKNOWN_SCHEMA:"+path
    return ""
func validate_shape(body: Variant) -> Dictionary:
    var error: String=_shape_reason(PACKET_SCHEMA,body,"$",[NODE_LIMIT])
    if not error.is_empty(): return _packet_denied(error)
    return {"ok":true,"scope":"DECODED_SHAPE_ONLY","authority_verified":false,"real_player_bound":false,"migration_authorized":false,"master_blocked":14}
func validate_candidate(body: Variant, expected_id: int) -> Dictionary:
    var shape: Dictionary=validate_shape(body)
    if not shape["ok"]: return shape
    if expected_id<=0 or body["m_MyId"]!=expected_id: return _packet_denied("SYNTHETIC_PLAYER_ID_MISMATCH")
    var cards: Array=body["m_card_set"]["m_cards"]
    var bag: Array=body["m_fabao_set"]["m_fabaos"]
    var forms: Array=body["m_form_set"]["m_forms"]
    var graph: Dictionary=RefGraph.new().call("build_subset",cards,bag,forms)
    if not graph.get("ok",false): return _packet_denied("LOCAL_GRAPH:"+str(graph.get("reason")))
    var shared: RefCounted=Shared.new()
    var defs: Dictionary=shared.call("definitions")
    if defs.is_empty(): return _packet_denied("ITEM_CONFIG_UNAVAILABLE")
    var items: Dictionary={}
    var chips: Dictionary={}
    var seen: Dictionary={}
    for row in body["m_other_item_set"]["m_items"]:
        var key: String=str(row["m_item_id"])
        var domain: String=shared.call("stack_domain",defs,key)
        if domain.is_empty(): return _packet_denied("LOCAL_UNKNOWN_ITEM:"+key)
        if seen.has(key): return _packet_denied("LOCAL_DUPLICATE_ITEM:"+key)
        seen[key]=true
        if domain=="chips": chips[key]=row["m_quantity"]
        else: items[key]=row["m_quantity"]
    var caps: Dictionary={"m_num_card_slots":body["m_num_card_slots"],"m_num_fabao_slots":body["m_num_fabao_slots"]}
    var capacity: Dictionary=shared.call("capacity_view",cards,bag,forms,caps)
    if not capacity.get("ok",false): return _packet_denied("LOCAL_CAPACITY:"+str(capacity.get("reason")))
    # Capacity observations do not delete excess records. No book or HP recalculation.
    return {"ok":true,"scope":"SYNTHETIC_DECODED_PACKET_AND_LOCAL_REFERENCE_PREFLIGHT","packet":body.duplicate(true),"graph":graph,"items":items,"chips":chips,"capacity":capacity,"authority_verified":false,"real_player_bound":false,"migration_authorized":false,"master_blocked":14,"remaining_semantics":["recipe_permissions","book_offsets_and_bits","mail_attachment_strings","activity_data_strings","repair_and_wait_references","battle_progress","expedition_snapshots","icon_and_trade_config","local_initialization_policy"]}
func begin_packet_test(session: String, expected_id: int) -> bool:
    if OS.get_environment("JN_O10B_EXPLICIT_TEST")!="1" or expected_id<=0 or expected_id>4294967295: return false
    if not super.begin("SYNTHETIC_TRANSCRIPT",session): return false
    _packet_test_id=expected_id
    _last_packet_error=""
    return true
func accept(session: String,ticket: int,request: int,dest: int,code: int,body: Variant) -> bool:
    if _packet_test_id==0 or OS.get_environment("JN_O10B_EXPLICIT_TEST")!="1": return false
    if _pending.is_empty() or session!=_session or ticket!=_pending["ticket"] or request!=_pending["request"] or dest!=_pending["dest"]: return false
    if _phase=="PLAYER" and code==9002001:
        var result: Dictionary=validate_candidate(body,_packet_test_id)
        if not result.get("ok",false):
            _last_packet_error=str(result.get("reason"))
            return false
        if not super.accept(session,ticket,request,dest,code,body): return false
        _candidate=result
        _last_packet_error=""
        return true
    return super.accept(session,ticket,request,dest,code,body)
func candidate_report() -> Dictionary:
    return {"candidate":_candidate.duplicate(true),"last_error":_last_packet_error,"authority_verified":false,"real_player_bound":false,"migration_authorized":false,"master_blocked":14}
func reset_bootstrap_session() -> void:
    super.reset_bootstrap_session()
    _packet_test_id=0
    _candidate.clear()
    _last_packet_error=""
