extends SceneTree
var scene: Node
var account: RefCounted
var count: int=0
var done: bool=false
func _initialize() -> void:
    create_timer(170.0,true,false,true).timeout.connect(func():
        if not done: finish(3))
    call_deferred("_run")
func finish(code: int) -> void:
    if done: return
    done=true
    if is_instance_valid(scene):
        if scene.get("_a5_ui_account")!=null and not scene.call("detach_a5_test_ui"): code=2
        scene.queue_free()
    quit(code)
func check(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("93D6Q3_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6Q3_CHECK_PASS "+tag);return true
func head() -> Dictionary: return account.call("account_view")
func card(iid: int) -> Dictionary:
    for c in head()["state"]["cards"]:
        if int(c["m_card_inst_id"])==iid: return c
    return {}
func _run() -> void:
    var mode: String=OS.get_environment("JN_O13_STAGE93D6N_MODE")
    if not check(mode in ["COMMIT","REOPEN"],"MODE"): return
    scene=load("res://Main.tscn").instantiate();root.add_child(scene);await process_frame;await process_frame
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(scene.call("bind_a5_test_ui",path,{}),"BIND"): return
    account=scene.get("_a5_ui_account") as RefCounted
    var store: RefCounted=account.get("_store") as RefCounted
    var f: Dictionary=store.call("magic93_q3_fixture")
    if not check(not f.is_empty() and account.call("magic93_in_form_enabled") and not account.call("magic93_q2_enabled") and not head()["real_player_bound"] and int(head()["master_blocked"])==14,"SCOPE"): return
    var seed: int=int(f["seed"]);var main: int=int(f["main"]);var material: int=int(f["material"])
    if not check(int(head()["generation"])==(seed if mode=="COMMIT" else seed+2),"HEAD"): return
    if mode=="COMMIT":
        var h: Dictionary=head().duplicate(true)
        if not check(h["token"]==f["anchor"] and account.call("magic93_q3_provision_test",seed,str(h["token"])).get("published",false),"SETUP"): return
        if not check(int(head()["generation"])==seed+1 and head()["state"]["resources"]==h["state"]["resources"] and not account.call("magic93_q3_provision_test",seed,str(h["token"])).get("published",false),"SETUP_FENCE"): return
        h=head().duplicate(true)
        var forms: Array=[]
        for form in h["state"]["forms"]:
            for sl in form["m_slots"]:
                if int(sl["m_card_inst_id"])==material: forms.append(form.duplicate(true));break
        var packet: Dictionary={"m_forms":forms,"m_main_card_inst_id":main,"m_make_item":{"m_card_inst_id":[material,main],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":int(f["recipe"])}}
        var g: int=int(h["generation"]);var token: String=str(h["token"])
        var quote: Dictionary=account.call("magic93_j_quote",1164,packet,g,token)
        if not check(forms.size()==f["slots"].size() and quote.get("ok",false) and head()==h,"GENERIC_QUOTE"): return
        var bad: Dictionary=packet.duplicate(true);bad["m_forms"]=[]
        if not check((account.call("magic93_j_quote",1164,bad,g,token) as Dictionary).is_empty() and (account.call("magic93_j_issue",1164,packet,g,token) as Dictionary).is_empty(),"CONFIRM_AND_OLD_FENCE"): return
        bad=packet.duplicate(true);bad["m_make_item"]["m_recipe_id"]=12049
        if not check((account.call("magic93_j_quote",1164,bad,g,token) as Dictionary).is_empty(),"WRONG_RECIPE"): return
        bad=packet.duplicate(true);bad["m_forms"][0]["m_slots"].pop_back()
        if not check((account.call("magic93_j_quote",1164,bad,g,token) as Dictionary).is_empty(),"WRONG_FORM_PACKET"): return
        var altered: Dictionary=h["state"].duplicate(true)
        for c in altered["cards"]:
            if int(c["m_card_inst_id"])==material: c["m_protected"]=true
        if not check((store.call("magic93_q3_offer",altered,packet,g) as Dictionary).is_empty() and head()==h,"PROTECTED"): return
        altered=h["state"].duplicate(true);altered["resources"]["m_money"]=0
        if not check((store.call("magic93_q3_offer",altered,packet,g) as Dictionary).is_empty() and head()==h,"RESOURCE_FENCE"): return
        var intent: Dictionary=account.call("magic93_j_issue",1164,packet,g,token,true)
        if not check(not intent.is_empty() and intent["packet"]==packet and (account.call("magic93_j_issue",1164,packet,g,token,true) as Dictionary).is_empty(),"ISSUE_BUSY"): return
        var ticket: String=str(intent["ticket"])
        if not check(not account.call("magic93_j_accept","WRONG",1164,122,1,null).get("published",false) and not account.call("magic93_j_accept",ticket,1054,122,1,null).get("published",false) and not account.call("magic93_j_accept",ticket,1164,122,1,{}).get("published",false) and head()==h,"CORRELATION"): return
        if not check(not account.call("magic93_j_accept",ticket,1164,122,2,null).get("published",false) and not account.call("magic93_j_accept",ticket,1164,122,1,null).get("published",false) and head()==h,"NG_AND_LATE"): return
        intent=account.call("magic93_j_issue",1164,packet,g,token,true)
        if not check(not intent.is_empty(),"REISSUE"): return
        ticket=str(intent["ticket"])
        if not check(account.call("magic93_j_accept",ticket,1164,122,1,null).get("published",false) and int(head()["generation"])==seed+2,"ATOMIC_COMMIT"): return
        if not check(not account.call("magic93_j_accept",ticket,1164,122,1,null).get("published",false) and int(head()["generation"])==seed+2,"DUPLICATE"): return
    if not check(card(material).is_empty() and int(card(main).get("m_card_id",0))==int(f["target"]),"CARD_RESULT"): return
    var dangling: bool=false
    for form in head()["state"]["forms"]:
        for sl in form["m_slots"]:
            if int(sl["m_card_inst_id"])==material: dangling=true
    if not check(not dangling and store.call("valid_state",head()["state"]),"FORM_RESULT"): return
    var found: int=0
    for gear in head()["state"]["bag"]:
        if int(gear["m_fabao_inst_id"])==713: found+=1
    if not check(found==1,"GEAR_RESULT"): return
    if not check(not head()["real_player_bound"] and int(head()["master_blocked"])==14,"MASTER_FENCE"): return
    print("93D6Q3_PASS mode="+mode+" checks="+str(count));finish(0)
