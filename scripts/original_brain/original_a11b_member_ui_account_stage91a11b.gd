extends "res://scripts/original_brain/original_a10b_unified_equipment_account_stage91a10b.gd"
# Explicit local UI harness only. Reuse A10B store; never touch the real transport.
const A11B_LOGIN_STORE=preload("res://scripts/original_brain/original_signin_card_reward_store_stage91a4.gd")
# R10C-1: shared V218 ledger signin fixture; same contract as the A5 account.
var _pair: Dictionary={}
var _a5_click_busy: bool=false
func _enabled() -> bool:
    return OS.get_environment("JN_O11A11B_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A11A_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O11A11_EXPLICIT_TEST")=="1" and super._enabled()
# Report stage-specific binding reasons without changing the inherited return contract.
func _a14b_bind_fail(reason: String) -> bool:
    if OS.get_environment("JN_O11A14B_EXPLICIT_TEST")=="1": print("A14B1H_BIND_DENIED "+reason)
    return false
func open_ui_test(path: String,fixture: Dictionary) -> bool:
    var root_path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT")
    if root_path.is_empty() or path!=root_path.path_join("JN_A11O9D_o9e_cb_a2_account"): return _a14b_bind_fail("OPEN_PATH_OR_FIXTURE")
    if not open_test_account(path,123): return _a14b_bind_fail("OPEN_TEST_ACCOUNT")
    var generation: int=int(account_view().get("generation",0))
    if generation<47:
        close_account();return _a14b_bind_fail("OPEN_VIEW_GENERATION")
    # R10C-1: optional day-3 signin fixture, validated against the A4 reward row.
    if not fixture.is_empty():
        if fixture.get("month",0)!=11 or fixture.get("day",0)!=3 or not fixture.get("receipt") is Dictionary or not fixture.get("snapshot") is Dictionary or not preview_reward(fixture["receipt"],11,3).get("ok",false):
            close_account();return _a14b_bind_fail("OPEN_SIGNIN_FIXTURE")
        _pair=fixture.duplicate(true)
    return true
func submit_test(tx: String,ops: Array,generation: int,token: String) -> Dictionary:
    # R10C-1: allow the single A4 signin claim through the inherited A4 store; everything else stays blocked.
    if ops.size()==1 and ops[0] is Dictionary and ops[0].get("kind")==A11B_LOGIN_STORE.A4_CLAIM:
        return super.submit_test(tx,ops,generation,token)
    return {"ok":false,"reason":"A11_DIRECT_BLOCKED"}
func _ui_ops(code: int,body: Dictionary,generation: int) -> Array:
    if code not in [1056,1077]: return []
    return [{"kind":"A10B_UNIFIED_EQUIP_ACK_V1","route":"list" if code==1056 else "all","wire":{"tx_id":"A10B_UI_"+str(generation)+"_"+str(code),"request_code":code,"response_code":1,"dest":122,"body":body.duplicate(true),"ack":null}}]
func preview_ui(code: int,body: Dictionary,generation: int,token: String) -> Dictionary:
    if not _enabled() or generation<42: return {"ok":false}
    return preview_test(_ui_ops(code,body,generation),generation,token)
func confirm_ui(code: int,body: Dictionary,generation: int,token: String) -> Dictionary:
    var ops: Array=_ui_ops(code,body,generation)
    if ops.is_empty() or not preview_ui(code,body,generation,token).get("ok",false): return {"ok":false,"reason":"A10D_UI_PRECHECK"}
    return super.submit_test(str(ops[0]["wire"]["tx_id"]),ops,generation,token)

# Same A10B store; distinguish list and drag so drag cannot bypass type checks.
func _drag_ops(body: Dictionary,generation: int) -> Array:
    return [{"kind":"A10B_UNIFIED_EQUIP_ACK_V1","route":"drag","wire":{"tx_id":"A10B_DRAG_UI_"+str(generation),"request_code":1056,"response_code":1,"dest":122,"body":body.duplicate(true),"ack":null}}]
func preview_drag(body: Dictionary,generation: int,token: String) -> Dictionary:
    if not _enabled() or generation<42: return {"ok":false}
    return preview_test(_drag_ops(body,generation),generation,token)
func confirm_drag(body: Dictionary,generation: int,token: String) -> Dictionary:
    if not preview_drag(body,generation,token).get("ok",false): return {"ok":false,"reason":"A10D_DRAG_PRECHECK"}
    var ops: Array=_drag_ops(body,generation)
    return super.submit_test(str(ops[0]["wire"]["tx_id"]),ops,generation,token)

func _bind(path: String,player_id: int,_initial: Dictionary,creating: bool) -> bool:
    if creating or not _enabled() or _store!=null or _busy or player_id!=123: return _a14b_bind_fail("ACCOUNT_PRECONDITION")
    var use_enhance: bool=OS.get_environment("JN_O11A12A_EXPLICIT_TEST")=="1"
    if use_enhance and OS.get_environment("JN_O11A12_EXPLICIT_TEST")!="1": return _a14b_bind_fail("ENHANCE_SCOPE")
    var s: RefCounted=preload("res://scripts/original_brain/original_a12_enhance_store_stage91a12.gd").new() if use_enhance else preload("res://scripts/original_brain/original_a11a_member_store_stage91a11a.gd").new()
    if OS.get_environment("JN_O11A13A_EXPLICIT_TEST")=="1":
        if not use_enhance or OS.get_environment("JN_O11A13_EXPLICIT_TEST")!="1": return _a14b_bind_fail("DEVELOP_SCOPE")
        s=preload("res://scripts/original_brain/original_a13a_develop_ui_store_stage91a13a.gd").new()
    if OS.get_environment("JN_O11A14A_EXPLICIT_TEST")=="1":
        if not use_enhance or OS.get_environment("JN_O11A13A_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O11A13B_EXPLICIT_TEST")!="1": return _a14b_bind_fail("RESET_SCOPE")
        s=preload("res://scripts/original_brain/original_a13b_reset_store_stage91a13b.gd").new()
    var b_mode: bool=OS.get_environment("JN_O11A14B_EXPLICIT_TEST")=="1"
    if b_mode:
        if OS.get_environment("JN_O11A14A_EXPLICIT_TEST")!="1" or not s.has_method("a14b_scope_path"): return _a14b_bind_fail("B_SCOPE_PORT")
        if not s.call("a14b_scope_path",path): return _a14b_bind_fail("B_SCOPE_PATH")
        print("A14B1H_BIND_STEP SCOPE_PATH_PASS")
    if not s.call("attach",path): return _a14b_bind_fail("STORE_ATTACH")
    if b_mode: print("A14B1H_BIND_STEP ATTACH_PASS")
    if not s.call("acquire"): return _a14b_bind_fail("STORE_ACQUIRE")
    if b_mode: print("A14B1H_BIND_STEP ACQUIRE_PASS")
    var h: Dictionary=s.call("load_latest")
    if not h.get("ok",false):
        s.call("release");return _a14b_bind_fail("STORE_LOAD_"+str(h.get("reason","UNKNOWN")))
    if int(h.get("generation",0))<(52 if use_enhance else 47) or int(h["state"]["packet_context"]["m_MyId"])!=player_id:
        s.call("release");return _a14b_bind_fail("HEAD_PLAYER_OR_GENERATION")
    if b_mode: print("A14B1H_BIND_STEP LOAD_PASS generation="+str(int(h["generation"])))
    if OS.get_environment("JN_O11A14A_EXPLICIT_TEST")=="1":
        var generation: int=int(h["generation"])
        if (b_mode and generation<67) or (not b_mode and generation!=67):
            s.call("release");return _a14b_bind_fail("LATEST_GENERATION")
    var b: RefCounted=_project(s,h["state"])
    if b==null:
        s.call("release");return _a14b_bind_fail("MASTER_PROJECT")
    _store=s;_master=b;_head=h.duplicate(true);_fault=false
    if b_mode: print("A14B1H_BIND_STEP MASTER_PROJECT_PASS")
    return true
func _form_ops(src: int,dst: int,generation: int,token: String) -> Array:
    var v: Dictionary=account_view()
    if v.is_empty() or int(v["generation"])!=generation or v["token"]!=token or generation<42: return []
    var body: Dictionary=_store.call("reorder_body",v["state"],0,src,dst)
    if body.is_empty(): return []
    return [{"kind":"A11_FORM_REORDER_ACK_V1","source":src,"target":dst,"wire":{"tx_id":"A10B_FORM_UI_"+str(generation),"request_code":1054,"response_code":1,"dest":122,"body":body,"ack":null}}]
func preview_form(src: int,dst: int,generation: int,token: String) -> Dictionary:
    var ops: Array=_form_ops(src,dst,generation,token)
    return preview_test(ops,generation,token) if not ops.is_empty() else {"ok":false}
func confirm_form(src: int,dst: int,generation: int,token: String) -> Dictionary:
    var ops: Array=_form_ops(src,dst,generation,token)
    if ops.is_empty() or not preview_test(ops,generation,token).get("ok",false): return {"ok":false}
    return super.submit_test(str(ops[0]["wire"]["tx_id"]),ops,generation,token)

func candidates(form_id: int,generation: int,token: String) -> Dictionary:
    var v: Dictionary=account_view()
    if v.is_empty() or int(v["generation"])!=generation or v["token"]!=token: return {}
    return _store.call("candidate_rows",v["state"],form_id).duplicate(true)
func member_ops(selected: Array,generation: int,token: String) -> Array:
    var v: Dictionary=account_view()
    if v.is_empty() or int(v["generation"])!=generation or v["token"]!=token: return []
    if _store.has_method("t5b4_scope") and _store.call("t5b4_scope"):
        if not t5b4_member_entry(): return []
        var expected: Array=[902] if generation==269 else [902,904]
        if not _store.call("_same",selected,expected): return []
    var body: Dictionary=_store.call("member_body",v["state"],0,selected)
    if body.is_empty(): return []
    return [{"kind":"A11A_FORM_MEMBER_ACK_V1","selected":selected.duplicate(true),"wire":{"tx_id":"A10B_MEMBER_"+str(generation),"request_code":1054,"response_code":1,"dest":122,"body":body,"ack":null}}]
func preview_member(selected: Array,generation: int,token: String) -> Dictionary:
    var ops: Array=member_ops(selected,generation,token)
    return preview_test(ops,generation,token) if not ops.is_empty() else {"ok":false}
func confirm_member(selected: Array,generation: int,token: String) -> Dictionary:
    var ops: Array=member_ops(selected,generation,token)
    if ops.is_empty() or not preview_test(ops,generation,token).get("ok",false): return {"ok":false,"reason":"A11B_MEMBER_PRECHECK"}
    return super.submit_test(str(ops[0]["wire"]["tx_id"]),ops,generation,token)

# A12A: explicit UI enhancement, same single writer and A12 response replay.
func enhance_offer(iid: int,generation: int,token: String) -> Dictionary:
    if OS.get_environment("JN_O11A12A_EXPLICIT_TEST")!="1" or _store==null or not _store.has_method("enhancement_offer"): return {}
    var v: Dictionary=account_view()
    if v.is_empty() or int(v["generation"])!=generation or v["token"]!=token: return {}
    return _store.call("enhancement_offer",v["state"],iid).duplicate(true)
func confirm_enhancement(body: Dictionary,ack: Dictionary,generation: int,token: String) -> Dictionary:
    if not body.get("m_fabao_inst_id") is int: return {"ok":false,"reason":"A12A_INSTANCE_TYPE"}
    var q: Dictionary=enhance_offer(int(body["m_fabao_inst_id"]),generation,token)
    if not q.get("allowed",false): return {"ok":false,"reason":"A12A_OFFER"}
    var tx: String="A10B_ENHANCE_"+str(generation)
    var ops: Array=[{"kind":"A12_ENHANCE_ACK_V1","preview_cost":q["cost"],"wire":{"seq":1,"tx_id":tx,"request_code":1058,"response_code":9002005,"dest":122,"packet":body.duplicate(true),"result":ack.duplicate(true)}}]
    if not preview_test(ops,generation,token).get("ok",false): return {"ok":false,"reason":"A12A_ACK_PRECHECK"}
    var _r_dt: Dictionary = super.submit_test(tx,ops,generation,token)
    if _r_dt.get("published", false) or _r_dt.get("ok", false): _dt_record("playAndWinWenZhongAiCaiFight", 1)
    return _r_dt

func runtime_gear(iid: int) -> Dictionary:
    var v: Dictionary=account_view()
    if v.is_empty(): return {}
    var rt: RefCounted=_master.get("_runtime") as RefCounted
    if rt==null: return {}
    var index: RefCounted=rt.get("_live_index") as RefCounted
    var loc: Dictionary=index.call("owner_of_fabao",iid)
    var fb: Dictionary={}
    if loc.get("where")=="BAG": fb=index.call("fabao_by_inst_id",iid).duplicate(true)
    elif loc.get("where")=="EQUIPPED":
        var card: Dictionary=index.call("card_by_inst_id",int(loc["card"]))
        for sl in card.get("m_slots",[]):
            if int(sl["m_slot_idx"])==int(loc["slot"]) and int(sl["m_fabao"]["m_fabao_inst_id"])==iid: fb=sl["m_fabao"].duplicate(true)
    if fb.is_empty(): return {}
    var result: Dictionary={"iid":iid,"fid":fb["m_fabao_id"],"level":fb["m_level"],"power":fb["power"],"location":loc}
    if develop_ui_enabled():
        result["enchant_level"]=fb["m_enchant_level"];result["enchant_exp"]=fb["m_enchant_exp"]
    if OS.get_environment("JN_O11A14A_EXPLICIT_TEST")=="1": result["props"]=[fb["m_enchant_prop_id1"],fb["m_enchant_prop_id2"],fb["m_enchant_prop_id3"]]
    return result

# A13A: only the explicitly provisioned private UI account, never real transport.
func develop_ui_enabled() -> bool:
    return OS.get_environment("JN_O11A13A_EXPLICIT_TEST")=="1" and _store!=null and _store.has_method("a13a_op")
func provision_a13a_test(generation: int,token: String) -> Dictionary:
    if not develop_ui_enabled() or generation!=60: return {"ok":false}
    var ops: Array=[{"kind":"A13A_TEST_SETUP_V1","wire":{"tx_id":"A10B_A13A_SETUP_60"},"level":16,"materials":{"7011":11}}]
    if not preview_test(ops,generation,token).get("ok",false): return {"ok":false}
    return super.submit_test("A10B_A13A_SETUP_60",ops,generation,token)
func develop_ui_offer(iid: int,materials: Array,generation: int,token: String) -> Dictionary:
    if not develop_ui_enabled(): return {}
    var v: Dictionary=account_view()
    if v.is_empty() or int(v["generation"])!=generation or v["token"]!=token or int(v["state"]["packet_context"]["m_level"])<16: return {}
    return _store.call("develop_offer",v["state"],iid,materials).duplicate(true)
func confirm_development(body: Dictionary,ack: Dictionary,generation: int,token: String) -> Dictionary:
    if not body.get("m_fabao_inst_id") is int or not body.get("m_materials") is Array: return {"ok":false}
    var q: Dictionary=develop_ui_offer(int(body["m_fabao_inst_id"]),body["m_materials"],generation,token)
    if q.is_empty(): return {"ok":false}
    var tx: String="A10B_A13_DEVELOP_"+str(generation)
    var ops: Array=[{"kind":"A13_DEVELOP_ACK_V1","wire":{"seq":1,"tx_id":tx,"request_code":1450,"response_code":9003530,"dest":122,"packet":body.duplicate(true),"context":{"m_cost":q["cost"],"m_old_enchant_level":q["old"]},"result":ack.duplicate(true)}}]
    if not preview_test(ops,generation,token).get("ok",false): return {"ok":false}
    var _r_dt: Dictionary = super.submit_test(tx,ops,generation,token)
    if _r_dt.get("published", false) or _r_dt.get("ok", false): _dt_record("playFabaoStrengthen", 1)
    return _r_dt

func develop_ui_props(iid: int) -> Dictionary:
    if not develop_ui_enabled(): return {}
    var v: Dictionary=account_view()
    if v.is_empty(): return {}
    var rt: RefCounted=_master.get("_runtime") as RefCounted
    if rt==null: return {}
    var index: RefCounted=rt.get("_live_index") as RefCounted
    var loc: Dictionary=index.call("owner_of_fabao",iid);var gear_data: Dictionary={}
    if loc.get("where")=="BAG": gear_data=index.call("fabao_by_inst_id",iid).duplicate(true)
    elif loc.get("where")=="EQUIPPED":
        var card: Dictionary=index.call("card_by_inst_id",int(loc["card"]))
        for sl in card.get("m_slots",[]):
            if int(sl["m_slot_idx"])==int(loc["slot"]) and int(sl["m_fabao"]["m_fabao_inst_id"])==iid: gear_data=sl["m_fabao"].duplicate(true)
    if gear_data.is_empty(): return {}
    var result: Dictionary={}
    for i in range(1,4):
        var key: String="m_enchant_prop_id"+str(i)
        if not gear_data.has(key): return {}
        result[key]=gear_data[key]
    return result

# Stage92A: inherited read ports, no new asset writer.
func ui_state() -> Dictionary:
    var v: Dictionary=account_view()
    if v.is_empty(): return {}
    var c: Dictionary=v["state"]["packet_context"]
    return {"step":int(c["m_sign_in_step"]),"signed_in":bool(c["m_signed_in"]),"generation":int(v["generation"]),"token":v["token"],"month":(int(Time.get_date_dict_from_system().get("month",11)) if OS.get_environment("JN_MAINLINE_R4_GM")=="1" else 11),"capacity":int(v["state"]["capacity"]["m_num_card_slots"]),"real_player_bound":false}
func roster_read() -> Dictionary:
    var v: Dictionary=account_view()
    if v.is_empty(): return {"ok":false,"reason":"A4_NOT_ACTIVE"}
    var state: Dictionary=v["state"]
    var master: Dictionary=v["master"]
    if not master.get("cards") is Array or master["cards"].size()!=state["cards"].size(): return {"ok":false,"reason":"A4_ROSTER_COUNT"}
    var by_id: Dictionary={}
    for c in state["cards"]:
        var iid: int=int(c["m_card_inst_id"])
        if by_id.has(iid): return {"ok":false,"reason":"A4_ROSTER_DUPLICATE"}
        by_id[iid]=c
    var seen: Dictionary={}
    var rows: Array=[]
    for c in master["cards"]:
        var iid: int=int(c["m_card_inst_id"])
        if seen.has(iid) or not by_id.has(iid): return {"ok":false,"reason":"A4_ROSTER_ALIAS"}
        for key in ["m_card_id","m_level","m_NowHp","m_exp","m_protected"]:
            if not c.has(key) or c[key]!=by_id[iid][key]: return {"ok":false,"reason":"A4_ROSTER_FIELD"}
        seen[iid]=true
        rows.append(by_id[iid].duplicate(true))
    return {"ok":true,"generation":v["generation"],"token":v["token"],"rows":rows,"authority":"A4_PRIVATE_MASTER_READ_ONLY","real_ui_owner_switched":false,"master_blocked":14}

# R10C-1 signin: read-only row port through the inherited A4 store; no new writer.
func signin_row(month: int,day: int) -> Dictionary:
    var v: Dictionary=account_view()
    if v.is_empty(): return {"ok":false,"reason":"A4_NOT_ACTIVE"}
    return _store.call("signin_row",v["state"],month,day)
func preview_reward(w: Dictionary,month: int,day: int) -> Dictionary:
    var v: Dictionary=account_view()
    if v.is_empty(): return {"ok":false,"reason":"A3C_NOT_ACTIVE"}
    return _store.call("preview_signin",v["state"],w,month,day)
func click_signin(day: int) -> Dictionary:
    var v: Dictionary=account_view()
    if v.is_empty() or day!=3 or _pair.is_empty() or not signin_row(11,day).get("can_take",false): return {"ok":false,"reason":"A5_CLICK_FENCE"}
    _a5_click_busy=true
    # R10C-1: route the single A4 claim through the normal super chain (A11B->A10B->90cb); the inherited A4 store still enforces tx binding and full validation.
    var result: Dictionary=super.submit_test(str(_pair["tx_id"]),[{"kind":A11B_LOGIN_STORE.A4_CLAIM,"wire":_pair}],int(v["generation"]),str(v["token"]))
    _a5_click_busy=false
    if result.get("ok",false) and result.get("published",false): _pair.clear()
    return result
func ui_attributes(iid: int) -> Dictionary:
    return attributes(iid)
func reset_offer(iid: int,locks: Array,confirmed: bool,generation: int,token: String) -> Dictionary:
    var v: Dictionary=account_view()
    if v.is_empty() or int(v["generation"])!=generation or v["token"]!=token: return {}
    return _store.call("reset_offer",v["state"],iid,locks,confirmed).duplicate(true)

# Stage92B2A native reset receipt, same owner and canonical A13B operation.
func reset_ui_enabled() -> bool:
    if not _enabled() or _store==null or not _store.has_method("a14b2a_reset_scope"): return false
    var v: Dictionary=account_view()
    return not v.is_empty() and not v.get("real_player_bound",true) and int(v.get("master_blocked",0))==14 and _store.call("a14b2a_reset_scope",int(v["generation"]))
func confirm_reset_ui(body: Dictionary,ack: Dictionary,confirmed: bool,quote: int,generation: int,token: String) -> Dictionary:
    if not reset_ui_enabled() or not body.get("m_fabao_inst_id") is int: return {"ok":false,"reason":"A14B2A_SCOPE"}
    var locks: Array=[]
    for key in ["m_lock_prop_idx1","m_lock_prop_idx2"]:
        if not body.get(key) is int or int(body[key]) < -1 or int(body[key])>2: return {"ok":false,"reason":"A14B2A_LOCK"}
        if int(body[key])>=0: locks.append(int(body[key]))
    var q: Dictionary=reset_offer(int(body["m_fabao_inst_id"]),locks,confirmed,generation,token)
    if q.is_empty() or not _store.call("_same",q["packet"],body) or int(q["quote"])!=quote or bool(q["orange"])!=confirmed: return {"ok":false,"reason":"A14B2A_OFFER"}
    var tx: String="A10B_A13B_RESET_"+str(generation)
    var ops: Array=[{"kind":"A13B_RESET_ACK_V1","orange_confirmed":confirmed,"quoted_cost":quote,"wire":{"seq":1,"tx_id":tx,"request_code":1451,"response_code":9003531,"dest":122,"packet":body.duplicate(true),"result":ack.duplicate(true)}}]
    var pre: Dictionary=preview_test(ops,generation,token)
    if not pre.get("ok",false): return pre
    var _r_dt: Dictionary = super.submit_test(tx,ops,generation,token)
    if _r_dt.get("published", false) or _r_dt.get("ok", false): _dt_record("playFabaoStrengthen", 1)
    return _r_dt

# One exact private test-stock receipt, no reward protocol or real player grant.
func a14b2b_enabled() -> bool:
    if not _enabled() or _store==null or not _store.has_method("a14b2b_write_scope"): return false
    var v: Dictionary=account_view()
    return not v.is_empty() and not v.get("real_player_bound",true) and int(v.get("master_blocked",0))==14 and _store.call("a14b2b_write_scope",int(v["generation"]))
func provision_a14b2b_test(generation: int,token: String) -> Dictionary:
    if not a14b2b_enabled() or generation!=73: return {"ok":false,"reason":"A14B2B_STOCK_SCOPE"}
    var ops: Array=[{"kind":"A14B2B_TEST_STOCK_V1","wire":{"tx_id":"A10B_A14B2B_STOCK_73"},"materials":{"7011":24}}]
    if not preview_test(ops,generation,token).get("ok",false): return {"ok":false,"reason":"A14B2B_STOCK_PRECHECK"}
    return super.submit_test("A10B_A14B2B_STOCK_73",ops,generation,token)

# Stage92B2C1: use the existing single writer and the old 1059 replay.
func a14b2c_enabled() -> bool:
    if not _enabled() or _store==null or not _store.has_method("a14b2c_scope"): return false
    var v: Dictionary=account_view()
    return not v.is_empty() and not v.get("real_player_bound",true) and int(v.get("master_blocked",0))==14 and _store.call("a14b2c_scope",int(v["generation"]))
func provision_a14b2c_test(generation: int,token: String) -> Dictionary:
    if not a14b2c_enabled() or generation!=80: return {"ok":false,"reason":"B2C_SETUP_SCOPE"}
    var op: Dictionary={"kind":"A14B2C1_TEST_LEVELS_V1","wire":{"tx_id":"A10B_A14B2C1_SETUP_80"},"levels":{"701":20,"705":20}}
    if not preview_test([op],generation,token).get("ok",false): return {"ok":false,"reason":"B2C_SETUP_PRECHECK"}
    return super.submit_test(str(op["wire"]["tx_id"]),[op],generation,token)
func upgrade_ui_offer(packet: Dictionary,generation: int,token: String) -> Dictionary:
    if not a14b2c_enabled(): return {}
    var v: Dictionary=account_view()
    if v.is_empty() or int(v["generation"])!=generation or v["token"]!=token: return {}
    if not _store.call("_integer",packet.get("m_fabao_to_card_inst_id"),0,4294967295): return {}
    if _store.call("_integer",packet.get("m_recipe_id"),1,2147483647) and _store.call("c2b_cross_recipe",int(packet["m_recipe_id"])):
        if not a14b2c2b_enabled(): return {}
        return _store.call("c2b_offer",v["state"],packet).duplicate(true)
    if int(packet["m_fabao_to_card_inst_id"])>0:
        if not a14b2c2a_enabled(): return {}
        return _store.call("c2a_offer",v["state"],packet).duplicate(true)
    return _store.call("b2c_offer",v["state"],packet).duplicate(true)
func confirm_upgrade_ui(packet: Dictionary,response_code: int,ack: Dictionary,generation: int,token: String) -> Dictionary:
    if upgrade_ui_offer(packet,generation,token).is_empty(): return {"ok":false,"reason":"B2C_OFFER"}
    var equipped: bool=int(packet.get("m_fabao_to_card_inst_id",0))>0
    if equipped and response_code!=9002021: return {"ok":false,"reason":"C2A_LONG_ACK_REQUIRED"}
    var cross: bool=_store.call("c2b_cross_recipe",int(packet["m_recipe_id"]))
    var tx: String=("A10B_A14B2C2B_UPGRADE_" if cross else ("A10B_A14B2C2A_UPGRADE_" if equipped else "A10B_A14B2C1_UPGRADE_"))+str(generation)
    var ops: Array=[{"kind":("A14B2C2B_CROSS_UPGRADE_ACK_V1" if cross else ("A14B2C2A_EQUIPPED_UPGRADE_ACK_V1" if equipped else "A14B2C1_BAG_UPGRADE_ACK_V1")),"wire":{"seq":1,"tx_id":tx,"request_code":1059,"response_code":response_code,"dest":122,"packet":packet.duplicate(true),"result":ack.duplicate(true)}}]
    var pre: Dictionary=preview_test(ops,generation,token)
    if not pre.get("ok",false): return pre
    return super.submit_test(tx,ops,generation,token)

func a14b2c2a_enabled() -> bool:
    if not a14b2c_enabled() or not _store.has_method("a14b2c2a_scope"): return false
    return _store.call("a14b2c2a_scope",int(account_view().get("generation",0)))
func provision_a14b2c2a_test(generation: int,token: String) -> Dictionary:
    if not a14b2c2a_enabled() or generation!=82: return {"ok":false,"reason":"C2A_SETUP_SCOPE"}
    var op: Dictionary={"kind":"A14B2C2A_TEST_CONDITIONS_V1","wire":{"tx_id":"A10B_A14B2C2A_SETUP_82"},"level":40,"money_add":10000,"material":{"m_fabao_inst_id":708,"m_fabao_id":231111001,"m_level":40,"m_enchant_level":0,"m_enchant_exp":0,"m_enchant_prop_id1":152,"m_enchant_prop_id2":32,"m_enchant_prop_id3":52}}
    if not preview_test([op],generation,token).get("ok",false): return {"ok":false,"reason":"C2A_SETUP_PRECHECK"}
    return super.submit_test(str(op["wire"]["tx_id"]),[op],generation,token)

func a14b2c2b_enabled() -> bool:
    if not a14b2c2a_enabled() or not _store.has_method("a14b2c2b_scope"): return false
    return _store.call("a14b2c2b_scope",int(account_view().get("generation",0)))
func provision_a14b2c2b_test(generation: int,token: String) -> Dictionary:
    if not a14b2c2b_enabled() or generation!=84: return {"ok":false,"reason":"C2B_SETUP_SCOPE"}
    var op: Dictionary={"kind":"A14B2C2B_TEST_CONDITIONS_V1","wire":{"tx_id":"A10B_A14B2C2B_SETUP_84"},"money_add":20000,"levels":{"707":20},"items":{"431111001":2,"431000001":10,"431000002":10,"431000003":10},"equipped":{"m_fabao_inst_id":710,"m_fabao_id":221111101,"m_level":20,"m_enchant_level":0,"m_enchant_exp":0,"m_enchant_prop_id1":151,"m_enchant_prop_id2":31,"m_enchant_prop_id3":51}}
    if not preview_test([op],generation,token).get("ok",false): return {"ok":false,"reason":"C2B_SETUP_PRECHECK"}
    return super.submit_test(str(op["wire"]["tx_id"]),[op],generation,token)

func a14b2d1_enabled() -> bool:
    if not a14b2c2b_enabled() or not _store.has_method("a14b2d1_scope"): return false
    return _store.call("a14b2d1_scope",int(account_view().get("generation",0)))
func sale_ui_offer(packet: Dictionary,confirmed: bool,generation: int,token: String) -> Dictionary:
    if not a14b2d1_enabled(): return {}
    var v: Dictionary=account_view()
    if v.is_empty() or int(v["generation"])!=generation or v["token"]!=token: return {}
    return _store.call("d1_sale_offer",v["state"],packet,confirmed).duplicate(true)
func confirm_sale_ui(packet: Dictionary,confirmed: bool,generation: int,token: String) -> Dictionary:
    if sale_ui_offer(packet,confirmed,generation,token).is_empty(): return {"ok":false,"reason":"D1_OFFER"}
    var tx: String="A10B_A14B2D1_SALE_"+str(generation)
    var ops: Array=[{"kind":"A14B2D1_SALE_ACK_V1","confirmed":confirmed,"wire":{"seq":1,"tx_id":tx,"request_code":1065,"response_code":1,"dest":122,"packet":packet.duplicate(true)}}]
    var pre: Dictionary=preview_test(ops,generation,token)
    if not pre.get("ok",false): return pre
    return super.submit_test(tx,ops,generation,token)

func a14b2d2_enabled() -> bool:
    if not a14b2d1_enabled() or not _store.has_method("a14b2d2_scope"): return false
    return _store.call("a14b2d2_scope",int(account_view().get("generation",0)))
func provision_a14b2d2_test(generation: int,token: String) -> Dictionary:
    if not a14b2d2_enabled() or generation!=89: return {"ok":false,"reason":"D2_SETUP_SCOPE"}
    var op: Dictionary={"kind":"A14B2D2_TEST_RESEARCH_CONDITIONS_V1","wire":{"tx_id":"A10B_A14B2D2_SETUP_89"},"money_add":5000,"items":{"421111001":1,"421000001":5,"421000002":5,"421000003":5,"421000004":5}}
    if not preview_test([op],generation,token).get("ok",false): return {"ok":false,"reason":"D2_SETUP_PRECHECK"}
    return super.submit_test(str(op["wire"]["tx_id"]),[op],generation,token)
func research_ui_offer(packet: Dictionary,generation: int,token: String) -> Dictionary:
    if not a14b2d2_enabled(): return {}
    var v: Dictionary=account_view()
    if v.is_empty() or int(v["generation"])!=generation or v["token"]!=token: return {}
    return _store.call("d2_offer",v["state"],packet).duplicate(true)
func confirm_research_ui(packet: Dictionary,ack: Dictionary,generation: int,token: String) -> Dictionary:
    if research_ui_offer(packet,generation,token).is_empty(): return {"ok":false,"reason":"D2_OFFER"}
    var tx: String="A10B_A14B2D2_RESEARCH_"+str(generation)
    var ops: Array=[{"kind":"A14B2D2_RESEARCH_ACK_V1","wire":{"seq":1,"tx_id":tx,"request_code":1059,"response_code":9002006,"dest":122,"packet":packet.duplicate(true),"result":ack.duplicate(true)}}]
    var pre: Dictionary=preview_test(ops,generation,token)
    if not pre.get("ok",false): return pre
    return super.submit_test(tx,ops,generation,token)

func a14b2d3b1_enabled() -> bool:
    if not a14b2d2_enabled() or not _store.has_method("a14b2d3b1_scope"): return false
    return _store.call("a14b2d3b1_scope",int(account_view().get("generation",0)))
func assistant_sale_offer(packet: Dictionary,generation: int,token: String) -> Dictionary:
    if not a14b2d3b1_enabled(): return {}
    var v: Dictionary=account_view()
    if v.is_empty() or int(v["generation"])!=generation or v["token"]!=token: return {}
    return _store.call("d3b1_sale_offer",v["state"],packet).duplicate(true)
func confirm_assistant_sale(packet: Dictionary,generation: int,token: String) -> Dictionary:
    if assistant_sale_offer(packet,generation,token).is_empty(): return {"ok":false,"reason":"D3B1_OFFER"}
    var tx: String="A10B_A14B2D3B1_SALE_"+str(generation)
    var ops: Array=[{"kind":"A14B2D3B1_ASSISTANT_SALE_ACK_V1","wire":{"seq":1,"tx_id":tx,"request_code":1065,"response_code":1,"dest":122,"packet":packet.duplicate(true)}}]
    var pre: Dictionary=preview_test(ops,generation,token)
    if not pre.get("ok",false): return pre
    return super.submit_test(tx,ops,generation,token)

func a14b2d3b2_enabled() -> bool:
    if not a14b2d3b1_enabled(): return false
    return _store.call("a14b2d3b2_scope",int(account_view().get("generation",0)))
func provision_a14b2d3b2_test(generation: int,token: String) -> Dictionary:
    if not a14b2d3b2_enabled() or generation!=92: return {"ok":false,"reason":"D3B2_SETUP_SCOPE"}
    var op: Dictionary={"kind":"A14B2D3B2_TEST_ASSISTANT_MATERIALS_V1","wire":{"tx_id":"A10B_A14B2D3B2_SETUP_92"},"ids":[714,715,716,717]}
    if not preview_test([op],generation,token).get("ok",false): return {"ok":false,"reason":"D3B2_SETUP_PRECHECK"}
    return super.submit_test(str(op["wire"]["tx_id"]),[op],generation,token)
func assistant_upgrade_offer(packet: Dictionary,generation: int,token: String) -> Dictionary:
    if not a14b2d3b2_enabled(): return {}
    var v: Dictionary=account_view()
    if v.is_empty() or int(v["generation"])!=generation or v["token"]!=token: return {}
    if a14b2d3b3_enabled(): return _store.call("d3b3_offer",v["state"],packet).duplicate(true)
    return _store.call("d3b2_offer",v["state"],packet).duplicate(true)
func confirm_assistant_upgrade(packet: Dictionary,ack: Dictionary,generation: int,token: String) -> Dictionary:
    if assistant_upgrade_offer(packet,generation,token).is_empty(): return {"ok":false,"reason":"D3B2_OFFER"}
    if a14b2d3b3_enabled():
        var tx3: String="A10B_A14B2D3B3_UPGRADE_"+str(generation)
        var code: int=9002021 if int(packet.get("m_fabao_to_card_inst_id",0))>0 else 9002006
        var kind3: String="A14B2D3B3_ASSISTANT_UPGRADE_ACK_V2" if generation>=98 else "A14B2D3B3_ASSISTANT_UPGRADE_ACK_V1"
        var ops3: Array=[{"kind":kind3,"wire":{"seq":1,"tx_id":tx3,"request_code":1059,"response_code":code,"dest":122,"packet":packet.duplicate(true),"result":ack.duplicate(true)}}]
        var pre3: Dictionary=preview_test(ops3,generation,token)
        if not pre3.get("ok",false): return pre3
        return super.submit_test(tx3,ops3,generation,token)
    var tx: String="A10B_A14B2D3B2_UPGRADE_"+str(generation)
    var ops: Array=[{"kind":"A14B2D3B2_ASSISTANT_UPGRADE_ACK_V1","wire":{"seq":1,"tx_id":tx,"request_code":1059,"response_code":9002006,"dest":122,"packet":packet.duplicate(true),"result":ack.duplicate(true)}}]
    var pre: Dictionary=preview_test(ops,generation,token)
    if not pre.get("ok",false): return pre
    return super.submit_test(tx,ops,generation,token)

func a14b2d3b3_enabled() -> bool:
    if not a14b2d3b2_enabled(): return false
    return _store.call("a14b2d3b3_scope",int(account_view().get("generation",0)))
func provision_a14b2d3b3_test(generation: int,token: String) -> Dictionary:
    if not a14b2d3b3_enabled() or generation!=94: return {"ok":false,"reason":"D3B3_SETUP_SCOPE"}
    var op: Dictionary={"kind":"A14B2D3B3_TEST_ASSISTANT_CONDITIONS_V1","wire":{"tx_id":"A10B_A14B2D3B3_SETUP_94"},"move":718,"host":901,"slot":5,"bag":[{"m_fabao_inst_id":719,"m_fabao_id":237300001,"m_level":1,"m_enchant_level":0,"m_enchant_exp":0,"m_enchant_prop_id1":600,"m_enchant_prop_id2":0,"m_enchant_prop_id3":0},{"m_fabao_inst_id":720,"m_fabao_id":237300001,"m_level":1,"m_enchant_level":0,"m_enchant_exp":0,"m_enchant_prop_id1":600,"m_enchant_prop_id2":0,"m_enchant_prop_id3":0},{"m_fabao_inst_id":721,"m_fabao_id":237300001,"m_level":1,"m_enchant_level":0,"m_enchant_exp":0,"m_enchant_prop_id1":600,"m_enchant_prop_id2":0,"m_enchant_prop_id3":0},{"m_fabao_inst_id":722,"m_fabao_id":237300001,"m_level":1,"m_enchant_level":0,"m_enchant_exp":0,"m_enchant_prop_id1":600,"m_enchant_prop_id2":0,"m_enchant_prop_id3":0},{"m_fabao_inst_id":723,"m_fabao_id":237300901,"m_level":1,"m_enchant_level":0,"m_enchant_exp":0,"m_enchant_prop_id1":609,"m_enchant_prop_id2":0,"m_enchant_prop_id3":0}],"items":{"441000005":2}}
    var pre: Dictionary=preview_test([op],generation,token)
    if not pre.get("ok",false): return pre
    return super.submit_test(str(op["wire"]["tx_id"]),[op],generation,token)

func correct_c1h2_assistant_gain(generation: int,token: String) -> Dictionary:
    if not a14b2d3b3_enabled() or generation!=97: return {"ok":false,"reason":"C1H2_REPAIR_SCOPE"}
    var op: Dictionary={"kind":"A14C1H2_ASSISTANT_GAIN_INIT_CORRECTION_V1","wire":{"tx_id":"A10B_A14C1H2_GAIN_INIT_97"},"ids":[724,725]}
    var pre: Dictionary=preview_test([op],generation,token)
    if not pre.get("ok",false): return pre
    return super.submit_test(str(op["wire"]["tx_id"]),[op],generation,token)

# Scoped local receipt port. No network, no EatCard renderer yet.
var _growth93_pending: Dictionary={}
func growth93_enabled() -> bool:
    return _store!=null and _store.call("growth93_scope",int(account_view().get("generation",0)))
func provision_growth93_test(generation: int,token: String) -> Dictionary:
    if not growth93_enabled() or generation!=99: return {"ok":false,"reason":"93B1_SETUP_SCOPE"}
    var op: Dictionary={"kind":"STAGE93B1_TEST_FODDER_V1","wire":{"tx_id":"A10B_93B1_SETUP_99"},"cards":[{"m_card_inst_id":906,"m_card_id":111101001,"m_level":1,"m_exp":0,"m_bt_level":0,"m_protected":false,"m_NowHp":84,"m_NowMaxHp":84,"m_NowDamagedState":0,"m_slots":[]},{"m_card_inst_id":907,"m_card_id":121101001,"m_level":1,"m_exp":0,"m_bt_level":0,"m_protected":false,"m_NowHp":84,"m_NowMaxHp":84,"m_NowDamagedState":0,"m_slots":[]}]}
    var pre: Dictionary=preview_test([op],generation,token)
    if not pre.get("ok",false): return pre
    return super.submit_test(str(op["wire"]["tx_id"]),[op],generation,token)
func growth93_quote(packet: Dictionary,generation: int,token: String) -> Dictionary:
    if not growth93_enabled(): return {}
    var v: Dictionary=account_view()
    if int(v.get("generation",0))!=generation or v.get("token")!=token or generation!=100: return {}
    return _store.call("growth93_offer",v["state"],packet).duplicate(true)
func growth93_issue(packet: Dictionary,generation: int,token: String) -> Dictionary:
    if not _growth93_pending.is_empty() or not packet.get("m_target_card_inst_id") is Array or packet["m_target_card_inst_id"].size()!=2: return {}
    var quote: Dictionary=growth93_quote(packet,generation,token)
    if quote.is_empty(): return {}
    _growth93_pending={"ticket":Crypto.new().generate_random_bytes(16).hex_encode(),"request_code":1055,"dest":122,"packet":packet.duplicate(true),"generation":generation,"token":token,"quote":quote}
    return _growth93_pending.duplicate(true)
func growth93_accept(ticket: String,request_code: int,dest: int,response_code: int,body: Dictionary) -> Dictionary:
    if _growth93_pending.is_empty() or _growth93_pending.get("ticket")!=ticket or request_code!=1055 or dest!=122: return {"ok":false,"reason":"93B1_CORRELATION"}
    if response_code==2:
        _growth93_pending.clear();return {"ok":false,"reason":"93B1_REMOTE_NG"}
    if response_code!=9002010: return {"ok":false,"reason":"93B1_CODE"}
    var p: Dictionary=_growth93_pending.duplicate(true)
    var tx: String="A10B_93B1_EAT_100"
    var op: Dictionary={"kind":"STAGE93B1_EATCARD_ACK_V1","wire":{"tx_id":tx,"request_code":request_code,"response_code":response_code,"dest":dest,"packet":p["packet"],"result":body.duplicate(true)}}
    var pre: Dictionary=preview_test([op],int(p["generation"]),str(p["token"]))
    if not pre.get("ok",false): return pre
    var r: Dictionary=super.submit_test(tx,[op],int(p["generation"]),str(p["token"]))
    if r.get("published",false): _growth93_pending.clear()
    var _dt_g: Dictionary = r
    if _dt_g.get("published", false) or _dt_g.get("ok", false): _dt_record("playAndWinWenWangFangXianFight", 1)
    return _dt_g

func close_account() -> bool:
    var ok: bool=super.close_account()
    if ok:
        _growth93_pending.clear()
        _t5b2_pending.clear()
        _growth93_d4_pending.clear()
        _magic93_i_pending.clear()
        _magic93_j_pending.clear()
    return ok

# Stage93C1 explicit private 1164/1 empty receipt port, independent of EatCard.
var _evolve93_pending: Dictionary={}
func evolve93_enabled() -> bool:
    return _store!=null and (_store.call("evolve93_scope",int(account_view().get("generation",0))) or _store.call("evolve93_c3_scope",int(account_view().get("generation",0))))
func provision_evolve93_test(generation: int,token: String) -> Dictionary:
    if not evolve93_enabled() or generation!=101: return {"ok":false,"reason":"93C1_SETUP_SCOPE"}
    var op: Dictionary={"kind":"STAGE93C1_TEST_EVOLVE_STOCK_V1","wire":{"tx_id":"A10B_93C1_SETUP_101"},"card":{"m_NowDamagedState":0.0,"m_NowHp":597,"m_NowMaxHp":597,"m_bt_level":0.0,"m_card_id":156502004.0,"m_card_inst_id":908,"m_exp":0,"m_level":1,"m_protected":false,"m_slots":[]},"money":3000,"items":{"351000001":5,"351000002":5,"351000003":5,"351000004":5}}
    var pre: Dictionary=preview_test([op],generation,token)
    if not pre.get("ok",false): return pre
    return super.submit_test(str(op["wire"]["tx_id"]),[op],generation,token)
func evolve93_quote(packet: Dictionary,generation: int,token: String) -> Dictionary:
    if not evolve93_enabled(): return {}
    var v: Dictionary=account_view()
    if int(v.get("generation",0))!=generation or v.get("token")!=token: return {}
    if generation==102: return _store.call("evolve93_offer",v["state"],packet).duplicate(true)
    var spec: Dictionary=evolve93_c3_spec(generation)
    if spec.is_empty() or not _store.call("_same",packet,spec["op"]["wire"]["packet"]): return {}
    return _store.call("evolve93_c3_offer",v["state"],packet).duplicate(true)
func evolve93_issue(packet: Dictionary,generation: int,token: String) -> Dictionary:
    if not _evolve93_pending.is_empty(): return {}
    var quote: Dictionary=evolve93_quote(packet,generation,token)
    if quote.is_empty(): return {}
    _evolve93_pending={"ticket":Crypto.new().generate_random_bytes(16).hex_encode(),"request_code":1164,"dest":122,"packet":packet.duplicate(true),"generation":generation,"token":token,"quote":quote}
    return _evolve93_pending.duplicate(true)
func evolve93_accept(ticket: String,request_code: int,dest: int,response_code: int,body: Variant) -> Dictionary:
    if _evolve93_pending.is_empty() or _evolve93_pending.get("ticket")!=ticket or request_code!=1164 or dest!=122: return {"ok":false,"reason":"93C1_CORRELATION"}
    if response_code==2:
        _evolve93_pending.clear();return {"ok":false,"reason":"93C1_REMOTE_NG"}
    if response_code!=1 or body!=null: return {"ok":false,"reason":"93C1_CODE_BODY"}
    var p: Dictionary=_evolve93_pending.duplicate(true)
    var tx: String="A10B_93C1_EVOLVE_102"
    var op: Dictionary={"kind":"STAGE93C1_EVOLVE_ACK_V1","wire":{"tx_id":tx,"request_code":request_code,"response_code":response_code,"dest":dest,"packet":p["packet"],"result":body}}
    if int(p["generation"])!=102:
        var spec: Dictionary=evolve93_c3_spec(int(p["generation"]))
        if spec.is_empty(): return {"ok":false,"reason":"93C3_SCOPE"}
        tx=str(spec["op"]["wire"]["tx_id"])
        op["kind"]="STAGE93C3_EVOLVE_ACK_V1";op["wire"]["tx_id"]=tx
    var pre: Dictionary=preview_test([op],int(p["generation"]),str(p["token"]))
    if not pre.get("ok",false): return pre
    var r: Dictionary=super.submit_test(tx,[op],int(p["generation"]),str(p["token"]))
    if r.get("published",false): _evolve93_pending.clear()
    var _dt_g: Dictionary = r
    if _dt_g.get("published", false) or _dt_g.get("ok", false): _dt_record("playAndWinWenWangFangXianFight", 1)
    return _dt_g

func evolve93_c3_spec(generation: int) -> Dictionary:
    if _store==null or not _store.call("evolve93_c3_scope",generation) or int(account_view().get("generation",0))!=generation: return {}
    return _store.call("evolve93_c3_spec",generation)
func provision_evolve93_c3_test(generation: int,token: String) -> Dictionary:
    if _store==null or not _store.call("evolve93_c3_scope",generation): return {"ok":false,"reason":"93C3_SETUP_SCOPE"}
    var op: Dictionary=_store.call("evolve93_c3_setup",generation)
    if op.is_empty(): return {"ok":false,"reason":"93C3_SETUP_GENERATION"}
    var pre: Dictionary=preview_test([op],generation,token)
    if not pre.get("ok",false): return pre
    return super.submit_test(str(op["wire"]["tx_id"]),[op],generation,token)

# Engagement has a separate receipt port; never route it through the ordinary material picker.
var _marry93_d1_pending: Dictionary={}
func provision_marry93_d1_test(generation: int,token: String) -> Dictionary:
    if _store==null or generation!=119 or not _store.call("marry93_d1_scope",generation): return {"ok":false,"reason":"93D1_SETUP_SCOPE"}
    var op: Dictionary=_store.call("marry93_d1_setup")
    var pre: Dictionary=preview_test([op],generation,token)
    if not pre.get("ok",false): return pre
    return super.submit_test(str(op["wire"]["tx_id"]),[op],generation,token)
func marry93_d1_quote(packet: Dictionary,generation: int,token: String) -> Dictionary:
    if _store==null or generation!=120 or not _store.call("marry93_d1_scope",generation): return {}
    var v: Dictionary=account_view()
    if int(v.get("generation",0))!=generation or v.get("token")!=token: return {}
    return _store.call("marry93_d1_offer",v["state"],packet).duplicate(true)
func marry93_d1_issue(packet: Dictionary,generation: int,token: String) -> Dictionary:
    if not _marry93_d1_pending.is_empty(): return {}
    var quote: Dictionary=marry93_d1_quote(packet,generation,token)
    if quote.is_empty(): return {}
    _marry93_d1_pending={"ticket":Crypto.new().generate_random_bytes(16).hex_encode(),"request_code":1164,"dest":122,"packet":packet.duplicate(true),"generation":generation,"token":token,"quote":quote}
    return _marry93_d1_pending.duplicate(true)
func marry93_d1_accept(ticket: String,request_code: int,dest: int,response_code: int,body: Variant) -> Dictionary:
    if _marry93_d1_pending.is_empty() or _marry93_d1_pending.get("ticket")!=ticket or request_code!=1164 or dest!=122: return {"ok":false,"reason":"93D1_CORRELATION"}
    if response_code==2:
        _marry93_d1_pending.clear();return {"ok":false,"reason":"93D1_REMOTE_NG"}
    if response_code!=1 or body!=null: return {"ok":false,"reason":"93D1_CODE_BODY"}
    var p: Dictionary=_marry93_d1_pending.duplicate(true)
    var tx: String="A10B_93D1_MARRY_120"
    var op: Dictionary={"kind":"STAGE93D1_ENGAGEMENT_ACK_V1","wire":{"tx_id":tx,"request_code":request_code,"response_code":response_code,"dest":dest,"packet":p["packet"],"result":body}}
    var pre: Dictionary=preview_test([op],int(p["generation"]),str(p["token"]))
    if not pre.get("ok",false): return pre
    var r: Dictionary=super.submit_test(tx,[op],int(p["generation"]),str(p["token"]))
    if r.get("published",false): _marry93_d1_pending.clear()
    return r

# Wedding has a separate receipt port; never route it through the ordinary material picker.
var _marry93_d2_pending: Dictionary={}
func provision_marry93_d2_test(generation: int,token: String) -> Dictionary:
    if _store==null or generation!=139 or not _store.call("marry93_d2_scope",generation): return {"ok":false,"reason":"93D2_SETUP_SCOPE"}
    var op: Dictionary=_store.call("marry93_d2_setup")
    var pre: Dictionary=preview_test([op],generation,token)
    if not pre.get("ok",false): return pre
    return super.submit_test(str(op["wire"]["tx_id"]),[op],generation,token)
func marry93_d2_quote(packet: Dictionary,generation: int,token: String) -> Dictionary:
    if _store==null or generation!=140 or not _store.call("marry93_d2_scope",generation): return {}
    var v: Dictionary=account_view()
    if int(v.get("generation",0))!=generation or v.get("token")!=token: return {}
    return _store.call("marry93_d2_offer",v["state"],packet).duplicate(true)
func marry93_d2_issue(packet: Dictionary,generation: int,token: String) -> Dictionary:
    if not _marry93_d2_pending.is_empty(): return {}
    var quote: Dictionary=marry93_d2_quote(packet,generation,token)
    if quote.is_empty(): return {}
    _marry93_d2_pending={"ticket":Crypto.new().generate_random_bytes(16).hex_encode(),"request_code":1164,"dest":122,"packet":packet.duplicate(true),"generation":generation,"token":token,"quote":quote}
    return _marry93_d2_pending.duplicate(true)
func marry93_d2_accept(ticket: String,request_code: int,dest: int,response_code: int,body: Variant) -> Dictionary:
    if _marry93_d2_pending.is_empty() or _marry93_d2_pending.get("ticket")!=ticket or request_code!=1164 or dest!=122: return {"ok":false,"reason":"93D2_CORRELATION"}
    if response_code==2:
        _marry93_d2_pending.clear();return {"ok":false,"reason":"93D2_REMOTE_NG"}
    if response_code!=1 or body!=null: return {"ok":false,"reason":"93D2_CODE_BODY"}
    var p: Dictionary=_marry93_d2_pending.duplicate(true)
    var tx: String="A10B_93D2_MARRY_140"
    var op: Dictionary={"kind":"STAGE93D2_WEDDING_ACK_V1","wire":{"tx_id":tx,"request_code":request_code,"response_code":response_code,"dest":dest,"packet":p["packet"],"result":body}}
    var pre: Dictionary=preview_test([op],int(p["generation"]),str(p["token"]))
    if not pre.get("ok",false): return pre
    var r: Dictionary=super.submit_test(tx,[op],int(p["generation"]),str(p["token"]))
    if r.get("published",false): _marry93_d2_pending.clear()
    return r

# Generic private 1164 receipt port. Never grants real transport or generic fixture writes.
var _growth93_d4_pending: Dictionary={}
func growth93_d4_spec(iid: int) -> Dictionary:
    if _store==null: return {}
    var h: Dictionary=account_view()
    if not _store.call("growth93_d4_scope",int(h.get("generation",0))): return {}
    for card in h["state"]["cards"]:
        if int(card["m_card_inst_id"])==iid: return _store.call("growth93_d4_spec",int(card["m_card_id"]))
    return {}
func growth93_d4_quote(packet: Dictionary,generation: int,token: String) -> Dictionary:
    if _store==null or not _store.call("growth93_d4_scope",generation): return {}
    var h: Dictionary=account_view()
    if int(h.get("generation",0))!=generation or h.get("token")!=token: return {}
    if _store.call("t5b3d_scope") and generation>=251:
        var wedding_step: Dictionary=_store.call("t5b3d_step",generation)
        if wedding_step.is_empty() or generation!=int(wedding_step["gen"])+1 or not _store.call("_same",packet,wedding_step["packet"]): return {}
    elif _store.call("t5b3c_scope") and generation>=213:
        var step: Dictionary=_store.call("t5b3c_step",generation)
        if step.is_empty() or generation!=int(step["gen"])+1 or not _store.call("_same",packet,step["packet"]): return {}
    elif _store.call("t5b3b_scope") and generation>=211 and (generation!=212 or not _store.call("_same",packet,_store.call("t5b3b_packet"))): return {}
    return _store.call("growth93_d4_offer",h["state"],packet).duplicate(true)
func growth93_d4_issue(packet: Dictionary,generation: int,token: String) -> Dictionary:
    if not _growth93_d4_pending.is_empty(): return {}
    var q: Dictionary=growth93_d4_quote(packet,generation,token)
    if q.is_empty(): return {}
    _growth93_d4_pending={"ticket":Crypto.new().generate_random_bytes(16).hex_encode(),"request_code":1164,"dest":122,"packet":packet.duplicate(true),"generation":generation,"token":token,"quote":q}
    return _growth93_d4_pending.duplicate(true)
func growth93_d4_accept(ticket: String,request_code: int,dest: int,response_code: int,body: Variant) -> Dictionary:
    if _growth93_d4_pending.is_empty() or _growth93_d4_pending.get("ticket")!=ticket or request_code!=1164 or dest!=122: return {"ok":false,"reason":"93D4_CORRELATION"}
    if response_code==2:
        _growth93_d4_pending.clear();return {"ok":false,"reason":"93D4_REMOTE_NG"}
    if response_code!=1 or body!=null: return {"ok":false,"reason":"93D4_CODE_BODY"}
    var p: Dictionary=_growth93_d4_pending.duplicate(true)
    var tx: String="A10B_93D4_GROW_"+str(int(p["generation"]))
    if _store.call("t5b3d_scope") and int(p["generation"])>=252: tx="A10B_T5B3D_GROW_"+str(int(p["generation"]))
    elif _store.call("t5b3c_scope") and int(p["generation"])>=213: tx="A10B_T5B3C_GROW_"+str(int(p["generation"]))
    elif _store.call("t5b3b_scope"): tx="A10B_T5B3B_GROW_"+str(int(p["generation"]))
    var op: Dictionary={"kind":"STAGE93D4_GROWTH_ACK_V1","wire":{"tx_id":tx,"request_code":request_code,"response_code":response_code,"dest":dest,"packet":p["packet"],"result":body}}
    var pre: Dictionary=preview_test([op],int(p["generation"]),str(p["token"]))
    if not pre.get("ok",false): return pre
    var r: Dictionary=super.submit_test(tx,[op],int(p["generation"]),str(p["token"]))
    if r.get("published",false): _growth93_d4_pending.clear()
    var _dt_g: Dictionary = r
    if _dt_g.get("published", false) or _dt_g.get("ok", false): _dt_record("playAndWinWenWangFangXianFight", 1)
    return _dt_g
func growth93_d4_provision_test(tx: String,generation: int,token: String) -> Dictionary:
    if _store==null or not _store.call("growth93_d4_scope",generation): return {"ok":false,"reason":"93D4_STOCK_SCOPE"}
    var op: Dictionary=_store.call("growth93_d4_setup",tx)
    if op.is_empty() or not _store.call("growth93_d4_binding",tx,op,generation+1): return {"ok":false,"reason":"93D4_STOCK_BINDING"}
    var pre: Dictionary=preview_test([op],generation,token)
    if not pre.get("ok",false): return pre
    return super.submit_test(tx,[op],generation,token)

# Scoped private hatch begin port. Receipt fields are authoritative, not generated by client.
var _hatch93_e_pending: Dictionary={}
func hatch93_e_provision_test(generation: int,token: String) -> Dictionary:
    if _store==null or generation!=159 or not _store.call("hatch93_e_scope",generation): return {"ok":false,"reason":"93D6E_STOCK_SCOPE"}
    var tx: String="A10B_93D6E_SETUP_159"
    var op: Dictionary={"kind":"STAGE93D6E_TEST_HATCH_STOCK_V1","wire":{"tx_id":tx}}
    var pre: Dictionary=preview_test([op],generation,token)
    if not pre.get("ok",false): return pre
    return super.submit_test(tx,[op],generation,token)
func hatch93_e_quote(packet: Dictionary,generation: int,token: String) -> Dictionary:
    if _store==null or not _store.call("hatch93_e_scope",generation): return {}
    var h: Dictionary=account_view()
    if int(h.get("generation",0))!=generation or h.get("token")!=token: return {}
    return _store.call("hatch93_e_offer",h["state"],packet)
func hatch93_e_issue(packet: Dictionary,generation: int,token: String) -> Dictionary:
    if not _hatch93_e_pending.is_empty() or hatch93_e_quote(packet,generation,token).is_empty(): return {}
    _hatch93_e_pending={"ticket":Crypto.new().generate_random_bytes(16).hex_encode(),"request_code":2001,"dest":122,"packet":packet.duplicate(true),"generation":generation,"token":token}
    return _hatch93_e_pending.duplicate(true)
func hatch93_e_accept(ticket: String,request_code: int,dest: int,response_code: int,body: Variant) -> Dictionary:
    if _hatch93_e_pending.is_empty() or _hatch93_e_pending.get("ticket")!=ticket or request_code!=2001 or dest!=122: return {"ok":false,"reason":"93D6E_CORRELATION"}
    if response_code==2:
        _hatch93_e_pending.clear();return {"ok":false,"reason":"93D6E_REMOTE_NG"}
    if response_code!=9009220 or not body is Dictionary: return {"ok":false,"reason":"93D6E_CODE_BODY"}
    var p: Dictionary=_hatch93_e_pending.duplicate(true)
    var tx: String="A10B_93D6E_BEGIN_"+str(int(p["generation"]))
    var op: Dictionary={"kind":"STAGE93D6E_HATCH_BEGIN_ACK_V1","wire":{"tx_id":tx,"request_code":request_code,"response_code":response_code,"dest":dest,"packet":p["packet"],"result":body}}
    var pre: Dictionary=preview_test([op],int(p["generation"]),str(p["token"]))
    if not pre.get("ok",false): return pre
    var r: Dictionary=super.submit_test(tx,[op],int(p["generation"]),str(p["token"]))
    if r.get("published",false): _hatch93_e_pending.clear()
    return r

# D6F: the injected server time is private-test-only; never send it on the native wire.
var _hatch93_f_pending: Dictionary={}
func hatch93_f_quote(packet: Dictionary,server_now: int,generation: int,token: String) -> Dictionary:
    if _store==null or not _store.call("hatch93_f_scope",generation): return {}
    var h: Dictionary=account_view()
    if int(h.get("generation",0))!=generation or h.get("token")!=token: return {}
    return _store.call("hatch93_f_offer",h["state"],packet,server_now)
func hatch93_f_issue(packet: Dictionary,server_now: int,generation: int,token: String) -> Dictionary:
    if not _hatch93_f_pending.is_empty() or hatch93_f_quote(packet,server_now,generation,token).is_empty(): return {}
    _hatch93_f_pending={"ticket":Crypto.new().generate_random_bytes(16).hex_encode(),"request_code":2003,"dest":122,"packet":packet.duplicate(true),"generation":generation,"token":token,"server_now":server_now}
    return _hatch93_f_pending.duplicate(true)
func hatch93_f_accept(ticket: String,request_code: int,dest: int,response_code: int,body: Variant) -> Dictionary:
    if _hatch93_f_pending.is_empty() or _hatch93_f_pending.get("ticket")!=ticket or request_code!=2003 or dest!=122: return {"ok":false,"reason":"93D6F_CORRELATION"}
    if response_code==2:
        _hatch93_f_pending.clear();return {"ok":false,"reason":"93D6F_REMOTE_NG"}
    if response_code!=9002006 or not body is Dictionary: return {"ok":false,"reason":"93D6F_CODE_BODY"}
    var p: Dictionary=_hatch93_f_pending.duplicate(true)
    var tx: String="A10B_93D6F_CLAIM_"+str(int(p["generation"]))
    var op: Dictionary={"kind":"STAGE93D6F_HATCH_CLAIM_ACK_V1","wire":{"tx_id":tx,"request_code":request_code,"response_code":response_code,"dest":dest,"packet":p["packet"],"result":body,"server_now":p["server_now"]}}
    var pre: Dictionary=preview_test([op],int(p["generation"]),str(p["token"]))
    if not pre.get("ok",false): return pre
    var r: Dictionary=super.submit_test(tx,[op],int(p["generation"]),str(p["token"]))
    if r.get("published",false): _hatch93_f_pending.clear()
    return r

func hatch93_g_provision_test(generation: int,token: String) -> Dictionary:
    if _store==null or generation!=162 or not _store.call("hatch93_g_scope",generation): return {"ok":false,"reason":"93D6G_STOCK_SCOPE"}
    var tx: String="A10B_93D6G_SETUP_162"
    var op: Dictionary={"kind":"STAGE93D6G_TEST_MUTATION_STOCK_V1","wire":{"tx_id":"A10B_93D6G_SETUP_162"}}
    var pre: Dictionary=preview_test([op],generation,token)
    if not pre.get("ok",false): return pre
    return super.submit_test(tx,[op],generation,token)

var _hatch93_g_pending: Dictionary={}
func hatch93_g_quote(packet: Dictionary,server_now: int,generation: int,token: String) -> Dictionary:
    if _store==null or not _store.call("hatch93_g_scope",generation): return {}
    var h: Dictionary=account_view()
    if int(h.get("generation",0))!=generation or h.get("token")!=token: return {}
    return _store.call("hatch93_g_offer",h["state"],packet,server_now)
func hatch93_g_issue(packet: Dictionary,server_now: int,generation: int,token: String) -> Dictionary:
    if not _hatch93_g_pending.is_empty() or hatch93_g_quote(packet,server_now,generation,token).is_empty(): return {}
    _hatch93_g_pending={"ticket":Crypto.new().generate_random_bytes(16).hex_encode(),"request_code":2002,"dest":122,"packet":packet.duplicate(true),"generation":generation,"token":token,"server_now":server_now}
    return _hatch93_g_pending.duplicate(true)
func hatch93_g_accept(ticket: String,request_code: int,dest: int,response_code: int,body: Variant) -> Dictionary:
    if _hatch93_g_pending.is_empty() or _hatch93_g_pending.get("ticket")!=ticket or request_code!=2002 or dest!=122: return {"ok":false,"reason":"93D6G_CORRELATION"}
    if response_code==2:
        _hatch93_g_pending.clear();return {"ok":false,"reason":"93D6G_REMOTE_NG"}
    if response_code!=9009220 or not body is Dictionary: return {"ok":false,"reason":"93D6G_CODE_BODY"}
    var p: Dictionary=_hatch93_g_pending.duplicate(true)
    var tx: String="A10B_93D6G_MUTATE_"+str(int(p["generation"]))
    var op: Dictionary={"kind":"STAGE93D6G_HATCH_MUTATION_ACK_V1","wire":{"tx_id":tx,"request_code":request_code,"response_code":response_code,"dest":dest,"packet":p["packet"],"result":body,"server_now":p["server_now"]}}
    var pre: Dictionary=preview_test([op],int(p["generation"]),str(p["token"]))
    if not pre.get("ok",false): return pre
    var r: Dictionary=super.submit_test(tx,[op],int(p["generation"]),str(p["token"]))
    if r.get("published",false): _hatch93_g_pending.clear()
    return r

func feed93_h_provision_test(generation: int,token: String) -> Dictionary:
    if _store==null or generation!=165 or not _store.call("feed93_h_scope",generation): return {"ok":false,"reason":"93D6H_STOCK_SCOPE"}
    var tx: String="A10B_93D6H_SETUP_165"
    var op: Dictionary={"kind":"STAGE93D6H_TEST_FOOD_STOCK_V1","wire":{"tx_id":tx}}
    var pre: Dictionary=preview_test([op],generation,token)
    if not pre.get("ok",false): return pre
    return super.submit_test(tx,[op],generation,token)
var _feed93_h_pending: Dictionary={}
func feed93_h_quote(packet: Dictionary,generation: int,token: String) -> Dictionary:
    if _store==null or not _store.call("feed93_h_scope",generation): return {}
    var h: Dictionary=account_view()
    if int(h.get("generation",0))!=generation or h.get("token")!=token: return {}
    return _store.call("feed93_h_offer",h["state"],packet)
func feed93_h_issue(packet: Dictionary,generation: int,token: String) -> Dictionary:
    if not _feed93_h_pending.is_empty() or feed93_h_quote(packet,generation,token).is_empty(): return {}
    _feed93_h_pending={"ticket":Crypto.new().generate_random_bytes(16).hex_encode(),"request_code":2004,"dest":122,"packet":packet.duplicate(true),"generation":generation,"token":token}
    return _feed93_h_pending.duplicate(true)
func feed93_h_accept(ticket: String,request_code: int,dest: int,response_code: int,body: Variant) -> Dictionary:
    if _feed93_h_pending.is_empty() or _feed93_h_pending.get("ticket")!=ticket or request_code!=2004 or dest!=122: return {"ok":false,"reason":"93D6H_CORRELATION"}
    if response_code==2:
        _feed93_h_pending.clear();return {"ok":false,"reason":"93D6H_REMOTE_NG"}
    if response_code!=9009221 or not body is Dictionary: return {"ok":false,"reason":"93D6H_CODE_BODY"}
    var p: Dictionary=_feed93_h_pending.duplicate(true)
    var tx: String="A10B_93D6H_FEED_"+str(int(p["generation"]))
    var op: Dictionary={"kind":"STAGE93D6H_FEED_ACK_V1","wire":{"tx_id":tx,"request_code":request_code,"response_code":response_code,"dest":dest,"packet":p["packet"],"result":body}}
    var pre: Dictionary=preview_test([op],int(p["generation"]),str(p["token"]))
    if not pre.get("ok",false): return pre
    var r: Dictionary=super.submit_test(tx,[op],int(p["generation"]),str(p["token"]))
    if r.get("published",false): _feed93_h_pending.clear()
    return r

var _magic93_i_pending: Dictionary={}
func magic93_i_provision_test(generation: int,token: String) -> Dictionary:
    if _store==null or not _store.call("magic93_i_scope",generation): return {"ok":false}
    var tx: String="A10B_93D6I_STOCK_"+str(generation)
    var op: Dictionary=_store.call("magic93_i_setup",tx)
    if op.is_empty(): return {"ok":false}
    var pre: Dictionary=preview_test([op],generation,token)
    if not pre.get("ok",false): return pre
    return super.submit_test(tx,[op],generation,token)
func magic93_i_quote(code: int,packet: Dictionary,generation: int,token: String) -> Dictionary:
    if _store==null or not _store.call("magic93_i_scope",generation): return {}
    var h: Dictionary=account_view()
    if int(h.get("generation",0))!=generation or h.get("token")!=token: return {}
    if code==1164: return _store.call("magic93_i_offer",h["state"],packet)
    if code==2004: return _store.call("magic93_i_feed_offer",h["state"],packet)
    return {}
func magic93_i_issue(code: int,packet: Dictionary,generation: int,token: String) -> Dictionary:
    if not _magic93_i_pending.is_empty() or magic93_i_quote(code,packet,generation,token).is_empty(): return {}
    _magic93_i_pending={"ticket":Crypto.new().generate_random_bytes(16).hex_encode(),"request_code":code,"dest":122,"packet":packet.duplicate(true),"generation":generation,"token":token}
    return _magic93_i_pending.duplicate(true)
func magic93_i_accept(ticket: String,request_code: int,dest: int,response_code: int,body: Variant) -> Dictionary:
    if _magic93_i_pending.is_empty() or _magic93_i_pending.get("ticket")!=ticket or request_code!=int(_magic93_i_pending["request_code"]) or dest!=122: return {"ok":false,"reason":"93D6I_CORRELATION"}
    if response_code==2:
        _magic93_i_pending.clear();return {"ok":false,"reason":"93D6I_REMOTE_NG"}
    if (request_code==1164 and (response_code!=1 or body!=null)) or (request_code==2004 and (response_code!=9009221 or not body is Dictionary)): return {"ok":false,"reason":"93D6I_CODE_BODY"}
    var p: Dictionary=_magic93_i_pending.duplicate(true)
    var prefix: String="EVOLVE" if request_code==1164 else "FEED"
    var tx: String="A10B_93D6I_"+prefix+"_"+str(int(p["generation"]))
    var op: Dictionary={"kind":"STAGE93D6I_"+prefix+"_ACK_V1","wire":{"tx_id":tx,"request_code":request_code,"response_code":response_code,"dest":dest,"packet":p["packet"],"result":body}}
    var pre: Dictionary=preview_test([op],int(p["generation"]),str(p["token"]))
    if not pre.get("ok",false): return pre
    var r: Dictionary=super.submit_test(tx,[op],int(p["generation"]),str(p["token"]))
    if r.get("published",false): _magic93_i_pending.clear()
    return r

var _magic93_j_pending: Dictionary={}
func magic93_j_provision_test(generation: int,token: String) -> Dictionary:
    if _store==null or not _store.call("magic93_j_scope",generation): return {"ok":false}
    var tx: String="A10B_93D6J_STOCK_"+str(generation)
    var op: Dictionary=_store.call("magic93_j_setup",tx)
    if op.is_empty(): return {"ok":false}
    var pre: Dictionary=preview_test([op],generation,token)
    if not pre.get("ok",false): return pre
    return super.submit_test(tx,[op],generation,token)
func magic93_j_quote(code: int,packet: Dictionary,generation: int,token: String) -> Dictionary:
    if _store==null or not _store.call("magic93_j_scope",generation): return {}
    var h: Dictionary=account_view()
    if int(h.get("generation",0))!=generation or h.get("token")!=token: return {}
    if code==1164:
        if packet.get("m_forms") is Array and not packet["m_forms"].is_empty():
            if _store.call("magic93_q3_scope",generation): return _store.call("magic93_q3_offer",h["state"],packet,generation)
            return _store.call("magic93_q2_offer",h["state"],packet) if generation==203 else {}
        return _store.call("magic93_j_offer",h["state"],packet)
    if code==2004: return _store.call("magic93_j_feed_offer",h["state"],packet)
    return {}
func magic93_j_issue(code: int,packet: Dictionary,generation: int,token: String,confirmed: bool=false) -> Dictionary:
    if code==1164 and packet.get("m_forms") is Array and not packet["m_forms"].is_empty() and not confirmed: return {}
    if not _magic93_j_pending.is_empty() or magic93_j_quote(code,packet,generation,token).is_empty(): return {}
    _magic93_j_pending={"ticket":Crypto.new().generate_random_bytes(16).hex_encode(),"request_code":code,"dest":122,"packet":packet.duplicate(true),"generation":generation,"token":token}
    return _magic93_j_pending.duplicate(true)
func magic93_j_accept(ticket: String,request_code: int,dest: int,response_code: int,body: Variant) -> Dictionary:
    if _magic93_j_pending.is_empty() or _magic93_j_pending.get("ticket")!=ticket or request_code!=int(_magic93_j_pending["request_code"]) or dest!=122: return {"ok":false,"reason":"93D6J_CORRELATION"}
    if response_code==2:
        if request_code==1164 and not _magic93_j_pending["packet"]["m_forms"].is_empty() and body!=null: return {"ok":false,"reason":"93D6Q2_CODE_BODY"}
        _magic93_j_pending.clear();return {"ok":false,"reason":"93D6J_REMOTE_NG"}
    if (request_code==1164 and (response_code!=1 or body!=null)) or (request_code==2004 and (response_code!=9009221 or not body is Dictionary)): return {"ok":false,"reason":"93D6J_CODE_BODY"}
    var p: Dictionary=_magic93_j_pending.duplicate(true)
    if request_code==1164 and not p["packet"]["m_forms"].is_empty():
        var h: Dictionary=account_view()
        if int(h.get("generation",0))!=int(p["generation"]) or h.get("token")!=p["token"]:
            _magic93_j_pending.clear();return {"ok":false,"reason":"93D6Q2_TERMINAL_STALE"}
        var q3: bool=_store.call("magic93_q3_scope",int(p["generation"]))
        var route_tx: String="A10B_93D6Q3_EVOLVE_"+str(int(p["generation"])) if q3 else "A10B_93D6Q2_EVOLVE_203"
        var q2op: Dictionary={"kind":"STAGE93D6Q3_EVOLVE_ACK_V1" if q3 else "STAGE93D6Q2_EVOLVE_ACK_V1","confirmed":true,"wire":{"tx_id":route_tx,"request_code":1164,"response_code":1,"dest":122,"packet":p["packet"],"result":null}}
        _magic93_j_pending.clear()
        var proposal: Dictionary=preview_test([q2op],int(p["generation"]),str(p["token"]))
        if not proposal.get("ok",false): return {"ok":false,"reason":"93D6Q2_TERMINAL_PREVIEW"}
        var applied: Dictionary=super.submit_test(route_tx,[q2op],int(p["generation"]),str(p["token"]))
        if not applied.get("published",false): applied["reason"]="93D6Q2_TERMINAL_COMMIT_"+str(applied.get("reason","UNKNOWN"))
        return applied
    var prefix: String="EVOLVE" if request_code==1164 else "FEED"
    var tx: String="A10B_93D6J_"+prefix+"_"+str(int(p["generation"]))
    var op: Dictionary={"kind":"STAGE93D6J_"+prefix+"_ACK_V1","wire":{"tx_id":tx,"request_code":request_code,"response_code":response_code,"dest":dest,"packet":p["packet"],"result":body}}
    var pre: Dictionary=preview_test([op],int(p["generation"]),str(p["token"]))
    if not pre.get("ok",false): return pre
    var r: Dictionary=super.submit_test(tx,[op],int(p["generation"]),str(p["token"]))
    if r.get("published",false): _magic93_j_pending.clear()
    return r

# Explicit matrix fixtures only; all business requests retain D6J owner.
func magic93_k_provision_test(tx: String,generation: int,token: String) -> Dictionary:
    if _store==null or not _store.call("magic93_k_enabled") or not _store.call("magic93_j_scope",generation) or not tx.begins_with("A10B_93D6K_"): return {"ok":false}
    var op: Dictionary=_store.call("magic93_j_setup",tx)
    if op.is_empty() or not _store.call("magic93_j_binding",tx,op,generation+1): return {"ok":false}
    var pre: Dictionary=preview_test([op],generation,token)
    if not pre.get("ok",false): return pre
    return super.submit_test(tx,[op],generation,token)

func magic93_q2_enabled() -> bool:
    return _store!=null and _store.has_method("magic93_q2_case") and not str(_store.call("magic93_q2_case")).is_empty()
func magic93_q2_provision_test(generation: int,token: String) -> Dictionary:
    if not magic93_q2_enabled() or generation!=202 or not _magic93_j_pending.is_empty(): return {"ok":false,"reason":"93D6Q2_SETUP_SCOPE"}
    var op: Dictionary=_store.call("magic93_q2_setup")
    if not preview_test([op],generation,token).get("ok",false): return {"ok":false,"reason":"93D6Q2_SETUP_PREVIEW"}
    return super.submit_test("A10B_93D6Q2_SETUP_202",[op],generation,token)

func magic93_in_form_enabled() -> bool:
    return magic93_q2_enabled() or (_store!=null and not (_store.call("magic93_q3_fixture") as Dictionary).is_empty())
func magic93_q3_provision_test(generation: int,token: String) -> Dictionary:
    if _store==null or not _store.call("magic93_q3_scope",generation) or not _magic93_j_pending.is_empty(): return {"ok":false,"reason":"93D6Q3_SETUP_SCOPE"}
    var op: Dictionary=_store.call("magic93_q3_setup")
    if op.is_empty() or not _store.call("magic93_q3_binding",str(op["wire"]["tx_id"]),op,generation+1) or not preview_test([op],generation,token).get("ok",false): return {"ok":false,"reason":"93D6Q3_SETUP_PREVIEW"}
    return super.submit_test(str(op["wire"]["tx_id"]),[op],generation,token)

# Test-only 1054 support port. Existing public member methods remain unchanged.
var _support93_pending: Dictionary={}
var _support93_serial: int=0
func support93_candidates(generation: int,token: String) -> Dictionary:
    var v: Dictionary=account_view()
    if v.is_empty() or int(v["generation"])!=generation or v["token"]!=token or not _store.call("support93_t1_scope"): return {}
    return _store.call("support93_t1_candidates",v["state"],8)
func support93_provision(generation: int,token: String) -> Dictionary:
    if _store==null or not _store.call("support93_t1_scope") or generation!=203 or not _support93_pending.is_empty(): return {"ok":false}
    var op: Dictionary={"kind":"STAGE93D6T1_TEST_LEVEL_AND_EMPTY_SUPPORT_V1","wire":{"tx_id":"A10B_93D6T1_SETUP_203"}}
    if not preview_test([op],generation,token).get("ok",false): return {"ok":false}
    return super.submit_test(str(op["wire"]["tx_id"]),[op],generation,token)
func support93_issue(selected: Array,generation: int,token: String) -> Dictionary:
    var v: Dictionary=account_view()
    if v.is_empty() or int(v["generation"])!=generation or v["token"]!=token or not _support93_pending.is_empty() or not _store.call("support93_t1_scope"): return {}
    var body: Dictionary=_store.call("support93_t1_body",v["state"],selected)
    if body.is_empty(): return {}
    var tx: String="A10B_93D6T1_MEMBER_"+str(generation)
    var op: Dictionary={"kind":"STAGE93D6T1_SUPPORT_MEMBER_ACK_V1","selected":selected.duplicate(true),"wire":{"tx_id":tx,"request_code":1054,"response_code":1,"dest":122,"body":body,"ack":null}}
    if not _store.call("support93_t1_binding",tx,op,generation+1) or not preview_test([op],generation,token).get("ok",false): return {}
    _support93_serial+=1
    var ticket: String=(token+":"+str(_support93_serial)+":"+tx).sha256_text()
    _support93_pending={"ticket":ticket,"generation":generation,"token":token,"op":op}
    return {"ticket":ticket,"request":1054,"dest":122,"body":body.duplicate(true)}
func support93_accept(ticket: String,request: int,dest: int,code: int,ack: Variant) -> Dictionary:
    if _support93_pending.is_empty() or ticket!=_support93_pending["ticket"] or request!=1054 or dest!=122 or ack!=null or code not in [1,2]: return {"ok":false,"published":false}
    var p: Dictionary=_support93_pending.duplicate(true);_support93_pending.clear()
    if code==2: return {"ok":false,"published":false,"reason":"93D6T1_NG"}
    var v: Dictionary=account_view()
    if v.is_empty() or int(v["generation"])!=int(p["generation"]) or v["token"]!=p["token"]: return {"ok":false,"published":false}
    return super.submit_test(str(p["op"]["wire"]["tx_id"]),[p["op"]],int(p["generation"]),str(p["token"]))

# T2: native-page bridge; no additional Store permission and no real network.
func support93_ui_scope() -> bool:
    if t5b4a_support_entry(): return true
    if OS.get_environment("JN_O13_STAGE93D6T2_EXPLICIT_TEST")!="1" or _store==null or not _store.call("support93_t1_scope"): return false
    var v: Dictionary=account_view()
    return not v.is_empty() and not v.get("real_player_bound",true) and int(v.get("master_blocked",0))==14 and int(v["generation"]) in [204,205,206] and int(v["state"]["packet_context"]["m_level"])==30
func support93_ui_preview(selected: Array,generation: int,token: String) -> bool:
    if not support93_ui_scope() or not _support93_pending.is_empty(): return false
    var v: Dictionary=account_view()
    if int(v["generation"])!=generation or v["token"]!=token: return false
    var body: Dictionary=_store.call("support93_t1_body",v["state"],selected)
    if body.is_empty(): return false
    var tx: String="A10B_93D6T1_MEMBER_"+str(generation)
    var op: Dictionary={"kind":"STAGE93D6T1_SUPPORT_MEMBER_ACK_V1","selected":selected.duplicate(true),"wire":{"tx_id":tx,"request_code":1054,"response_code":1,"dest":122,"body":body,"ack":null}}
    return _store.call("support93_t1_binding",tx,op,generation+1) and preview_test([op],generation,token).get("ok",false)
func support93_ui_confirm(selected: Array,generation: int,token: String) -> Dictionary:
    if not support93_ui_preview(selected,generation,token): return {"ok":false,"published":false}
    var request: Dictionary=support93_issue(selected,generation,token)
    if request.is_empty(): return {"ok":false,"published":false}
    print("93D6T2_NATIVE_1054 "+JSON.stringify(request["body"]))
    # Explicit private test response, same T1 response owner. Never real transport.
    return support93_accept(str(request["ticket"]),1054,122,1,null)

# T3 adds read-only support projection at later generations; original T2 write scope is unchanged.
func support93_ui_read_scope() -> bool:
    if b4d_ui_read_scope(): return true
    if support93_ui_scope(): return true
    if _store==null or not _store.call("support93_t3_scope"): return false
    var v: Dictionary=account_view()
    return not v.is_empty() and not v.get("real_player_bound",true) and int(v.get("master_blocked",0))==14 and int(v["generation"])>=205 and (int(v["generation"])<=212 or (_store.call("t5b3b_scope") and int(v["generation"])==213) or t5b3c_read_scope() or t5b3d_read_scope()) and int(v["state"]["packet_context"]["m_level"])==30

var _t5b2_pending: Dictionary={}
func _r10c_b9_live() -> bool:
    return OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_BRANCH9_LIVE")=="1"

func t5b2_view_scope() -> bool:
    if _r10c_b9_live(): return _store!=null and not account_view().is_empty()
    if _store==null or not _store.has_method("t5b2_scope") or not _store.call("t5b2_scope"): return false
    var h: Dictionary=account_view()
    return not h.is_empty() and not h.get("real_player_bound",true) and int(h.get("master_blocked",0))==14 and (int(h.get("generation",0)) in [205,206,207] or (_store.call("t5b3a_scope") and int(h.get("generation",0)) in [208,209,210,211]) or (_store.call("t5b3b_scope") and int(h.get("generation",0)) in [212,213]))
func t5b2_entry(iid: int) -> bool:
    return t5b2_view_scope() and not _store.call("t5b2_target",account_view()["state"],iid).is_empty()
func t5b2_stock(generation: int,token: String) -> Dictionary:
    if not t5b2_view_scope() or generation!=205: return {"ok":false}
    var op: Dictionary=_store.call("t5b2_stock_op")
    if not preview_test([op],generation,token).get("ok",false): return {"ok":false}
    return super.submit_test(str(op["wire"]["tx_id"]),[op],generation,token)
func t5b2_candidates(iid: int,generation: int,token: String) -> Array:
    if not t5b2_entry(iid): return []
    var h: Dictionary=account_view()
    if int(h["generation"])!=generation or h["token"]!=token: return []
    return _store.call("t5b2_candidates",h["state"],iid)
func t5b2_quote(packet: Dictionary,generation: int,token: String) -> Dictionary:
    if not t5b2_view_scope(): return {}
    var h: Dictionary=account_view()
    if int(h["generation"])!=generation or h["token"]!=token: return {}
    return _store.call("t5b2_offer",h["state"],packet,t5b3a_can_issue(generation)).duplicate(true)
func t5b2_auto(iid: int,generation: int,token: String) -> Array:
    if not t5b2_entry(iid): return []
    var h: Dictionary=account_view()
    if int(h["generation"])!=generation or h["token"]!=token: return []
    return _store.call("t5b2_auto",h["state"],iid,t5b3a_can_issue(generation))
func t5b2_issue(packet: Dictionary,generation: int,token: String) -> Dictionary:
    if not _t5b2_pending.is_empty() or not t5b2_can_issue(generation): return {}
    var q: Dictionary=t5b2_quote(packet,generation,token)
    if q.is_empty(): return {}
    _t5b2_pending={"ticket":Crypto.new().generate_random_bytes(16).hex_encode(),"request_code":1055,"dest":122,"packet":packet.duplicate(true),"generation":generation,"token":token,"quote":q}
    return _t5b2_pending.duplicate(true)
func t5b2_accept(ticket: String,request_code: int,dest: int,response_code: int,body: Dictionary) -> Dictionary:
    if not t5b2_view_scope() or _t5b2_pending.is_empty() or ticket!=_t5b2_pending.get("ticket") or request_code!=1055 or dest!=122: return {"ok":false,"reason":"T5B2_CORRELATION"}
    if response_code==2:
        _t5b2_pending.clear();return {"ok":false,"reason":"T5B2_REMOTE_NG"}
    if response_code!=9002010: return {"ok":false,"reason":"T5B2_CODE"}
    var p: Dictionary=_t5b2_pending.duplicate(true)
    var continuous: bool=t5b3a_can_issue(int(p["generation"]))
    var tx: String="A10B_T5B3A_EAT_"+str(p["generation"]) if continuous else "A10B_T5B2_EAT_206"
    var op: Dictionary={"kind":"STAGE93D6T5B3A_EAT_ACK_V1" if continuous else "STAGE93D6T5B2_EAT_ACK_V1","wire":{"tx_id":tx,"request_code":request_code,"response_code":response_code,"dest":dest,"packet":p["packet"],"result":body.duplicate(true)}}
    var pre: Dictionary=preview_test([op],int(p["generation"]),str(p["token"]))
    if not pre.get("ok",false): return pre
    var r: Dictionary=super.submit_test(tx,[op],int(p["generation"]),str(p["token"]))
    if r.get("published",false): _t5b2_pending.clear()
    var _dt_g: Dictionary = r
    if _dt_g.get("published", false) or _dt_g.get("ok", false): _dt_record("playAndWinWenWangFangXianFight", 1)
    return _dt_g

func t5b3a_can_issue(generation: int) -> bool:
    if _r10c_b9_live(): return _store!=null and generation>=218
    return _store!=null and _store.call("t5b3a_scope") and generation in [208,209,210]
func t5b2_can_issue(generation: int) -> bool:
    return t5b2_view_scope() and (generation==206 or t5b3a_can_issue(generation))
func t5b3a_stock(generation: int,token: String) -> Dictionary:
    if not t5b2_view_scope() or not _store.call("t5b3a_scope") or generation!=207 or not _t5b2_pending.is_empty(): return {"ok":false}
    var op: Dictionary=_store.call("t5b3a_stock_op")
    if not preview_test([op],generation,token).get("ok",false): return {"ok":false}
    return super.submit_test(str(op["wire"]["tx_id"]),[op],generation,token)

func t5b3b_entry(iid: int) -> bool:
    if _r10c_b9_live():
        var h_: Dictionary=account_view()
        return _store!=null and not h_.is_empty() and not _store.call("t5b2_target",h_["state"],iid).is_empty() and not growth93_d4_spec(iid).is_empty()
    if _store==null or not _store.call("t5b3b_scope") or iid!=902: return false
    var h: Dictionary=account_view()
    if t5b3d_read_scope():
        var wedding_step: Dictionary=_store.call("t5b3d_step",int(h["generation"]))
        var wedding_target: Dictionary=_store.call("t5b2_target",h["state"],iid)
        var wedding_spec: Dictionary=growth93_d4_spec(iid)
        return not wedding_step.is_empty() and not wedding_target.is_empty() and int(wedding_target["card"]["m_card_id"])==int(wedding_step["main_cfg"]) and int(wedding_spec.get("recipe_id",0))==int(wedding_step["recipe"]) and wedding_spec.get("kind")=="evolve"
    if t5b3c_read_scope():
        var step: Dictionary=_store.call("t5b3c_step",int(h["generation"]))
        var current: Dictionary=_store.call("t5b2_target",h["state"],iid)
        if step.is_empty() or current.is_empty(): return false
        var spec: Dictionary=growth93_d4_spec(iid)
        return int(current["card"]["m_card_id"])==int(step["main_cfg"]) and int(spec.get("recipe_id",0))==int(step["recipe"]) and spec.get("kind")==step["kind"]
    if int(h.get("generation",0)) not in [211,212] or h.get("real_player_bound",true) or int(h.get("master_blocked",0))!=14: return false
    var target: Dictionary=_store.call("t5b2_target",h["state"],iid)
    return not target.is_empty() and int(target["card"]["m_card_id"])==151102002 and int(growth93_d4_spec(iid).get("recipe_id",0))==10030

func t5b3c_read_scope() -> bool:
    if _store==null or not _store.call("t5b3c_scope"): return false
    var h: Dictionary=account_view()
    return not h.is_empty() and not h.get("real_player_bound",true) and int(h.get("master_blocked",0))==14 and int(h.get("generation",0))>=213 and int(h.get("generation",0))<=251

func t5b3d_read_scope() -> bool:
    if _store==null or not _store.call("t5b3d_scope"): return false
    var h: Dictionary=account_view()
    var generation: int=int(h.get("generation",0))
    return not h.is_empty() and not h.get("real_player_bound",true) and int(h.get("master_blocked",0))==14 and generation>=251 and (generation<=269 or (_store.call("t5b4_scope") and generation<=271) or (_store.call("t5b4a_scope") and generation<=273))

func t5b4_member_entry() -> bool:
    if _store==null or not _store.call("t5b4_scope") or not _store.call("t5b4_anchor_ok") or _store.call("t5b4a_scope"): return false
    var h: Dictionary=account_view()
    return not h.is_empty() and not h.get("real_player_bound",true) and int(h.get("master_blocked",0))==14 and int(h.get("generation",0)) in [269,270]

func t5b4a_support_entry() -> bool:
    if _store==null or not _store.call("t5b4a_scope") or not _store.call("t5b4a_anchor_ok"): return false
    var h: Dictionary=account_view()
    return not h.is_empty() and not h.get("real_player_bound",true) and int(h.get("master_blocked",0))==14 and int(h.get("generation",0)) in [271,272] and int(h["state"]["packet_context"]["m_level"])==30

# B4C owner port: issue once against current token, then accept typed local receipt.
const B4C_READER=preload("res://scripts/original_brain/original_form_member_admission_stage93d6t5b4b.gd")
var _b4c_pending: Dictionary={}
var _b4c_serial: int=0
func b4c_member_scope() -> bool:
    if _r10c_b9_live(): return _store!=null and _store.call("b4c_write_scope")
    if _store==null or not _store.call("b4c_write_scope"): return false
    var h: Dictionary=account_view()
    return not h.is_empty() and not h.get("real_player_bound",true) and int(h.get("master_blocked",0))==14 and int(h["generation"])>=273
func b4c_issue(fid: int,selected: Array,generation: int,token: String) -> Dictionary:
    if not b4c_member_scope() or not _b4c_pending.is_empty(): return {}
    var h: Dictionary=account_view()
    if int(h["generation"])!=generation or h["token"]!=token: return {}
    var q: Dictionary=B4C_READER.new().propose(h["state"],fid,selected)
    if not q.get("ok",false): return {}
    var ids: Array=[]
    for x in selected: ids.append(int(x))
    var tx: String="A10B_B4C_MEMBER_"+str(generation)
    var op: Dictionary={"kind":"STAGE93D6T5B4C_MEMBER_ACK_V1","selected":ids,"wire":{"tx_id":tx,"request_code":1054,"response_code":1,"dest":122,"body":q["body"],"ack":null}}
    if not _store.call("b4c_binding",tx,[op],generation+1) or not preview_test([op],generation,token).get("ok",false): return {}
    _b4c_serial+=1
    var ticket: String=(token+":"+str(_b4c_serial)+":"+tx).sha256_text()
    _b4c_pending={"ticket":ticket,"generation":generation,"token":token,"op":op}
    return {"ticket":ticket,"request":1054,"dest":122,"body":q["body"].duplicate(true)}
func b4c_accept(ticket: String,request: int,dest: int,code: int,ack: Variant) -> Dictionary:
    if not b4c_member_scope() or _b4c_pending.is_empty() or ticket!=_b4c_pending["ticket"] or request!=1054 or dest!=122 or code not in [1,2] or ack!=null: return {"ok":false,"published":false}
    var p: Dictionary=_b4c_pending.duplicate(true)
    _b4c_pending.clear()
    if code==2: return {"ok":false,"published":false,"reason":"B4C_NG"}
    var h: Dictionary=account_view()
    if int(h["generation"])!=int(p["generation"]) or h["token"]!=p["token"]: return {"ok":false,"published":false}
    return super.submit_test(str(p["op"]["wire"]["tx_id"]),[p["op"]],int(p["generation"]),str(p["token"]))

# B4D: native UI adapter over the certified B4C Owner, not a second writer.
func b4d_ui_read_scope() -> bool:
    if _r10c_b9_live(): return _store!=null and _store.call("b4c_anchor_ok") and not account_view().is_empty()
    if OS.get_environment("JN_O13_STAGE93D6T5B4D_EXPLICIT_TEST")!="1" or _store==null or not _store.call("b4c_anchor_ok"): return false
    var h: Dictionary=account_view()
    return not h.is_empty() and not h.get("real_player_bound",true) and int(h.get("master_blocked",0))==14 and int(h.get("generation",0))>=280
func b4d_ui_scope() -> bool:
    return b4d_ui_read_scope() and b4c_member_scope()
func b4d_draft(fid: int,selected: Array,generation: int,token: String) -> Dictionary:
    if not b4d_ui_scope() or fid not in [0,8]: return {}
    var h: Dictionary=account_view()
    if int(h["generation"])!=generation or h["token"]!=token: return {}
    var state: Dictionary=h["state"]
    if not _store.call("_pair_ok",state): return {}
    var rule: RefCounted=B4C_READER.new()
    var limit: int=rule.call("capacity",int(state["packet_context"]["m_level"]),fid)
    var owned: Dictionary={}
    for c in state["cards"]: owned[int(c["m_card_inst_id"])]=int(c["m_card_id"])
    var initial: Array=[];var paired: Array=[];var families: Array=[];var wanted: Array=[]
    for f in state["forms"]:
        for sl in f["m_slots"]:
            var iid: int=int(sl["m_card_inst_id"])
            if int(f["m_form_idx"])==fid: initial.append(iid)
            else: paired.append(rule.call("family",int(owned[iid])))
    for value in selected:
        if not rule.call("integer",value,1,4294967295) or not owned.has(int(value)): return {}
        var iid: int=int(value);var family: int=rule.call("family",int(owned[iid]))
        if iid in wanted or family in families or (family in paired and not (_r10c_b9_live() and iid in initial)): return {}
        wanted.append(iid);families.append(family)
    if wanted.size()>limit: return {}
    var rows: Array=[]
    for c in state["cards"]:
        var iid: int=int(c["m_card_inst_id"]);var cid: int=int(c["m_card_id"]);var family: int=rule.call("family",cid)
        var checked: bool=iid in wanted
        var reason: String="OK"
        if family in paired and not (_r10c_b9_live() and checked): reason="OTHER_FORM_FAMILY"
        elif not checked and family in families: reason="SAME_FORM_FAMILY"
        elif not checked and wanted.size()>=limit: reason="LEVEL_LIMIT"
        rows.append({"iid":iid,"card_id":cid,"selected":checked,"enabled":reason=="OK","reason":reason})
    var proposal: Dictionary=rule.call("propose",state,fid,wanted)
    return {"selected":initial,"rows":rows,"limit":limit,"proposal":proposal}
func b4d_candidates(fid: int,generation: int,token: String) -> Dictionary:
    if not b4d_ui_scope() or fid not in [0,8]: return {}
    var h: Dictionary=account_view();var ids: Array=[]
    for sl in h["state"]["forms"][0 if fid==0 else 1]["m_slots"]: ids.append(int(sl["m_card_inst_id"]))
    return b4d_draft(fid,ids,generation,token)
func b4d_confirm(fid: int,selected: Array,generation: int,token: String) -> Dictionary:
    if not b4d_ui_scope(): return {"ok":false,"published":false}
    var req: Dictionary=b4c_issue(fid,selected,generation,token)
    if req.is_empty(): return {"ok":false,"published":false}
    # Private local protocol simulation; no real transport.
    return b4c_accept(str(req["ticket"]),1054,122,1,null)

func _s7_commit(op: Dictionary) -> Dictionary:
    if _store == null or not _store.call("_r10c_s7_live"): return {"ok": false, "reason": "S7_DISABLED"}
    var h: Dictionary = account_view()
    if h.is_empty(): return {"ok": false, "reason": "S7_NO_HEAD"}
    var gen: int = int(h["generation"])
    var tok: String = str(h["token"])
    var tx: String = "A10B_7S_" + str(gen)
    op["wire"] = {"tx_id": tx}
    var pre: Dictionary = preview_test([op], gen, tok)
    if not pre.get("ok", false): return pre
    return super.submit_test(tx, [op], gen, tok)

func s7_refill_energy(add_energy: int = 100, gold_cost: int = 50, auto_restore: bool = false) -> Dictionary:
    return _s7_commit({"kind": "STAGE7C_REFILL_ENERGY_V1", "add_energy": add_energy, "gold_cost": gold_cost, "auto_restore": auto_restore, "v2_tiered": true})

func s7_use_energy_item(item_id: int) -> Dictionary:
    var res: Dictionary = _s7_commit({"kind": "STAGE7C_USE_ENERGY_ITEM_V1", "item_id": item_id})
    if res.get("published", false): _dt_record("playBuyEnergy", 1)
    return res

func s7_repair_cards(card_ids: Array, money_cost: int = 0, gold_cost: int = 0, item_qty: int = 0, max_hp_map: Dictionary = {}) -> Dictionary:
    return _s7_commit({"kind": "STAGE7C_REPAIR_CARDS_V1", "card_ids": card_ids.duplicate(), "money_cost": money_cost, "gold_cost": gold_cost, "item_qty": item_qty, "max_hp_map": max_hp_map.duplicate(true)})

func s7_settle_battle(payload: Dictionary) -> Dictionary:
    var op: Dictionary = payload.duplicate(true)
    op["kind"] = "STAGE7B_BATTLE_SETTLE_V1"
    op["v2_auto_lvup"] = true
    op["v2_auto_lvup"] = true
    op["v2_auto_lvup"] = true
    op["v2_auto_lvup"] = true
    var res: Dictionary = _s7_commit(op)
    if res.get("published", false) and bool(op.get("win", true)):
        var cnt_dt: int = maxi(1, int(op.get("sweep_count", 1)))
        var is_elite: bool = int(op.get("scene_id", 0)) >= 100
        _dt_record("playAndWinExpertCopyMapFight" if is_elite else "playAndWinNormalCopyMapFight", cnt_dt)
    return res

func s7_spend_gold(gold_cost: int, reason_tag: String = "REPAIR_SLOT") -> Dictionary:
    return _s7_commit({"kind": "STAGE7C_SPEND_GOLD_V1", "gold_cost": gold_cost, "tag": reason_tag})

func s7_claim_fullstar(scene_id: int, gold_gain: int, money_gain: int, items_gain: Dictionary) -> Dictionary:
    return _s7_commit({"kind": "STAGE7A_CLAIM_FULLSTAR_V1", "scene_id": scene_id, "gold_gain": gold_gain, "money_gain": money_gain, "items_gain": items_gain.duplicate(true)})

func s7_eatcard(main_iid: int, sub_iids: Array, money_cost: int, exp_gain: int, new_level: int, new_exp: int) -> Dictionary:
    return _s7_commit({"kind": "STAGE7C_EATCARD_V1", "main_iid": main_iid, "sub_iids": sub_iids.duplicate(), "money_cost": money_cost, "exp_gain": exp_gain, "new_level": new_level, "new_exp": new_exp})

func s7_daily_reset(day_str: String) -> Dictionary:
    return _s7_commit({"kind": "STAGE7C_DAILY_RESET_V1", "day": day_str})

func s7_toggle_protect(card_inst_id: int, protected: bool) -> Dictionary:
    return _s7_commit({"kind": "STAGE7C_TOGGLE_PROTECT_V1", "card_inst_id": card_inst_id, "protected": protected})

func s8_claim_mail(payload: Dictionary) -> Dictionary:
    var op: Dictionary = payload.duplicate(true)
    op["kind"] = "STAGE8A_CLAIM_MAIL_V1"
    return _s7_commit(op)

func s8_synth_core(chip_id: int, need_qty: int, card_id: int) -> Dictionary:
    return _s7_commit({"kind": "STAGE8B_SYNTH_CORE_V1", "chip_id": str(chip_id), "need_qty": need_qty, "card_id": card_id})

func s8_sell_cards(card_inst_ids: Array, money_gain: int) -> Dictionary:
    return _s7_commit({"kind": "STAGE8B_SELL_CARDS_V1", "card_inst_ids": card_inst_ids.duplicate(), "money_gain": money_gain})

func s8_sell_items(items_map: Dictionary, money_gain: int) -> Dictionary:
    return _s7_commit({"kind": "STAGE8B_SELL_ITEMS_V1", "items": items_map.duplicate(true), "money_gain": money_gain})

func s8_open_box(box_id: int, money_gain: int, gold_gain: int) -> Dictionary:
    return _s7_commit({"kind": "STAGE8B_OPEN_BOX_V1", "box_id": str(box_id), "money_gain": money_gain, "gold_gain": gold_gain})

func s8_recruit_cards(gold_cost: int, money_cost: int, drawn_card_ids: Array) -> Dictionary:
    return _s7_commit({"kind": "STAGE8C_RECRUIT_V1", "gold_cost": gold_cost, "money_cost": money_cost, "drawn_card_ids": drawn_card_ids.duplicate(), "v2_safe_id": true})

func s8_shop_buy(payload: Dictionary) -> Dictionary:
    var op: Dictionary = payload.duplicate(true)
    op["kind"] = "STAGE8C_SHOP_BUY_V1"
    var res: Dictionary = _s7_commit(op)
    if res.get("published", false):
        var items_g: Dictionary = op.get("items", {}) if op.get("items") is Dictionary else {}
        if int(op.get("energy_gain", 0)) > 0 or items_g.has("511000001") or items_g.has("511000002") or items_g.has("511000003") or str(op.get("tag", "")).find("ENERGY") >= 0 or str(op.get("name", "")).find("燃料") >= 0 or str(op.get("name", "")).find("原油") >= 0:
            _dt_record("playBuyEnergy", 1)
    return res

func s8_claim_level_task(req_level: int, gold: int, money: int, items_map: Dictionary) -> Dictionary:
    return _s7_commit({"kind": "STAGE8C_CLAIM_LEVEL_TASK_V1", "req_level": req_level, "gold": gold, "money": money, "items": items_map.duplicate(true)})

func s8_recruit_fabaos(money_cost: int, drawn_fabao_ids: Array) -> Dictionary:
    return _s7_commit({"kind": "STAGE8C_RECRUIT_FABAO_V1", "money_cost": money_cost, "drawn_fabao_ids": drawn_fabao_ids.duplicate(), "v2_safe_id": true})

func s9_apply_reward(payload: Dictionary) -> Dictionary:
    var op: Dictionary = payload.duplicate(true)
    op["kind"] = "STAGE9A_REWARD_V1"
    return _s7_commit(op)

func s9c_campshop_buy(coin_id: int, price: int, item_id: int, quantity: int) -> Dictionary:
    return _s7_commit({"kind": "STAGE9C_CAMPSHOP_BUY_V1", "coin_id": coin_id, "price": price, "item_id": item_id, "quantity": quantity})

func s9d_trade(payload: Dictionary) -> Dictionary:
    var op: Dictionary = payload.duplicate(true)
    op["kind"] = "STAGE9D_TRADE_V1"
    op["v2_auto_lvup"] = true
    op["v2_auto_lvup"] = true
    op["v2_auto_lvup"] = true
    op["v2_auto_lvup"] = true
    return _s7_commit(op)

func _dt_record(task_key: String, delta: int = 1) -> void:
    if delta > 0:
        preload("res://scripts/original_brain/mainline_daily_task_stage9b.gd").record_progress(task_key, delta)
