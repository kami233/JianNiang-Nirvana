extends SceneTree
const Admission=preload("res://scripts/original_brain/original_form_member_admission_stage93d6t5b4b.gd")
var main: Node
var account: RefCounted
var store: RefCounted
var count: int=0
var done: bool=false
func _initialize() -> void:
    create_timer(210.0,true,false,true).timeout.connect(func():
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
        push_error("93D6T5B4B_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6T5B4B_CHECK_PASS "+tag);return true
func same(a: Variant,b: Variant) -> bool: return store.call("_same",a,b)
func read_json(path: String) -> Variant: return JSON.parse_string(FileAccess.get_file_as_string(path))
func _run() -> void:
    main=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame;await process_frame
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND_UI"): return
    account=main.get("_a5_ui_account") as RefCounted;store=account.get("_store") as RefCounted
    var head: Dictionary=account.call("account_view")
    if not check(int(head.get("generation",0))==273 and not head.get("real_player_bound",true) and head.get("master_blocked",0)==14 and store.call("t5b4a_anchor_ok"),"HEAD_SCOPE"): return
    var reader: RefCounted=Admission.new()
    var data: Variant=read_json(OS.get_environment("JN_O13_T5B4B_MATRIX"))
    if not check(data is Array and data.size()==1808,"MATRIX_INPUT"): return
    var n: int=0
    for c in data:
        var actual: Array=reader.call("raw_slots",int(c["form"]),c["old"],c["selected"])
        if not same(actual,c["expected"]):
            print("93D6T5B4B_MISMATCH "+JSON.stringify({"case":c,"actual":actual}));check(false,"MATRIX_"+str(n));return
        # Exercise both native ints and mixed JSON/native numbers as well.
        var native_old: Array=[]
        var native_selected: Array=[]
        var mixed_selected: Array=[]
        for sl in c["old"]:
            native_old.append({"m_pos":int(sl["m_pos"]),"m_card_inst_id":int(sl["m_card_inst_id"])})
        for value in c["selected"]:
            native_selected.append(int(value))
            mixed_selected.append(int(value) if mixed_selected.size()%2==0 else float(value))
        var native: Array=reader.call("raw_slots",int(c["form"]),native_old,native_selected)
        var mixed: Array=reader.call("raw_slots",int(c["form"]),c["old"],mixed_selected)
        if not same(native,c["expected"]) or not same(mixed,c["expected"]):
            print("93D6T5B4BH_TYPE_MISMATCH "+JSON.stringify({"index":n,"case":c,"native":native,"mixed":mixed}));check(false,"TYPE_MATRIX_"+str(n));return
        if n==14:
            print("93D6T5B4BH_MATRIX_14_PASS "+JSON.stringify({"json":actual,"native":native,"mixed":mixed}))
        n+=1
        if n%400==0: print("93D6T5B4B_PROGRESS "+str(n))
    print("93D6T5B4BH_TYPE_MATRIX cases="+str(n)+" evaluations="+str(n*3))
    if not check(n==1808,"ORIGINAL_MATRIX"): return
    var history: Variant=read_json(OS.get_environment("JN_O13_T5B4B_HISTORY"))
    if not check(history is Array and history.size()==4,"HISTORY_INPUT"): return
    for c in history:
        var q: Dictionary=reader.call("propose",c["state"],int(c["form"]),c["selected"])
        if not check(q.get("ok",false) and not q.get("write_authorized",true) and same(q.get("body"),c["expected"]),"HISTORY_"+str(int(c["generation"]))): return
    var state: Dictionary=head["state"]
    var q: Dictionary=reader.call("propose",state,0,[902,903])
    if not check(q.get("ok",false) and not q.get("write_authorized",true) and same(q.get("body"),{"m_form":{"m_form_idx":0,"m_slots":[{"m_pos":0,"m_card_inst_id":902},{"m_pos":2,"m_card_inst_id":903}]}}),"NEW_IID_REPLACE"): return
    q=reader.call("propose",state,0,[903])
    if not check(q.get("ok",false) and not q.get("write_authorized",true) and same(q.get("body"),{"m_form":{"m_form_idx":0,"m_slots":[{"m_pos":0,"m_card_inst_id":903}]}}),"MULTI_TOGGLE_DRAFT"): return
    var guide: Dictionary=state.duplicate(true)
    guide["cards"].append({"m_card_inst_id":99001,"m_card_id":111101001})
    if not check(reader.call("propose",guide,0,[902,904,99001]).get("reason")=="GUIDE_UNCERTIFIED","GUIDE_FENCE"): return
    if not check(reader.call("propose",state,0,[902,904,903]).get("reason")=="FAMILY","SAME_FAMILY"): return
    if not check(reader.call("propose",state,0,[902,935]).get("reason")=="FAMILY","PAIRED_FAMILY"): return
    if not check(reader.call("propose",state,0,[902,902]).get("reason")=="DUPLICATE","DUPLICATE"): return
    if not check(reader.call("propose",state,0,[902,999999]).get("reason")=="NOT_OWNED","NOT_OWNED"): return
    if not check(reader.call("propose",state,0,[]).get("reason")=="CAPACITY","EMPTY_MAIN"): return
    if not check(reader.call("propose",state,8,[935,903]).get("reason")=="CAPACITY","SUPPORT_LIMIT"): return
    if not check(reader.call("propose",state,0,[904,902]).get("reason")=="NO_CHANGE","NO_CHANGE"): return
    if not check(reader.call("propose",state,1,[902]).get("reason")=="FORM_SCOPE","UNKNOWN_FORM"): return
    var exp: Dictionary=state.duplicate(true);exp["packet_context"]["m_MyExplitionInfo"]={"m_info":[{}]}
    if not check(reader.call("propose",exp,0,[902]).get("reason")=="EXPEDITION_UNCERTIFIED","EXPEDITION_FENCE"): return
    var malformed: Dictionary=state.duplicate(true);malformed["forms"][1]["m_slots"][0]["m_pos"]=1
    if not check(reader.call("propose",malformed,0,[902]).get("reason")=="PRE_LAYOUT","SPARSE_FENCE"): return
    var caps: Array=[]
    for level in [1,8,9,14,15,29,30,39,40,49,50,59,60,69,70,79,80,99]:
        caps.append([reader.call("capacity",level,0),reader.call("capacity",level,8)])
    if not check(same(caps,[[3,0],[3,0],[4,0],[4,0],[5,0],[5,0],[5,1],[5,1],[5,2],[5,2],[5,3],[5,3],[5,4],[5,4],[5,5],[5,5],[5,6],[5,6]]),"CAPACITY_MATRIX"): return
    if not check(not account.call("t5b4_member_entry") and not account.call("support93_ui_scope") and account.call("support93_ui_read_scope"),"OLD_WRITE_FENCE"): return
    if not check(same(head,account.call("account_view")),"READ_NO_WRITE"): return
    print("93D6T5B4B_PASS checks="+str(count)+" matrix="+str(n));finish(0)
