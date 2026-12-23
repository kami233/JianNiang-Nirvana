extends SceneTree
var main: Node
var account: RefCounted
var store: RefCounted
var count: int=0
var done: bool=false
func _initialize() -> void:
    create_timer(240.0,true,false,true).timeout.connect(func():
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
        push_error("93D6T5B4C_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6T5B4C_CHECK_PASS "+tag);return true
func same(a: Variant,b: Variant) -> bool: return store.call("_same",a,b)
func head() -> Dictionary: return account.call("account_view")
func issue(fid: int,ids: Array,h: Dictionary) -> Dictionary:
    return account.call("b4c_issue",fid,ids,int(h["generation"]),str(h["token"]))
func accept(q: Dictionary,code: int) -> Dictionary:
    return account.call("b4c_accept",str(q["ticket"]),1054,122,code,null)
func _run() -> void:
    var mode: String=OS.get_environment("JN_O13_T5B4C_MODE")
    var steps: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T5B4C_STEPS")))
    main=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame;await process_frame
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND_UI"): return
    account=main.get("_a5_ui_account") as RefCounted;store=account.get("_store") as RefCounted
    var start: Dictionary=head()
    var want: int=273 if mode=="COMMIT" else 280
    if not check(mode in ["COMMIT","REOPEN"] and int(start["generation"])==want and store.call("b4c_anchor_ok") and not start["real_player_bound"] and int(start["master_blocked"])==14,"HEAD"): return
    if not check(account.call("b4c_member_scope")== (mode=="COMMIT") and not account.call("t5b4_member_entry") and not account.call("support93_ui_scope"),"AUTH_SCOPE"): return
    if mode=="COMMIT":
        if not check(steps is Array and steps.size()==7,"FIXTURE"): return
        if not check(issue(0,[902,904,903],start).is_empty() and issue(0,[902,935],start).is_empty() and issue(0,[],start).is_empty() and issue(8,[935,903],start).is_empty() and issue(0,[902,999999],start).is_empty(),"RULE_FENCES"): return
        if not check(account.call("b4c_issue",0,[902,903],272,start["token"]).is_empty() and account.call("b4c_issue",0,[902,903],273,"bad").is_empty(),"STALE_FENCE"): return
        var q: Dictionary=issue(0,[902,903],start)
        if not check(not q.is_empty() and same(q["body"],steps[0]["body"]) and same(head(),start),"ISSUE_ONLY"): return
        if not check(issue(0,[903],start).is_empty() and not account.call("b4c_accept","bad",1054,122,1,null).get("ok",false) and not account.call("b4c_accept",q["ticket"],1055,122,1,null).get("ok",false) and not account.call("b4c_accept",q["ticket"],1054,122,1,{}).get("ok",false) and same(head(),start),"RECEIPT_FENCE"): return
        if not check(not accept(q,2).get("ok",false) and same(head(),start) and not accept(q,1).get("ok",false),"NG_NO_WRITE"): return
        var forged: Dictionary={"kind":"STAGE93D6T5B4C_MEMBER_ACK_V1","selected":[902,903],"wire":{"tx_id":"A10B_B4C_MEMBER_273","request_code":1054,"response_code":1,"dest":122,"body":{"m_form":{"m_form_idx":0,"m_slots":[]}},"ack":null}}
        if not check(not account.call("preview_test",[forged],273,start["token"]).get("ok",false) and not account.call("submit_test","A10B_B4C_MEMBER_273",[forged],273,start["token"]).get("ok",false) and same(head(),start),"FORGED_BODY"): return
        if not check(not store.call("commit","A10B_MEMBER_273",[],273,start["token"]).get("ok",false) and same(head(),start),"OLD_WRITE_FENCE"): return
        for step in steps:
            var before: Dictionary=head()
            var gen: int=int(step["generation"])
            var fid: int=int(step["form"])
            q=issue(fid,step["selected"],before)
            if not check(not q.is_empty() and same(q["body"],step["body"]),"ISSUE_"+str(gen)): return
            var result: Dictionary=accept(q,1)
            print("93D6T5B4C_RESULT "+JSON.stringify({"generation":gen,"ok":result.get("ok",false),"reason":result.get("reason","")}))
            if not check(result.get("ok",false) and result.get("published",false) and int(head()["generation"])==gen,"COMMIT_"+str(gen)): return
            var expected: Dictionary=before["state"].duplicate(true)
            expected["forms"][0 if fid==0 else 1]=step["body"]["m_form"]
            if not check(same(expected,head()["state"]) and not accept(q,1).get("ok",false),"ASSET_"+str(gen)): return
            for sl in head()["state"]["forms"][0]["m_slots"]:
                var attrs: Dictionary=account.call("attributes",int(sl["m_card_inst_id"]))
                if not attrs.get("ok",false): check(false,"ATTR_"+str(gen));return
            if not check(true,"ATTR_"+str(gen)): return
        if not check(same(start["state"],head()["state"]),"RESTORE"): return
    else:
        if not check(issue(0,[902,903],start).is_empty(),"REOPEN_WRITE_FENCE"): return
        var h: Dictionary=store.call("load_latest")
        if not check(h.get("ok",false) and int(h["generation"])==280 and same(h["state"],start["state"]),"REPLAY"): return
    var a: Dictionary=account.call("attributes",902)
    var b: Dictionary=account.call("attributes",904)
    print("93D6T5B4C_FINAL_ATTR "+JSON.stringify({"902":a,"904":b}))
    if not check(a.get("ok",false) and b.get("ok",false) and int(a["hp"])==153455 and int(a["att"])==79134 and int(a["def"])==46244 and int(b["hp"])==597 and int(b["att"])==2151 and int(b["def"])==491,"FINAL_ATTR"): return
    print("93D6T5B4C_PASS mode="+mode+" checks="+str(count));finish(0)
