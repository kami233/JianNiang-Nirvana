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
        push_error("93D6T5C1_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6T5C1_CHECK_PASS "+tag);return true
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
    var f: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T5C1_FACTS")))
    if not check(f is Dictionary and int(f["raw_count"])==90,"FACTS"): return
    var reader: RefCounted=Reader.new()
    for iid in [901,903,904]:
        var r: Dictionary=reader.call("read",account,286,str(start["token"]),iid)
        print("93D6T5C1_PROJECT "+JSON.stringify(r))
        if not check(r.get("ok",false) and int(r["raw_count"])==90 and same(r["rows"],f["actual"][str(iid)]),"SOURCE_ROWS_"+str(iid)): return
    if not check(reader.call("read",account,285,str(start["token"]),904).is_empty() and reader.call("read",account,286,"invalid",904).is_empty() and reader.call("read",account,286,str(start["token"]),999999).is_empty(),"STALE_FENCE"): return
    var active: Dictionary=reader.call("project",156502004,904,f["synthetic_forms"],0)
    if not check(active.get("ok",false) and same(active["rows"],f["synthetic_active"]),"ACTIVE_REFERENCE"): return
    var preview: Dictionary=reader.call("project",156502004,-1,f["synthetic_forms"],0)
    if not check(preview.get("ok",false) and same(preview["rows"],f["synthetic_preview"]),"VIRTUAL_REFERENCE"): return
    main.call("_open_a10x_cardtabs");await process_frame
    if not check(is_instance_valid(page()) and page().call("report").get("ok",false),"ROSTER_ENTRY"): return
    for iid in [901,904]:
        var tag: String=str(iid)
        var cell: Node=page().find_child("CardInstance_"+tag,true,false)
        if not check(tap(cell,"idSprite"),"PORTRAIT_"+tag): return
        await process_frame;await process_frame
        var detail: Control=page().get("_owned_detail") as Control
        if not check(is_instance_valid(detail) and int(detail.call("instance_report")["instance_id"])==iid,"DETAIL_"+tag): return
        var report: Dictionary=detail.call("instance_report")
        if not check(detail.get_meta("t5c1_relation_bound",false) and same(report["t5c1_relation"]["rows"],f["actual"][tag]),"BIND_"+tag): return
        var fx: Array=detail.get("_fx_nodes")
        var labels_ok: bool=fx.size()==2
        if labels_ok:
            for i in range(3):
                var row: Dictionary=f["actual"][tag][i]
                var values: Array=[row["name"],row["bonus"],row["partner"]]
                for j in range(3):
                    var sid: String="idTujian_zi_A_"+str(24+i*3+j)
                    var owner: Node=fx[1].call("_original_node",sid)
                    var label: Label=owner.find_child("A7J_LuaBound_"+sid,false,false) as Label if is_instance_valid(owner) else null
                    labels_ok=labels_ok and label!=null and label.text==str(values[j]) and label.get_theme_color("font_color")==Color(str(row["color"]))
        if not check(labels_ok,"TEXT_COLOR_"+tag): return
        var back: Control=detail.get("native_nodes").get("idNewClose") as Control
        if not check(tap(back,"NativeButtonInput"),"BACK_"+tag): return
        await process_frame
        if not check(not is_instance_valid(page().get("_owned_detail")) and page().get_node("UICardTabs").visible and same(start,head()),"RETURN_"+tag): return
    if not check(same(start,head()),"NO_WRITE"): return
    print("93D6T5C1_PASS checks="+str(count));finish(0)
