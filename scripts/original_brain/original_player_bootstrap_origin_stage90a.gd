extends RefCounted
# Isolated protocol transcript only. No transport, no credentials, no asset writes.
const PHASES = {"LOGIN":[901,0,9000001],"BIND":[1000,109,9001001],"CREATE":[1001,109,1],"ENTER":[1002,109,1],"PLAYER":[1050,122,9002001]}
const TOP_FIELDS = ["m_server_guide_step", "m_client_guide_step", "m_client_guide_data", "m_disable_say", "m_name", "m_icon", "m_camp", "m_card_id_creation", "m_level", "m_exp", "m_activity", "m_money", "m_gold", "m_energy", "m_speed", "m_prestige", "m_priesthood", "m_exploit", "m_reputation", "m_total_gold_charged", "m_first_time_charge", "m_rp", "m_ongoing_copy_map_id", "m_ongoing_fight_idx", "m_level2_ongoing_copy_map_id", "m_level2_ongoing_fight_idx", "m_num_card_slots", "m_num_fabao_slots", "m_buy_card_slot_times", "m_buy_fabao_slot_times", "m_energy_restore_seconds_left", "m_energy_buy_times", "m_copy_map_reset_times", "m_copy_map_reset_cost", "m_camp_war_pve_points", "m_camp_war_pvp_points", "m_camp_war_pve_restore_seconds_left", "m_camp_war_pvp_restore_seconds_left", "m_continue_login_days", "m_level3_roll_burst_left", "m_level2_roll_card_cd", "m_level3_roll_card_cd", "m_first_time_level2_roll_card", "m_first_time_level3_roll_card", "m_order_num", "m_month_card_used", "m_month_card_times_left", "m_priesthood_rewards_received", "m_energy_sent_times", "m_energy_recv_times", "m_jing_ji_times", "m_dynamic_shop_queried", "m_free_dynamic_shop_refresh_times", "m_dynamic_shop_refresh_times", "m_sign_in_step", "m_signed_in", "m_batch_fight_times", "m_money_buy_times", "m_money_buy_cost", "m_has_daily_or_weekly_rewards", "m_timed_shop_seconds_left", "m_ju_bao_pen_seconds_left", "m_ju_bao_pen_step", "m_energy_taken", "m_charge_ranking_list_seconds_left", "m_card_set", "m_fabao_set", "m_form_set", "m_fight_counter_set", "m_other_item_set", "m_offline_item_set", "m_task_set", "m_first_card_id", "m_card_book", "m_first_fabao_id", "m_fabao_book", "m_mail_box", "m_copy_map_stars", "m_copy_map_rewards_taken_flags", "m_level2_copy_map_stars", "m_level2_copy_map_rewards_taken_flags", "m_recipe_set", "m_activity_set", "m_vip_gift_taken_set", "m_maintain_data", "m_waitmaintain_data", "m_cardbook_damagestatus", "m_search_times", "m_search_times_restore_left", "m_reset_search_times", "m_GetGoldMask", "m_rob_times", "m_rob_times_restore_left", "m_continuecharge_num", "m_continuecharge_info", "m_get_vip_card", "m_is_get_today_gold", "m_continue_charge_begin_time", "m_continue_charge_end_time", "m_explition_rob_times", "m_next_explition_card_type", "m_MyExplitionInfo", "m_yuanzhengbi", "m_country_fight_times", "m_country_fight_map_stars", "m_trade_infos", "m_MyId", "m_hatch_info", "m_icon_list", "m_christmas_begin_time", "m_christmas_end_time", "m_christmas_mask"]
var _phase: String = "IDLE"
var _session: String = ""
var _serial: int = 0
var _pending: Dictionary = {}
var _need_create: Variant = null
var _missing: Array = []
var _observed: bool = false
var _used_sessions: Array[String] = []
func report() -> Dictionary:
    return {"phase":_phase,"pending":_pending.duplicate(true),"need_create":_need_create,"missing_fields":_missing.duplicate(),"packet_observed":_observed,"account_balance":null,"player_state":null,"packet_validated":false,"authority_verified":false,"real_player_bound":false,"migration_authorized":false,"master_blocked":14}
func begin(origin: String, session: String) -> bool:
    if OS.get_environment("JN_O10A_EXPLICIT_TEST")!="1" or origin!="SYNTHETIC_TRANSCRIPT" or _phase!="IDLE" or not session.begins_with("O10A_TEST_") or session.length()>96 or _used_sessions.has(session):
        return false
    _session=session
    _used_sessions.append(session)
    _phase="LOGIN"
    return true
func issue() -> Dictionary:
    if not PHASES.has(_phase) or not _pending.is_empty(): return {}
    _serial+=1
    var spec: Array=PHASES[_phase]
    _pending={"session":_session,"ticket":_serial,"request":spec[0],"dest":spec[1]}
    return _pending.duplicate(true)
func _uint(v: Variant, maximum: int) -> bool:
    return typeof(v)==TYPE_INT and v>=0 and v<=maximum
func _login_shape(body: Variant) -> bool:
    if not body is Dictionary or body.size()!=1 or not body.get("m_login_ok") is Dictionary: return false
    var row: Dictionary=body["m_login_ok"]
    if row.size()!=4 or not row.get("m_login_str") is String or not row.get("m_ip") is String or not _uint(row.get("m_port"),65535) or not row.get("m_extra_datas") is Array: return false
    for item in row["m_extra_datas"]:
        if not item is String: return false
    return true
func accept(session: String,ticket: int,request: int,dest: int,code: int,body: Variant) -> bool:
    if _pending.is_empty() or session!=_session or ticket!=_pending["ticket"] or request!=_pending["request"] or dest!=_pending["dest"]: return false
    if code==2 or (_phase=="CREATE" and code in [9001000,9001002,9001003]):
        if body!=null: return false
        _pending.clear()
        _phase="FAILED"
        return true
    if code!=PHASES[_phase][2]: return false
    match _phase:
        "LOGIN":
            if not _login_shape(body): return false
            _phase="BIND"
        "BIND":
            if not body is Dictionary or body.size()!=1 or typeof(body.get("m_need_create_player"))!=TYPE_BOOL: return false
            _need_create=body["m_need_create_player"]
            _phase="CREATE" if _need_create else "ENTER"
        "CREATE":
            if body!=null: return false
            _phase="ENTER"
        "ENTER":
            if body!=null: return false
            _phase="PLAYER"
        "PLAYER":
            if not body is Dictionary or not _uint(body.get("m_MyId"),4294967295) or body["m_MyId"]==0: return false
            _missing.clear()
            for key in TOP_FIELDS:
                if not body.has(key) or body[key]==null: _missing.append(key)
            _observed=true
            _phase="PACKET_OBSERVED_UNVALIDATED"
        _:
            return false
    _pending.clear()
    return true
func reset_bootstrap_session() -> void:
    _phase="IDLE"
    _session=""
    _pending.clear()
    _need_create=null
    _missing.clear()
    _observed=false
