extends Control
# G01: one GM-only formal Main.tscn entry -> auto dispatch -> read-only result -> original close.
# Never intercept ordinary play, never call SCFight.Settling or mutate accounts.
var host: Control
var phase_g01: String="DISABLED"
var last_fault_g01: String=""
var completed_g01: int=0
var page_g01: Control
var _source_fingerprint_g01: String=""
var _r1_pacing: bool=false
var _r1_started_ms: int=0
var _r1_wall_ms: int=0
const KNOWN_WRITE_FLAGS=["JN_O13_T8F_WRITE","JN_O13_T8K4_WRITE"]

func gate_g01() -> bool:
    if OS.get_environment("JN_G01_GM_EXPLICIT")!="1" and OS.get_environment("JN_R10C_BATTLE_DEMO")!="1": return false
    for key in KNOWN_WRITE_FLAGS:
        if OS.get_environment(key)!="0": return false
    if OS.get_environment("JN_O13_T7D3_EXPLICIT_TEST")!="1": return false
    if OS.get_environment("JN_O13_T8L7E2I_EXPLICIT_TEST")!="1": return false
    if host==null or not is_instance_valid(host): return false
    if host.get("_a5_ui_account")!=null and OS.get_environment("JN_MAINLINE_R4_GM")!="1": return false
    return true

func install_g01(main: Control) -> bool:
    host=main
    if not gate_g01():
        phase_g01="DISABLED";return false
    phase_g01="READY"
    var tag:=Label.new()
    tag.name="G01SafetyLabel"
    tag.text="GM战斗演练（无结算）：点击下方副本入口"
    tag.position=Vector2(175,134)
    tag.size=Vector2(455,26)
    tag.add_theme_font_size_override("font_size",15)
    tag.modulate=Color(1.0,0.8,0.4,1.0)
    tag.mouse_filter=Control.MOUSE_FILTER_IGNORE
    tag.visible = OS.get_environment("JN_MAINLINE_R4_GM")!="1"
    add_child(tag)
    z_index=480
    return true

func _r1_restore_speed() -> void:
    if _r1_pacing:
        Engine.time_scale=1.0
        _r1_pacing=false
        print("MAINLINE_R1_PACE_RESTORED")

func _exit_tree() -> void:
    _r1_restore_speed()

func fail_g01(message: String) -> void:
    _r1_restore_speed()
    last_fault_g01=message
    phase_g01="FAILED"
    print("G01_FAIL ",message)
    if is_instance_valid(page_g01) and is_instance_valid(host):
        host.call_deferred("_close_native_page")

func load_g01(key: String) -> Variant:
    var file: String=OS.get_environment(key)
    if file.is_empty() or not FileAccess.file_exists(file):return null
    return JSON.parse_string(FileAccess.get_file_as_string(file))

func launch_g01() -> bool:
    if phase_g01!="READY" or not gate_g01(): return false
    if is_instance_valid(host.get("native_page_layer")) or is_instance_valid(host.get("profile_popup")): return false
    phase_g01="OPENING"
    call_deferred("_run_g01")
    return true

func _run_g01() -> void:
    if not gate_g01():fail_g01("GATE_REVOKED");return
    var data: Variant=load_g01("JN_G01_REFERENCE")
    var art: Variant=load_g01("JN_G01_ART")
    var composition: Variant=load_g01("JN_G01_COMP")
    var docs: Variant=load_g01("JN_G01_DOCS")
    if not data is Dictionary or not art is Dictionary or not composition is Dictionary or not docs is Dictionary:
        fail_g01("FIXTURE_NOT_DICTIONARY");return
    if not data.has("cases") or not data.has("config") or not data.has("visuals") or not docs.has("documents"):
        fail_g01("FIXTURE_SCHEMA");return
    var found: Dictionary={}
    for row in data["cases"]:
        if row is Dictionary and row.get("name","")=="PVC_win":found=row;break
    if found.is_empty():fail_g01("PVC_PROVENANCE");return
    var report: Dictionary=found["report"].duplicate(true)
    var config: Dictionary=data["config"].duplicate(true)
    config["Fabaos"]["223341101"]=3
    var visuals: Dictionary=data["visuals"].duplicate(true)
    if not host.call("_open_t7d3_report_preview",report,config,visuals,"PVC"):
        fail_g01("OPEN_RESULT_OWNER");return
    page_g01=host.get("native_page_layer") as Control
    if not is_instance_valid(page_g01) or host.get("_fight_result_owner_k7")!=page_g01 or (host.get("_a5_ui_account")!=null and OS.get_environment("JN_MAINLINE_R4_GM")!="1"):
        fail_g01("PAGE_OWNER");return
    if not (page_g01.call("configure_order_f1") and page_g01.call("configure_buff_g") and page_g01.call("configure_float_d") and page_g01.call("configure_art_f2") and page_g01.call("configure_drop_d2")):
        fail_g01("CONFIG_CHAIN");return
    if not page_g01.call("start_dispatch_i",art,composition,docs["documents"]):
        fail_g01("START_DISPATCH");return
    # The previous headless playback gate did not check human-viewable pace.
    # Explicit preview only; do not modify default game or any shared ledger.
    if OS.get_environment("JN_MAINLINE_R1_EXPLICIT")=="1":
        if not is_equal_approx(Engine.time_scale,1.0):
            fail_g01("FOREIGN_TIME_SCALE");return
        Engine.time_scale=0.5
        _r1_pacing=true
        _r1_started_ms=Time.get_ticks_msec()
        page_g01.tree_exiting.connect(_r1_restore_speed,CONNECT_ONE_SHOT)
        print("MAINLINE_R1_PLAYBACK_PACE factor=0.5 preview_only=true")
    phase_g01="PLAYING"
    var result: Dictionary={}
    for i in range(18000):
        await get_tree().process_frame
        if not gate_g01():fail_g01("GATE_REVOKED_LIVE");return
        if not is_instance_valid(page_g01):fail_g01("PAGE_DETACHED");return
        result=page_g01.call("dispatch_report_i")
        if result.get("done",false) or str(result.get("fault","")).length()>0:break
    if _r1_pacing:
        _r1_wall_ms=Time.get_ticks_msec()-_r1_started_ms
        _r1_restore_speed()
        print("MAINLINE_R1_PLAYBACK_ELAPSED_MS ",_r1_wall_ms)
    if not result.get("done",false) or not str(result.get("fault","")).is_empty():
        fail_g01("DISPATCH_"+str(result.get("fault","TIMEOUT")));return
    if page_g01.call("snapshot").get("phase","")!="PLAYBACK_COMPLETE" or result.get("settlement_authorized",true):
        fail_g01("COMPLETE_FENCE");return
    if not page_g01.call("tick_drop_d2",1.2):fail_g01("DROP_TAIL");return
    var ctx: Dictionary={"leader_icon":"151102002","leader_state":2,"sceneid":1}
    if not page_g01.call("open_result_d3",ctx):
        fail_g01("RESULT_PANEL");return
    if not page_g01.call("tick_result_d3",1.2):fail_g01("RESULT_ANIMATION");return
    var view: Dictionary=page_g01.call("result_report_d3")
    if not view.get("ready",false) or view.get("settlement_authorized",true) or int(view.get("stars",-1))!=3:
        fail_g01("RESULT_VIEW");return
    var back_btn: BaseButton=page_g01.get_node_or_null("UIResult/idBack") as BaseButton
    if back_btn==null:
        fail_g01("CLOSE_BUTTON");return
    if OS.get_environment("JN_MAINLINE_R4_GM")=="1":
        back_btn.disabled=false
        back_btn.pressed.connect(func():
            if is_instance_valid(host):
                host.call_deferred("_close_native_page")
            page_g01=null
            phase_g01="READY"
        ,CONNECT_ONE_SHOT)
    completed_g01+=1
    phase_g01="RESULT"
    _source_fingerprint_g01=str(result.get("checkpoints",[]).size())+"/"+str(view.get("title",""))
    print("G01_VISIBLE_RESULT_PASS checkpoints=",result.get("checkpoints",[]).size()," stars=",view.get("stars",0)," settlement=false")

func receipt_g01() -> Dictionary:
    return {"phase":phase_g01,"fault":last_fault_g01,"completed":completed_g01,"page_live":is_instance_valid(page_g01),"fingerprint":_source_fingerprint_g01,"r1_pace_active":_r1_pacing,"r1_elapsed_ms":_r1_wall_ms,"settlement_authorized":false,"production_entry_admitted":false}
