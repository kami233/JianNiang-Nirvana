extends SceneTree
const Store=preload("res://scripts/original_brain/original_canonical_equipment_owner_stage89e.gd")
const OldStore=preload("res://scripts/original_brain/original_canonical_persistence_stage89d.gd")
const Record=preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const GraphPort=preload("res://scripts/original_brain/original_canonical_reference_graph_stage89b.gd")
var count: int=0
var finished: bool=false
var last: String="INIT"
var _semantic_comparator: RefCounted=OldStore.new()

# Reuse the exact O9D JSON normalization policy, not an approximate numeric
# comparison or a conversion that would truncate fractions or replace nulls.
func same_value(a: Variant,b: Variant) -> bool:
    return bool(_semantic_comparator.call("_same",a,b))

func comparison_contract() -> bool:
    var a: Dictionary={"forms":[{"idx":0,"slots":[1,5]}],"chips":{"zero":0},"hp":7,"exp":null}
    var b: Dictionary={"forms":[{"idx":0.0,"slots":[1.0,5.0]}],"chips":{"zero":0.0},"hp":7.0,"exp":null}
    var wrong: Dictionary=b.duplicate(true)
    wrong["hp"]=8.0
    var wrong_fraction: Dictionary=b.duplicate(true)
    wrong_fraction["hp"]=7.25
    var missing: Dictionary=b.duplicate(true)
    missing["chips"].erase("zero")
    var wrong_null: Dictionary=b.duplicate(true)
    wrong_null["exp"]=0
    var wrong_order: Dictionary=b.duplicate(true)
    wrong_order["forms"][0]["slots"].reverse()
    var wrong_type: Dictionary=b.duplicate(true)
    wrong_type["hp"]="7"
    var ok: bool=same_value(a,b) and not same_value(a,wrong) and not same_value(a,wrong_fraction) and not same_value(a,missing) and not same_value(a,wrong_null) and not same_value(a,wrong_order) and not same_value(a,wrong_type)
    print("A11O9E2_COMPARATOR_WITNESS "+JSON.stringify({"ok":ok,"old_direct_equal":a==b,"normalized_equal":same_value(a,b),"reject_changed_hp":not same_value(a,wrong),"reject_fraction":not same_value(a,wrong_fraction),"reject_missing_zero":not same_value(a,missing),"reject_null_default":not same_value(a,wrong_null),"reject_reorder":not same_value(a,wrong_order),"reject_string_number":not same_value(a,wrong_type)}))
    return ok
func check(ok: bool,tag: String,detail: Variant=null) -> bool:
    last=tag
    if not ok:
        finished=true
        push_error("A11O9E_CHECK_FAIL "+tag+" "+JSON.stringify(detail))
        quit(2)
        return false
    count+=1
    print("A11O9E_CHECK_PASS "+tag)
    return true
func watchdog() -> void:
    if not finished:
        push_error("A11O9E_CHECK_FAIL WATCHDOG "+last)
        quit(3)
func _initialize() -> void:
    create_timer(240.0,true,false,true).timeout.connect(watchdog)
    call_deferred("_run")
func finish(marker: String) -> void:
    finished=true
    print(marker)
    quit(0)
func root_path(key: String) -> String:
    return OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_"+key)
func gear(iid: int,cfg: int=221111001,lv: int=3) -> Dictionary:
    return {"m_fabao_inst_id":iid,"m_fabao_id":cfg,"m_level":lv,"m_enchant_level":1,"m_enchant_exp":30,"m_enchant_prop_id1":151,"m_enchant_prop_id2":200,"m_enchant_prop_id3":0}
func plain(iid: int,cfg: int,lv: int) -> Dictionary:
    return {"m_fabao_inst_id":iid,"m_fabao_id":cfg,"m_level":lv}
func fixture() -> Dictionary:
    return {"schema":1,"scope":OldStore.SCOPE,"resources":{"m_money":12345,"m_gold":17,"items":{"7011":2,"7012":1,"7006":4},"chips":{"651101005":0,"651102004":15}},"cards":[{"m_card_id":156502004,"m_card_inst_id":1,"m_level":30,"m_NowHp":7,"m_exp":null,"m_slots":[{"m_slot_idx":0,"m_fabao":gear(101)}]},{"m_card_id":156502005,"m_card_inst_id":2,"m_level":12,"m_NowHp":8,"m_exp":null,"m_slots":[{"m_slot_idx":0,"m_fabao":gear(104)}]}],"bag":[gear(102),gear(103)],"forms":[{"m_form_idx":0,"m_slots":[{"m_pos":0,"m_card_inst_id":1},{"m_pos":5,"m_card_inst_id":2}]}],"capacity":{"m_num_card_slots":2,"m_num_fabao_slots":8},"book":null}
func wire(tx: String,code: int,reply: int,packet: Dictionary) -> Dictionary:
    return {"seq":1,"tx_id":tx,"request_code":code,"dest":122,"response_code":reply,"packet":packet}
func _equipment_wire_ops(w: Dictionary) -> Array:
    return [{"kind":Store.KIND,"wire":w}]
func enhance(tx: String="enhance",host: int=0,cost: int=120,adds: Array=[1,2]) -> Dictionary:
    var w: Dictionary=wire(tx,1058,9002005,{"m_from_card":host>0,"m_card_inst_id":host,"m_fabao_inst_id":102,"m_IsAuto":true})
    w["result"]={"m_cost_money":cost,"m_level_add":adds}
    return w
func develop() -> Dictionary:
    var w: Dictionary=wire("develop",1450,9003530,{"m_from_card":false,"m_card_inst_id":0,"m_fabao_inst_id":102,"m_materials":[{"m_item_id":7011,"m_quantity":2},{"m_item_id":7012,"m_quantity":0},{"m_item_id":7013,"m_quantity":0},{"m_item_id":7014,"m_quantity":0}]})
    w["result"]={"m_final_exp":10,"m_final_level":2}
    w["context"]={"m_cost":20,"m_old_enchant_level":1}
    return w
func reset() -> Dictionary:
    var w: Dictionary=wire("reset",1451,9003531,{"m_from_card":false,"m_card_inst_id":0,"m_fabao_inst_id":102,"m_lock_prop_idx1":0,"m_lock_prop_idx2":-1})
    w["result"]={"m_prop_id1":151,"m_prop_id2":201,"m_prop_id3":152,"m_cost":15}
    return w
func equip(tx: String="equip") -> Dictionary:
    return wire(tx,1056,1,{"m_card_inst_id":1,"m_slot_idx":2,"m_fabao_inst_id":102,"m_from_card_inst_id":0,"m_from_card":false})
func submit(s: RefCounted,r: Dictionary,w: Dictionary) -> Dictionary:
    return s.call("commit",w["tx_id"],_equipment_wire_ops(w),int(r["generation"]),str(r["token"]))
func graph(r: Dictionary) -> Dictionary:
    if not r.get("ok",false) or not r.get("state") is Dictionary: return {}
    var s: Dictionary=r["state"]
    var out: Dictionary=GraphPort.new().call("build_subset",s["cards"],s["bag"],s["forms"])
    if not out.get("ok",false):
        print("A11O9E2_GRAPH_REJECT "+JSON.stringify(out))
    return out
func row(r: Dictionary,iid: int) -> Dictionary:
    return graph(r).get("gear",{}).get(str(iid),{})
func owned(r: Dictionary,iid: int,where: String,host: int=0,slot: int=0) -> bool:
    var loc: Dictionary=row(r,iid).get("location",{})
    return loc.get("where")==where and (where=="BAG" or (loc.get("card")==host and loc.get("slot")==slot))
func raw(r: Dictionary,iid: int) -> Dictionary:
    return row(r,iid).get("observed_row",{})
func money(r: Dictionary) -> int:
    return int(r["state"]["resources"]["m_money"]) if r.get("ok",false) else -1
func intact(r: Dictionary,f: Dictionary) -> bool:
    if not r.get("ok",false) or not r.get("state") is Dictionary:
        print("A11O9E2_INTACT_REJECT NO_VALID_STATE")
        return false
    var s: Dictionary=r["state"]
    var issues: Array=[]
    for k in ["forms","capacity","book"]:
        if not s.has(k) or not f.has(k) or not same_value(s.get(k),f.get(k)):
            issues.append({"field":k,"actual":s.get(k),"expected":f.get(k)})
    if not s.has("book") or s.get("book")!=null:
        issues.append({"field":"book_null_fence","actual":s.get("book")})
    var actual_res: Variant=s.get("resources")
    if not actual_res is Dictionary or not actual_res.has("chips") or not same_value(actual_res.get("chips"),f["resources"]["chips"]):
        issues.append({"field":"resources.chips","actual":actual_res.get("chips") if actual_res is Dictionary else null,"expected":f["resources"]["chips"]})
    var actual_cards: Variant=s.get("cards")
    if not actual_cards is Array or actual_cards.size()!=f["cards"].size():
        issues.append({"field":"cards.count_or_shape"})
    else:
        for i in range(actual_cards.size()):
            if not actual_cards[i] is Dictionary:
                issues.append({"field":"cards.row_shape","row":i})
                continue
            for k in ["m_card_inst_id","m_card_id","m_level","m_NowHp","m_exp"]:
                if not actual_cards[i].has(k) or not f["cards"][i].has(k) or not same_value(actual_cards[i].get(k),f["cards"][i].get(k)):
                    issues.append({"field":k,"row":i,"actual":actual_cards[i].get(k),"expected":f["cards"][i].get(k)})
    if not issues.is_empty():
        print("A11O9E2_INTACT_REJECT "+JSON.stringify(issues))
    return issues.is_empty()
func stable(s: RefCounted,r: Dictionary) -> bool:
    var now: Dictionary=s.call("load_latest")
    return now.get("ok",false) and now["generation"]==r["generation"] and now["token"]==r["token"] and s.call("_same",now["state"],r["state"])
func make(tx: String,rid: int,ids: Array,cfg: int,iid: int,lv: int,slot: int=200,host: int=0) -> Dictionary:
    var code: int=9002006 if host==0 else 9002021
    var w: Dictionary=wire(tx,1059,code,{"m_recipe_id":rid,"m_card_inst_id":[],"m_fabao_inst_id":ids,"m_equipFabao_SlotIdx":slot,"m_fabao_to_card_inst_id":host})
    var gain: Dictionary={"m_type":1,"m_item_id":cfg,"m_item_inst_id":iid,"m_level":lv}
    w["result"]=gain if host==0 else {"m_gain_item":gain,"m_return_item":{"m_gain_items":[{"m_type":2,"m_item_id":7011,"m_item_inst_id":0,"m_level":1}]},"m_equipFabao_SlotIdx":slot,"m_fabao_to_card_inst_id":host}
    return w
func recipe_fixture(mode: String) -> Dictionary:
    var f: Dictionary=fixture()
    f["resources"]["m_money"]=50000
    if mode=="create":
        f["resources"]["items"].merge({"421000001":5,"421000002":5,"421000003":5,"421000004":5,"421111001":1})
    elif mode=="same":
        f["bag"].append_array([plain(301,221111001,20),plain(302,221111001,20)])
    elif mode=="cross":
        f["cards"][0]["m_level"]=50
        f["cards"][0]["m_slots"].append({"m_slot_idx":2,"m_fabao":plain(301,231111201,40)})
        f["resources"]["items"].merge({"441000001":10,"441000002":10,"441000003":10,"441111001":1})
    elif mode=="assistant":
        for i in range(5): f["bag"].append(plain(301+i,237100001,1))
    return f
func recipe_case(mode: String,w: Dictionary,expected_money: int,cfg: int,consumed: Array,host: int=0) -> bool:
    var s: RefCounted=Store.new()
    var f: Dictionary=recipe_fixture(mode)
    if not check(s.call("attach",root_path(mode)) and s.call("acquire"),mode+"_LEASE"): return false
    var g: Dictionary=s.call("genesis",f)
    if not check(g.get("ok",false),mode+"_GENESIS",g): return false
    var bad: Dictionary=w.duplicate(true)
    if host>0: bad["result"]["m_fabao_to_card_inst_id"]=99
    else: bad["result"]["m_item_inst_id"]=101
    if not check(not submit(s,g,bad).get("ok",false) and stable(s,g),mode+"_BAD_ACK_ATOMIC"): return false
    var r: Dictionary=submit(s,g,w)
    if not check(r.get("ok",false) and r.get("published",false) and r["generation"]==2 and money(r)==expected_money and raw(r,401).get("m_fabao_id")==cfg and owned(r,401,"BAG" if host==0 else "EQUIPPED",host,2) and intact(r,f),mode+"_ATOMIC_RECIPE",r): return false
    var gone: bool=true
    for iid in consumed: gone=gone and row(r,int(iid)).is_empty()
    if mode=="create": gone=gone and not r["state"]["resources"]["items"].has("421111001") and not r["state"]["resources"]["items"].has("421000001")
    if mode=="cross": gone=gone and not r["state"]["resources"]["items"].has("441111001") and not r["state"]["resources"]["items"].has("441000001") and r["state"]["resources"]["items"].get("7011")==3
    if not check(gone and s.call("release"),mode+"_CONSERVATION_RELEASE"): return false
    return true
func _run() -> void:
    if OS.get_environment("JN_O9E_MODE")=="REOPEN":
        reopen()
        return
    if OS.get_environment("JN_O9E_MODE")!="SMOKE":
        check(false,"MODE_REQUIRED")
        return
    var record: RefCounted=Record.new()
    var s: RefCounted=Store.new()
    if not check(not s.call("attach","user://") and not s.call("attach",root_path("missing")),"REAL_AND_MISSING_ROOT_DENIED"): return
    if not check(s.call("attach",root_path("main")) and s.call("acquire"),"SOLE_OWNER_LEASE"): return
    var f: Dictionary=fixture()
    var g: Dictionary=s.call("genesis",f)
    if not check(g.get("ok",false) and g["generation"]==1 and money(g)==12345 and comparison_contract() and intact(g,f),"GENESIS",g): return
    if not check(not s.call("commit","wrong",_equipment_wire_ops(enhance()),1,g["token"]).get("ok",false) and stable(s,g),"TX_WIRE_BINDING"): return
    if not check(not s.call("commit","enhance",_equipment_wire_ops(enhance()),0,"").get("ok",false) and stable(s,g),"STALE_CAS"): return
    var mixed: Array=_equipment_wire_ops(enhance())
    mixed.append({"domain":"m_money","delta":-1})
    if not check(not s.call("commit","enhance",mixed,1,g["token"]).get("ok",false) and stable(s,g),"MIXED_UNCERTIFIED_BATCH_DENIED"): return
    if not check(not submit(s,g,enhance("poor",0,99999)).get("ok",false) and stable(s,g),"FAILED_EQUIPMENT_NO_DEBIT"): return
    var r: Dictionary=submit(s,g,enhance())
    var enhance_terms: Dictionary={"ok":r.get("ok",false),"published":r.get("published",false),"generation":r.get("generation")==2,"money":money(r)==12225,"level":same_value(raw(r,102).get("m_level"),6),"intact":intact(r,f),"owner":owned(r,102,"BAG"),"stable":stable(s,r) if r.get("ok",false) else false}
    var enhance_ok: bool=true
    for term in enhance_terms.values(): enhance_ok=enhance_ok and bool(term)
    print("A11O9E2_ENHANCE_WITNESS "+JSON.stringify(enhance_terms))
    if not check(enhance_ok,"ENHANCE_ATOMIC",{"terms":enhance_terms,"result":r}): return
    if not check(r["event_intents"].size()==2 and same_value(r["event_intents"][0],{"kind":"SOURCE_EQUIPMENT_CALLBACKS","events":[{"event":"Event_FabaoList_Changed","arg":102}]}) and same_value(r["event_intents"][1],{"kind":"SHARED_RESOURCE_DELTA","events":["Event_Money_Changed"]}),"TWO_INTENTION_DOMAINS",r): return
    var d: Dictionary=s.call("commit","enhance",_equipment_wire_ops(enhance()),1,g["token"])
    if not check(d.get("duplicate",false) and not d["published"] and d["event_intents"].is_empty() and stable(s,r),"DUPLICATE_NO_DEBIT_NO_INTENTS"): return
    if not check(not submit(s,r,enhance("enhance",0,121)).get("ok",false) and stable(s,r),"TX_ID_CONFLICT"): return
    if not check(not submit(s,r,enhance("wrong_owner",1)).get("ok",false) and stable(s,r),"WRONG_OWNER_DENIED"): return
    r=submit(s,r,develop())
    if not check(r.get("ok",false) and money(r)==12205 and raw(r,102).get("m_enchant_level")==2 and raw(r,102).get("m_enchant_exp")==10 and not r["state"]["resources"]["items"].has("7011"),"DEVELOP_ATOMIC",r): return
    r=submit(s,r,reset())
    if not check(r.get("ok",false) and r["state"]["resources"]["m_gold"]==2 and raw(r,102).get("m_enchant_prop_id2")==201,"RESET_ATOMIC",r): return
    r=submit(s,r,equip())
    if not check(r.get("ok",false) and owned(r,102,"EQUIPPED",1,2) and r["state"]["bag"].size()==1 and raw(r,102).get("m_level")==6,"WEAR_IDENTITY",r): return
    r=submit(s,r,enhance("equipped_enhance",1,100,[1]))
    if not check(r.get("ok",false) and owned(r,102,"EQUIPPED",1,2) and raw(r,102).get("m_level")==7 and money(r)==12105,"EQUIPPED_ENHANCE",r): return
    r=submit(s,r,wire("unequip",1057,1,{"m_card_inst_id":1,"m_slot_idx":2}))
    if not check(r.get("ok",false) and owned(r,102,"BAG") and raw(r,102).get("m_level")==7,"UNEQUIP_IDENTITY",r): return
    r=submit(s,r,equip("reequip"))
    if not check(r.get("ok",false) and owned(r,102,"EQUIPPED",1,2),"REEQUIP",r): return
    r=submit(s,r,wire("unloadall",1077,1,{"m_card_inst_id":1}))
    if not check(r.get("ok",false) and owned(r,101,"BAG") and owned(r,102,"BAG") and owned(r,104,"EQUIPPED",2,0) and r["state"]["cards"][0]["m_slots"].is_empty(),"UNLOAD_ALL",r): return
    r=submit(s,r,wire("sale",1065,1,{"m_fabao_inst_ids":[103]}))
    if not check(r.get("ok",false) and row(r,103).is_empty() and money(r)>12105 and intact(r,f),"SALE_ATOMIC",r): return
    var before_money: int=money(r)
    r=s.call("commit","shared",[{"domain":"m_money","delta":-50}],int(r["generation"]),str(r["token"]))
    if not check(r.get("ok",false) and r["generation"]==11 and money(r)==before_money-50 and owned(r,102,"BAG") and intact(r,f),"SHARED_DEBIT_SAME_JOURNAL",r): return
    if not check(s.call("release"),"MAIN_RELEASE"): return
    var old: RefCounted=OldStore.new()
    if not check(old.call("attach",root_path("main")) and not old.call("load_latest").get("ok",false),"OLD_READER_FAILS_CLOSED"): return
    var cap: RefCounted=Store.new()
    var cap_f: Dictionary=fixture()
    cap_f["capacity"]["m_num_fabao_slots"]=2
    if not check(cap.call("attach",root_path("cap")) and cap.call("acquire"),"CAPACITY_LEASE"): return
    var cap_g: Dictionary=cap.call("genesis",cap_f)
    if not check(cap_g.get("ok",false),"CAPACITY_GENESIS",cap_g): return
    if not check(not submit(cap,cap_g,wire("cap_unload",1057,1,{"m_card_inst_id":1,"m_slot_idx":0})).get("ok",false) and stable(cap,cap_g) and cap.call("release"),"CAPACITY_NO_PARTIAL_TRANSFER"): return
    if not recipe_case("create",make("create",1221111001,[],221111001,401,1),45000,221111001,[]): return
    if not recipe_case("same",make("same",1221111101,[301,302],221111101,401,20),45000,221111101,[301,302]): return
    if not recipe_case("cross",make("cross",1241111001,[301],241111001,401,70,2,1),30000,241111001,[301],1): return
    if not recipe_case("assistant",make("assistant",1237100101,[301,302,303,304,305],237100101,401,1),50000,237100101,[301,302,303,304,305]): return
    if not check(record.get("m_info")==null and not record.call("is_packet_bound") and not r["real_player_bound"] and not r["migration_authorized"] and r["master_blocked"]==14,"MASTER_FENCE"): return
    finish("A11O9E_EQUIPMENT_OWNER_SMOKE_PASS checks=%d master_blocked=14"%count)
func reopen() -> void:
    var s: RefCounted=Store.new()
    if not check(s.call("attach",root_path("main")) and s.call("acquire"),"REOPEN_LEASE"): return
    var r: Dictionary=s.call("load_latest")
    if not check(r.get("ok",false) and r["generation"]==11 and r["transactions"].size()==10 and raw(r,102).get("m_level")==7 and owned(r,102,"BAG") and row(r,103).is_empty() and intact(r,fixture()),"REOPEN_MIXED_CHAIN",r): return
    var dup: Dictionary=s.call("commit","enhance",_equipment_wire_ops(enhance()),1,"")
    if not check(dup.get("duplicate",false) and not dup["published"] and dup["event_intents"].is_empty() and stable(s,r) and s.call("release"),"REOPEN_DUPLICATE",dup): return
    for mode in ["create","same","cross","assistant"]:
        var recipe: RefCounted=Store.new()
        var ok: bool=recipe.call("attach",root_path(mode))
        var p: Dictionary=recipe.call("load_latest") if ok else {}
        if not check(p.get("ok",false) and p["generation"]==2 and not row(p,401).is_empty() and intact(p,recipe_fixture(mode)),"REOPEN_"+mode,p): return
    finish("A11O9E_EQUIPMENT_REOPEN_PASS checks=%d master_blocked=14"%count)
