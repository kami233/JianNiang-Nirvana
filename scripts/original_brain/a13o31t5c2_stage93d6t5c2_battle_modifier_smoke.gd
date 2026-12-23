extends SceneTree
var main: Node
var account: RefCounted
var store: RefCounted
var count: int=0
var done: bool=false
var mode: String
func _initialize() -> void:
    create_timer(480.0,true,false,true).timeout.connect(func():
        if not done: finish(3))
    call_deferred("_run")
func finish(code: int) -> void:
    if done: return
    done=true
    if is_instance_valid(main):
        main.call("_close_native_page")
        if main.get("_a5_ui_account")!=null and not main.call("detach_a5_test_ui"): code=2
        main.queue_free()
    quit(code)
func check(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("93D6T5C2_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6T5C2_CHECK_PASS "+tag);return true
func head() -> Dictionary: return account.call("account_view")
func attrs(iid: int) -> Dictionary: return account.call("ui_attributes",iid)
func same(a: Variant,b: Variant) -> bool: return store.call("_same",a,b)
func page() -> Control: return main.get("native_page_layer") as Control
func button(n: Node,id: String) -> BaseButton:
    return n.find_child(id,true,false) as BaseButton if is_instance_valid(n) else null
func tap(n: Node,id: String) -> bool:
    var b: BaseButton=button(n,id)
    if not is_instance_valid(b) or b.disabled or not b.is_visible_in_tree(): return false
    b.pressed.emit();return true
const Reader=preload("res://scripts/original_brain/original_carddesc_relation_readonly_stage93d6t5c1.gd")
const Mod=preload("res://scripts/original_brain/original_battle_modifiers_readonly_stage93d6t5c2.gd")
func _run() -> void:
    main=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame;await process_frame
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND_UI"): return
    account=main.get("_a5_ui_account") as RefCounted;store=account.get("_store") as RefCounted
    var start: Dictionary=head();var token: String=str(start.get("token",""))
    if not check(int(start.get("generation",0))==286 and not start.get("real_player_bound",true) and not store.call("b4c_write_scope"),"HEAD_SCOPE"): return
    var f: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T5C2_FACTS")))
    if not check(f is Dictionary and f["cases"].size()==12,"FACTS"): return
    var mod: RefCounted=Mod.new()
    for c in f["cases"]:
        var result: Dictionary=mod.call("project",int(c["cid"]),int(c["iid"]),c["forms"],c["ids"])
        print("93D6T5C2_CASE "+str(c["tag"])+" "+JSON.stringify(result))
        if not check(same(result,c["expected"]),str(c["tag"])): return
    var input: Dictionary=mod.call("read",account,286,token)
    if not check(input.get("ok",false),"INPUT"): return
    var all_ok: bool=true
    for pair in [["main_slots","main_ids"],["support_slots","support_ids"]]:
        var actual: Array=[]
        for row in input[pair[0]]:
            actual.append(row["instance_id"] if row is Dictionary else null)
            if not row is Dictionary: continue
            var expected: Dictionary={}
            for c in f["cases"]:
                if c["tag"]=="LIVE_"+str(int(row["instance_id"])): expected=c["expected"]
            all_ok=all_ok and not expected.is_empty() and same(row["modifier_source"],expected) and same(row["attributes"],attrs(int(row["instance_id"]))) and row["gear_source"].is_empty()
        all_ok=all_ok and same(actual,f[pair[1]])
    if not check(all_ok,"LIVE_INPUT"): return
    # Audit real off-formation gear, but never promote it to a fighter.
    var reserve_ok: bool=false
    var master: RefCounted=account.get("_master") as RefCounted
    var runtime: RefCounted=master.get("_runtime") as RefCounted
    var index: RefCounted=runtime.get("_live_index") as RefCounted
    for card in start["state"]["cards"]:
        if int(card["m_card_inst_id"])!=901: continue
        reserve_ok=card["m_slots"].size()==3
        for sl in card["m_slots"]:
            var fb: Dictionary=sl["m_fabao"]
            var g: Dictionary=mod.call("gear_source",fb)
            var loc: Dictionary=index.call("owner_of_fabao",int(fb["m_fabao_inst_id"]))
            var ref: Dictionary=f["gear_configs"].get(str(int(fb["m_fabao_id"])),{})
            reserve_ok=reserve_ok and not g.is_empty() and not ref.is_empty() and loc.get("where")=="EQUIPPED" and int(loc.get("card",0))==901 and int(loc.get("slot",-1))==int(sl["m_slot_idx"]) and int(g["base_power"])==int(floor(float(ref["power"])+float(ref["power_grow"])*int(fb["m_level"]))) and same(g["c_special_cards"],ref["c_special_cards"]) and same(g["c_power_ratio"],ref["c_power_ratio"])
            print("93D6T5C2_RESERVE_GEAR "+JSON.stringify(g))
    if not check(reserve_ok,"RESERVE_GEAR"): return
    if not check(mod.call("read",account,285,token).is_empty() and mod.call("read",account,286,"bad").is_empty(),"STALE_FENCE"): return
    if not check(not input["combat_authorized"] and not input["server_result_present"] and not input["real_transport"] and input["damage_formula_status"]=="SERVER_FORMULA_UNAVAILABLE" and input["effective_power_status"]=="UNRESOLVED","NO_DAMAGE_INVENTED"): return
    if not check(same(start,head()),"NO_WRITE"): return
    print("93D6T5C2_INPUT "+JSON.stringify(input))
    print("93D6T5C2_PASS checks="+str(count));finish(0)
