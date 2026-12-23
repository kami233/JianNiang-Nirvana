extends SceneTree
const InputReader=preload("res://scripts/original_brain/original_battle_input_readonly_stage93d6t4.gd")
const Power=preload("res://scripts/original_brain/original_formation_power_readonly_stage93d6t5.gd")
const Buff=preload("res://scripts/original_brain/original_card_form_buff_rehearsal_stage26.gd")
var main: Node
var account: RefCounted
var store: RefCounted
var done: bool=false
var count: int=0
func _initialize() -> void:
    create_timer(150.0,true,false,true).timeout.connect(func():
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
        push_error("93D6T5_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6T5_CHECK_PASS "+tag);return true
func _run() -> void:
    var mode: String=OS.get_environment("JN_O13_STAGE93D6T4_MODE")
    var oracle: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_STAGE93D6T5_ORACLE")))
    if not check(mode in ["BASE","GROWN"] and oracle is Dictionary,"MODE"): return
    main=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame;await process_frame
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND"): return
    account=main.get("_a5_ui_account") as RefCounted;store=account.get("_store") as RefCounted
    var h: Dictionary=account.call("account_view")
    var gen: int=205 if mode=="BASE" else 212
    var token: String=str(h.get("token",""))
    if not check(int(h.get("generation",0))==gen and token.length()==64 and store.call("support93_t3_scope") and not account.call("support93_ui_scope"),"HEAD"): return
    var p: Dictionary=InputReader.read(account,gen,token,0)
    if not check(p.get("ok",false),"INPUT"): return
    var reader: RefCounted=Power.new()
    if not check(reader.call("read",account,gen-1,token,901).is_empty() and reader.call("read",account,gen,"0".repeat(64),901).is_empty() and reader.call("read",account,gen,token,935).is_empty(),"SCOPE_FENCE"): return
    for iid in [901,902]:
        var power: Dictionary=reader.call("read",account,gen,token,iid)
        print("93D6T5_POWER "+JSON.stringify(power))
        if not check(power.get("ok",false) and int(power.get("cap",-1))==int(oracle["caps"][str(gen)][str(iid)]) and store.call("_same",power["attributes"],account.call("ui_attributes",iid)),"POWER_"+str(iid)): return
    # Stage26 positive matrix: synthetic form membership only; never write assets or replace a live form.
    var buff: RefCounted=Buff.new()
    for test in oracle["cases"]:
        var name_: String=str(test["name"])
        var v: Dictionary=buff.call("preview_full_catalog_buff",156502004,901,30,[],test["forms"],0)
        var expected: Dictionary=oracle["relations"][name_]
        var b: Dictionary=v.get("source_buff",{})
        print("93D6T5_RELATION "+JSON.stringify({"case":name_,"result":v}))
        if not check(v.get("ok",false) and is_equal_approx(float(b.get("hp_max_relation",-1)),float(expected["hp"])) and is_equal_approx(float(b.get("att_relation",-1)),float(expected["att"])) and is_equal_approx(float(b.get("def_relation",-1)),float(expected["def"])) and v.get("enabled_hp_relations",[]).size()==int(expected["enabled"]) and not v.get("model_written",true),"REL_"+name_): return
    if not check(store.call("_same",h,account.call("account_view")),"READ_NO_WRITE"): return
    print("93D6T5_PASS mode="+mode+" checks="+str(count));finish(0)
