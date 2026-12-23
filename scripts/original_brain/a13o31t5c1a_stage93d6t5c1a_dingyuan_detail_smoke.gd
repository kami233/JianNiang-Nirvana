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
        push_error("93D6T5C1A_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6T5C1A_CHECK_PASS "+tag);return true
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
func _run() -> void:
    main=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame;await process_frame
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND_UI"): return
    account=main.get("_a5_ui_account") as RefCounted;store=account.get("_store") as RefCounted
    var start: Dictionary=head()
    if not check(int(start["generation"])==286 and not start["real_player_bound"] and int(start["master_blocked"])==14,"HEAD_SCOPE"): return
    var f: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T5C1A_FACTS")))
    if not check(f is Dictionary and int(f["raw_count"])==120,"FACTS"): return
    var reader: RefCounted=Reader.new()
    var r: Dictionary=reader.call("read",account,286,str(start["token"]),902)
    print("93D6T5C1A_PROJECT "+JSON.stringify(r))
    if not check(r.get("ok",false) and int(r["raw_count"])==120 and same(r["rows"],f["rows"]),"SOURCE_ROWS"): return
    main.call("_open_a10x_cardtabs");await process_frame
    if not check(is_instance_valid(page()) and page().call("report").get("ok",false),"ROSTER_ENTRY"): return
    var p: Dictionary=page().call("detail_read",902)
    if not check(p.get("render_ok",false) and same(p["packet"],f["packet"]) and p["config"]["name"]==f["name"] and int(p["config"]["level_max"])==99 and p["a6a_portrait"]==f["portrait"],"IDENTITY"): return
    var cell: Node=page().find_child("CardInstance_902",true,false)
    if not check(tap(cell,"idSprite"),"PORTRAIT_ENTRY"): return
    await process_frame;await process_frame
    var detail: Control=page().get("_owned_detail") as Control
    if not check(is_instance_valid(detail) and int(detail.call("instance_report")["card_id"])==151102922,"DETAIL"): return
    var report: Dictionary=detail.call("instance_report")
    if not check(same(report["attributes"],attrs(902)) and same(report["packet"],f["packet"]),"ATTRIBUTES"): return
    var identity: Dictionary=detail.get("_identity")
    if not check(identity["name"]==f["name"] and identity["card_story"]["c_story"]==f["story"]["c_story"] and identity["card_story"]["c_from"]==f["story"]["c_from"],"SOURCE_STORY"): return
    var st: Dictionary=detail.call("state_report")
    if not check(st.get("ok",false) and st["read_only"] and int(st["damage"])==2 and st["portrait"]=="res://legacy_res/"+str(f["portrait"]).trim_prefix("Res/"),"DAMAGE_ART"): return
    var marriage: Dictionary=detail.call("marriage_report93")
    print("93D6T5C1A_MARRIAGE "+JSON.stringify(marriage))
    if not check(marriage.get("ok",false) and int(marriage["hearts"])==8 and marriage["ring"] and marriage["ring_bg"] and not marriage["flower"] and not marriage["flower_bg"] and not marriage["button"],"MARRIAGE_MARKERS"): return
    if not check(detail.get_meta("t5c1_relation_bound",false) and same(report["t5c1_relation"]["rows"],f["rows"]),"RELATION_BIND"): return
    var fx: Array=detail.get("_fx_nodes")
    var labels_ok: bool=fx.size()==2
    if labels_ok:
        for i in range(4):
            var row: Dictionary=f["rows"][i]
            var values: Array=[row["name"],row["bonus"],row["partner"]]
            for j in range(3):
                var sid: String="idTujian_zi_A_"+str(24+i*3+j)
                var owner: Node=fx[1].call("_original_node",sid)
                var label: Label=owner.find_child("A7J_LuaBound_"+sid,false,false) as Label if is_instance_valid(owner) else null
                labels_ok=labels_ok and label!=null and label.text==str(values[j]) and label.get_theme_color("font_color")==Color(str(row["color"]))
    if not check(labels_ok,"TEXT_COLOR"): return
    var native: Dictionary=detail.get("native_nodes")
    if not check(tap(native.get("idPage2"),"NativeButtonInput"),"EQUIPMENT_TAB"): return
    await process_frame;await process_frame
    var gear: Dictionary=detail.call("equipment_report")
    print("93D6T5C1A_GEAR "+JSON.stringify(gear))
    var gear_ok: bool=int(detail.get("current_page"))==3 and gear.get("ok",false) and gear["slots"].size()==6
    if gear_ok:
        for i in range(6):
            var slot: Dictionary=gear["slots"][i]
            gear_ok=gear_ok and int(slot["slot"])==i and slot["type"]==f["slot_types"][i] and bool(slot["locked"])==(i!=0) and not slot["equipped"] and int(slot["instance_id"])==0
    if not check(gear_ok,"EQUIPMENT_SLOTS"): return
    native=detail.get("native_nodes")
    if not check(tap(native.get("idPage1"),"NativeButtonInput"),"DETAIL_TAB"): return
    await process_frame;await process_frame
    if not check(int(detail.get("current_page"))==1 and detail.get_meta("t5c1_relation_bound",false),"RELATION_REBIND"): return
    native=detail.get("native_nodes")
    if not check(tap(native.get("idNewClose"),"NativeButtonInput"),"BACK"): return
    await process_frame
    if not check(not is_instance_valid(page().get("_owned_detail")) and page().get_node("UICardTabs").visible and same(start,head()),"RETURN_NO_WRITE"): return
    print("93D6T5C1A_PASS checks="+str(count));finish(0)
