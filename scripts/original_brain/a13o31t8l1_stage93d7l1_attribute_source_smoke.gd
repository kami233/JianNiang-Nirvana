extends SceneTree
const Bridge=preload("res://scripts/original_brain/original_battle_attribute_source_stage93d7l1.gd")
const Power=preload("res://scripts/original_brain/original_formation_power_readonly_stage93d6t5.gd")
var main: Node
var account: RefCounted
var store: RefCounted
var checks: int=0
var finished: bool=false
func _initialize() -> void:
    create_timer(600.0,true,false,true).timeout.connect(func():finish(3));call_deferred("_run")
func finish(code: int) -> void:
    if finished:return
    finished=true
    if is_instance_valid(main):
        if main.get("_a5_ui_account")!=null and not main.call("detach_a5_test_ui"):code=2
        main.queue_free()
    account=null;store=null
    await process_frame
    quit(code)
func ck(ok: bool,tag: String) -> bool:
    if not ok:push_error("93D7L1_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("93D7L1_CHECK_PASS "+tag);return true
func same(a: Variant,b: Variant) -> bool:return store.call("_same",a,b)
func _run() -> void:
    var b: RefCounted=Bridge.new()
    OS.set_environment("JN_O13_T8L1_EXPLICIT_TEST","0")
    if not ck(b.call("open_l1").get("reason")=="READ_SCOPE","DEFAULT_FENCE"):return
    OS.set_environment("JN_O13_T8L1_EXPLICIT_TEST","1")
    OS.set_environment("JN_O13_T5B4C_WRITE","1")
    if not ck(b.call("open_l1").get("reason")=="READ_SCOPE","WRITE_FENCE"):return
    OS.set_environment("JN_O13_T5B4C_WRITE","0")
    var path: String=OS.get_environment("JN_O13_T8L1_CENSUS")
    OS.set_environment("JN_O13_T8L1_CENSUS",path+".missing")
    if not ck(b.call("open_l1").get("reason")=="FIXTURE_HASH","CENSUS_HASH_FENCE"):return
    OS.set_environment("JN_O13_T8L1_CENSUS",path)
    if not ck(b.call("open_l1").get("ok",false),"SOURCE_OPEN"):return
    var scene: Dictionary=b.call("scene_l1",0,0)
    if not ck(scene.get("ok",false) and scene["metadata"]["headimage"]=="152102101" and scene["metadata"]["background"]==1,"SCENE_DISPLAY_METADATA"):return
    if not ck(not scene["enemy_lineup_available"] and scene["enemy_fighters"].is_empty() and scene["report_owner"]==9002020 and not scene["admitted"],"SCENE_NOT_ENEMY_LINEUP"):return
    if not ck(b.call("scene_l1",399,0).get("reason")=="SCENE_CONFIG","UNKNOWN_SCENE_FENCE"):return
    var archived: Dictionary=b.call("archived_l1")
    if not ck(archived.get("ok",false) and archived["enemy_fighters"].size()==3 and archived["enemy_fighters"][0]["m_pos"]==7 and archived["enemy_fighters"][0]["m_hp"]==7280,"ARCHIVED_ENEMY_REPORT"):return
    if not ck(not archived["scene_bound"] and not archived["request_bound"] and not archived["trusted_identity"] and not archived["admitted"],"ARCHIVE_NOT_TARGET"):return
    main=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame;await process_frame
    var base: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not ck(main.call("bind_a5_test_ui",base,{}),"EXISTING_ACCOUNT_BIND"):return
    account=main.get("_a5_ui_account") as RefCounted;store=account.get("_store") as RefCounted
    var h: Dictionary=account.call("account_view");var token: String=str(h.get("token",""))
    if not ck(int(h.get("generation",0))==286 and not h.get("real_player_bound",true) and store.call("b4c_anchor_ok") and not store.call("b4c_write_scope"),"V286_HEAD"):return
    var r: Dictionary=b.call("read_l1",account,286,token,0)
    if not ck(r.get("ok",false),"EXISTING_MODIFIER_READER"):return
    if not ck(same(b.call("ids_l1",r["main_slots"]),[902,null,904,null,null,null]),"MAIN_SPARSE_POSITIONS"):return
    if not ck(same(b.call("ids_l1",r["support_slots"]),[935,null,null,null,null,null]),"SUPPORT_SEPARATE"):return
    var rows: Array=[r["main_slots"][0],r["main_slots"][2],r["support_slots"][0]]
    var attr_ok: bool=true;var mod_ok: bool=true;var power_ok: bool=true;var hp_ok: bool=true
    for row in rows:
        var iid: int=int(row["instance_id"]);var a: Dictionary=row["attributes"]
        attr_ok=attr_ok and a.get("ok",false) and same(a,account.call("ui_attributes",iid)) and a["hp"]>0 and a["att"]>=0 and a["def"]>=0
        mod_ok=mod_ok and row["modifier_source"].has("talents") and row["modifier_source"].has("damage_relations") and row["modifier_source"].has("equipment_matches") and row["gear_source"].is_empty()
        var score: Dictionary=Power.new().call("calculate",row,286,token,iid,8 if iid==935 else 0)
        power_ok=power_ok and score.get("ok",false) and same(score["gear"],row["gear_score_terms"])
        hp_ok=hp_ok and row["stored_hp"]==row["packet"]["m_NowHp"] and row["stored_max_hp"]==row["packet"]["m_NowMaxHp"]
    if not ck(attr_ok,"ACCOUNT_ATTRIBUTE_PARITY"):return
    if not ck(hp_ok,"STORED_HP_NOT_RECALCULATED"):return
    if not ck(mod_ok,"TALENT_RELATION_GEAR_CHANNELS"):return
    if not ck(power_ok,"SCORE_TERMS_NOT_DAMAGE"):return
    var support: Dictionary=rows[2]["attributes"]
    var s_ok: bool=true
    for i in [0,1]:
        var s: Dictionary=rows[i]["attributes"]["support"]
        s_ok=s_ok and is_equal_approx(float(s["att"]),float(support["att"])*0.1) and is_equal_approx(float(s["def"]),float(support["def"])*0.15) and s["hp"]==0
    if not ck(s_ok,"SOURCE_SUPPORT_RATIOS"):return
    if not ck(r["reserve_gear"].size()==3 and rows[0]["gear_source"].is_empty() and rows[1]["gear_source"].is_empty(),"RESERVE_GEAR_NOT_FIGHTER"):return
    if not ck(r["damage_formula_status"]=="SERVER_FORMULA_UNAVAILABLE" and r["effective_power_status"]=="UNRESOLVED" and not r["combat_authorized"] and not r["admitted"] and not r["published"] and not r["real_transport"] and r["event_intents"].is_empty(),"NO_SERVER_FORMULA_INVENTED"):return
    if not ck(b.call("read_l1",account,287,token,0).get("reason")=="ANCHOR" and b.call("read_l1",account,286,"bad",0).get("reason")=="ANCHOR","STALE_ANCHOR_FENCE"):return
    if not ck(b.call("read_l1",account,286,token,8).get("reason")=="FORM_SCOPE","SUPPORT_NOT_MAIN_FORM"):return
    var expected: Dictionary=r.duplicate(true);r["main_slots"][0]["attributes"]["hp"]=0;r["support_slots"][0]["instance_id"]=0
    r=b.call("read_l1",account,286,token,0)
    if not ck(same(expected,r),"DETACHED_REOPEN"):return
    if not ck(same(h,account.call("account_view")),"ACCOUNT_UNCHANGED"):return
    var w: Dictionary={"attributes":r,"scene":scene,"archived":archived}
    var f: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8L1_WITNESS"),FileAccess.WRITE)
    if f!=null:f.store_string(JSON.stringify(w,"",true,true));f.close()
    if not ck(f!=null,"WITNESS"):return
    if not ck(main.call("detach_a5_test_ui"),"ACCOUNT_RELEASE"):return
    account=null;store=null
    print("93D7L1_PASS checks="+str(checks));finish(0)
