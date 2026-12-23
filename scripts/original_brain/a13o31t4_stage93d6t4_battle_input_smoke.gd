extends SceneTree
const InputReader=preload("res://scripts/original_brain/original_battle_input_readonly_stage93d6t4.gd")
const BattleView=preload("res://scripts/original_brain/original_a7e_formbattle_readonly_stage91a7e.gd")
var main: Node
var account: RefCounted
var store: RefCounted
var view: Control
var count: int=0
var done: bool=false
var mode: String
func _initialize() -> void:
    create_timer(150.0,true,false,true).timeout.connect(func():
        if not done: finish(3))
    call_deferred("_run")
func finish(code: int) -> void:
    if done: return
    done=true
    if is_instance_valid(view):
        if view.get_parent()!=null: view.get_parent().remove_child(view)
        view.queue_free()
    if is_instance_valid(main):
        main.call("_close_native_page")
        if main.get("_a5_ui_account")!=null and not main.call("detach_a5_test_ui"): code=2
        main.queue_free()
    quit(code)
func check(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("93D6T4_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6T4_CHECK_PASS "+tag);return true
func same(a: Variant,b: Variant) -> bool: return store.call("_same",a,b)
func ids(rows: Array) -> Array:
    var out: Array=[]
    for r in rows: out.append(int(r["instance_id"]) if r is Dictionary else 0)
    return out
func label_values() -> Array:
    var out: Array=[]
    for n in ["idValueHp","idValueAtt","idValueDef"]:
        var l: Label=view.find_child(n,true,false) as Label
        out.append(l.text if l!=null else "MISSING")
    return out
func expected_labels(a: Dictionary) -> Array:
    return ["血量："+str(a["hp"]),"攻击："+str(a["att"]),"防御："+str(a["def"])]
func selected_matches(row: Dictionary) -> bool:
    var report: Dictionary=view.call("report")
    var labels: Array=label_values()
    var cards: Array=view.get("_cards")
    var selected: int=int(view.get("_selected"))
    print("93D6T4_VIEW "+JSON.stringify({"iid":row["instance_id"],"actual":labels,"expected":expected_labels(row["attributes"]),"report":report}))
    return selected>=0 and selected<cards.size() and int(report.get("selected",0))==int(row["instance_id"]) and same(cards[selected]["stats"],row["attributes"]) and labels==expected_labels(row["attributes"]) and report.get("missing",[]).is_empty() and not report.get("gameplay_authorized",true) and not report.get("option_persisted",true)
func _run() -> void:
    mode=OS.get_environment("JN_O13_STAGE93D6T4_MODE")
    if not check(mode in ["BASE","GROWN"],"MODE"): return
    main=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame;await process_frame
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND"): return
    account=main.get("_a5_ui_account") as RefCounted;store=account.get("_store") as RefCounted
    var h: Dictionary=account.call("account_view")
    var gen: int=205 if mode=="BASE" else 212
    var token: String=str(h.get("token",""))
    if not check(int(h.get("generation",0))==gen and token.length()==64 and store.call("support93_t3_scope") and not account.call("support93_ui_scope"),"HEAD"): return
    if not check(InputReader.read(account,gen-1,token,0).is_empty() and InputReader.read(account,gen,"0".repeat(64),0).is_empty(),"STALE_FENCE"): return
    if not check(InputReader.read(account,gen,token,8).is_empty() and InputReader.read(account,gen,token,1).is_empty(),"FORM_FENCE"): return
    var p: Dictionary=InputReader.read(account,gen,token,0)
    if not check(p.get("ok",false) and int(p["generation"])==gen and p["token"]==token and not p["combat_authorized"] and not p["real_transport"] and not p["server_result_present"],"INPUT"): return
    var slots: Array=p["main_slots"]
    var support: Array=p["support_slots"]
    if not check(ids(slots)==[902,0,901,0,0,0] and ids(support)==[935,0,0,0,0,0],"SPARSE_POSITIONS"): return
    var a: Dictionary=slots[2];var b: Dictionary=slots[0];var c: Dictionary=support[0]
    var ma: Dictionary=a["attributes"];var mb: Dictionary=b["attributes"];var mc: Dictionary=c["attributes"]
    if not check(int(a["stored_hp"])==300 and int(a["stored_max_hp"])==456 and int(b["stored_hp"])==2800 and int(b["stored_max_hp"])==4000 and int(ma["hp"])==2820 and int(mb["hp"])==4289,"HP_DOMAINS"): return
    if not check(a["gear"].size()==3 and int(a["gear"][2]["instance_id"])==709 and int(a["gear"][0]["instance_id"])==712 and int(a["gear"][5]["instance_id"])==725 and b["gear"].is_empty() and c["gear"].is_empty(),"GEAR_OWNER"): return
    if not check(same(ma,account.call("ui_attributes",901)) and same(mb,account.call("ui_attributes",902)) and same(mc,account.call("ui_attributes",935)),"LIVE_ATTR"): return
    if not check(int(ma["att"])==(2528 if gen==205 else 3071) and int(ma["def"])==(723 if gen==205 else 823) and int(mb["att"])==(4017 if gen==205 else 4560) and int(mb["def"])==(1431 if gen==205 else 1531) and int(mc["att"])==(18500 if gen==205 else 23933) and int(mc["def"])==(2275 if gen==205 else 2940),"ACTUAL_HISTORY"): return
    # A7E view is a display-only consumer. Its fixed order differs from actual battle slots.
    var rows: Array=[a.duplicate(true),b.duplicate(true)]
    view=BattleView.new();main.add_child(view);view.z_index=500;view.call("configure")
    if not check(view.call("bind_account_context",rows,token,901,0,0),"A7E_BIND"): return
    if not check(selected_matches(a),"A7E_901"): return
    var next: BaseButton=view.find_child("idRightBtn",true,false) as BaseButton
    if not check(next!=null and not next.disabled,"A7E_ARROW"): return
    next.pressed.emit();await process_frame
    if not check(selected_matches(b),"A7E_902"): return
    if not check(not view.call("bind_account_context",rows,token,901,0,0),"REBIND_FENCE"): return
    var unload: BaseButton=view.find_child("idFabaoEquip",true,false) as BaseButton
    if not check((unload==null or unload.disabled) and not view.call("_gesture_available"),"NO_WEARING_WRITE"): return
    if not check(same(p,InputReader.read(account,gen,token,0)) and same(h,account.call("account_view")),"READ_NO_WRITE"): return
    print("93D6T4_INPUT "+JSON.stringify(p))
    print("93D6T4_PASS mode="+mode+" checks="+str(count));finish(0)
