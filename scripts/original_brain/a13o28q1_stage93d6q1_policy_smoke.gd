extends SceneTree
const Policy=preload("res://scripts/original_brain/original_in_form_response_policy_stage93d6q1.gd")
var scene: Node
var account: RefCounted
var store: RefCounted
var count: int=0
var done: bool=false
func _initialize() -> void:
    create_timer(150.0,true,false,true).timeout.connect(func():
        if not done: finish(3))
    call_deferred("_run")
func finish(code: int) -> void:
    if done: return
    done=true
    if is_instance_valid(scene):
        scene.call("_close_native_page")
        if scene.get("_a5_ui_account")!=null and not scene.call("detach_a5_test_ui"): code=2
        scene.queue_free()
    quit(code)
func check(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("93D6Q1_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6Q1_CHECK_PASS "+tag);return true
func same(a: Variant,b: Variant) -> bool: return store.call("_same",a,b)
func material(s: Dictionary) -> Dictionary:
    for c in s["cards"]:
        if int(c["m_card_inst_id"])==10001: return c
    return {}
func packet_for(h: Dictionary) -> Dictionary:
    var forms: Array=[]
    for f in h["state"]["forms"]:
        for sl in f["m_slots"]:
            if int(sl["m_card_inst_id"])==10001:
                forms.append(f.duplicate(true));break
    return {"m_forms":forms,"m_main_card_inst_id":935,"m_make_item":{"m_card_inst_id":[10001,935],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[],"m_fabao_to_card_inst_id":0,"m_recipe_id":12049}}
func _run() -> void:
    scene=load("res://Main.tscn").instantiate();root.add_child(scene);await process_frame;await process_frame
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(scene.call("bind_a5_test_ui",path,{}),"BIND"): return
    account=scene.get("_a5_ui_account") as RefCounted;store=account.get("_store") as RefCounted
    var base: Dictionary=account.call("account_view")
    if not check(store!=null and int(base["generation"])==202 and not base["real_player_bound"] and int(base["master_blocked"])==14,"HEAD"): return
    var p: RefCounted=Policy.new()
    var h: Dictionary=base.duplicate(true)
    h["state"]["forms"][0]["m_slots"].append({"m_pos":3,"m_card_inst_id":10001})
    var raw: Dictionary=packet_for(h)
    if not check(store.call("valid_state",h["state"]) and raw["m_forms"].size()==1,"SINGLE_FIXTURE_VALID"): return
    if not check((store.call("magic93_j_offer",h["state"],raw) as Dictionary).is_empty() and (store.call("magic93_j_offer",h["state"],packet_for(base)) as Dictionary).is_empty(),"OLD_OWNER_FENCE"): return
    if not check(not p.call("issue",store,h,raw,false).get("ok",false),"NO_CONFIRM"): return
    var wrong: Dictionary=raw.duplicate(true);wrong["m_forms"]=[]
    if not check(not p.call("issue",store,h,wrong,true).get("ok",false),"WRONG_FORM_PACKET"): return
    var original: Dictionary=h.duplicate(true)
    var i: Dictionary=p.call("issue",store,h,raw,true)
    if not check(i.get("ok",false) and same(i["packet"],raw) and same(h,original),"SOURCE_PACKET_NO_MUTATION"): return
    var ticket: String=str(i["ticket"])
    if not check(not p.call("issue",store,h,raw,true).get("ok",false) and not p.call("cancel","WRONG") and p.call("cancel",ticket) and not p.call("accept",store,h,ticket,1164,122,1,null).get("ok",false),"CANCEL_BUSY_LATE"): return
    i=p.call("issue",store,h,raw,true);ticket=str(i["ticket"])
    if not check(not p.call("accept",store,h,"WRONG",1164,122,1,null).get("ok",false) and not p.call("accept",store,h,ticket,1054,122,1,null).get("ok",false) and not p.call("accept",store,h,ticket,1164,123,1,null).get("ok",false),"CORRELATION"): return
    if not check(not p.call("accept",store,h,ticket,1164,122,1,{}).get("ok",false) and not p.call("accept",store,h,ticket,1164,122,2,null).get("ok",false) and not p.call("accept",store,h,ticket,1164,122,1,null).get("ok",false) and same(h,original),"NG_NO_CHANGE"): return
    i=p.call("issue",store,h,raw,true);ticket=str(i["ticket"])
    var stale: Dictionary=h.duplicate(true);stale["generation"]=203
    if not check(not p.call("accept",store,stale,ticket,1164,122,1,null).get("ok",false) and not p.call("accept",store,h,ticket,1164,122,1,null).get("ok",false),"STALE_GENERATION"): return
    var protected_head: Dictionary=h.duplicate(true);material(protected_head["state"])["m_protected"]=true
    if not check(not p.call("issue",store,protected_head,raw,true).get("ok",false),"PROTECTED"): return
    var poor: Dictionary=h.duplicate(true);poor["state"]["resources"]["m_money"]=0
    if not check(not p.call("issue",store,poor,raw,true).get("ok",false),"RESOURCE_FENCE"): return
    var ambiguous: Dictionary=h.duplicate(true);ambiguous["state"]["forms"][0]["m_slots"][2]["m_pos"]=1
    if not check(not p.call("issue",store,ambiguous,packet_for(ambiguous),true).get("ok",false),"AMBIGUOUS_SLOT_FENCE"): return
    i=p.call("issue",store,h,raw,true);ticket=str(i["ticket"])
    var one: Dictionary=p.call("accept",store,h,ticket,1164,122,1,null)
    if not check(one.get("ok",false) and not one.get("published",true) and one["affected"]==[0] and material(one["state"]).is_empty() and same(one["state"]["forms"],base["state"]["forms"]) and same(h,original),"SINGLE_CANDIDATE"): return
    if not check(not p.call("accept",store,h,ticket,1164,122,1,null).get("ok",false),"DUPLICATE"): return
    h["state"]["forms"][1]["m_slots"].append({"m_pos":2,"m_card_inst_id":10001});raw=packet_for(h)
    if not check(store.call("valid_state",h["state"]) and raw["m_forms"].size()==2,"DUAL_FIXTURE_VALID"): return
    # Equip an existing bag instance to the consumed material in the detached copy.
    var gear: Dictionary=h["state"]["bag"].pop_front()
    material(h["state"])["m_slots"].append({"m_slot_idx":0,"m_fabao":gear})
    if not check(store.call("valid_state",h["state"]),"GEAR_FIXTURE_VALID"): return
    original=h.duplicate(true);i=p.call("issue",store,h,raw,true);ticket=str(i.get("ticket",""))
    var two: Dictionary=p.call("accept",store,h,ticket,1164,122,1,null)
    if not check(two.get("ok",false) and two["affected"]==[0,8] and same(two["state"]["forms"],base["state"]["forms"]) and material(two["state"]).is_empty() and same(two["state"]["bag"][-1],gear) and same(h,original),"DUAL_AND_GEAR_RETURN"): return
    if not check(two["event_intents"].count("Event_Form_Changed")==2 and same(two["source_packet"],raw) and two["normalized_packet"]["m_forms"].is_empty() and same(account.call("account_view"),base),"NO_PUBLICATION"): return
    var out: FileAccess=FileAccess.open(OS.get_environment("JN_O13_STAGE93D6Q1_WITNESS"),FileAccess.WRITE)
    if not check(out!=null,"WITNESS_OPEN"): return
    out.store_string(JSON.stringify({"single":one,"dual":two},"",true,true));out.close()
    print("93D6Q1_PASS checks="+str(count));finish(0)
