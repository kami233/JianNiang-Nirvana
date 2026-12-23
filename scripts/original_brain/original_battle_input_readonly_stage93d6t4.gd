extends RefCounted
# Local, read-only pre-battle input. Not a server packet or combat simulator.
static func read(account: RefCounted,generation: int,token: String,form_id: int) -> Dictionary:
    if OS.get_environment("JN_O13_STAGE93D6T4_EXPLICIT_TEST")!="1" or account==null or form_id!=0 or generation not in [205,212]: return {}
    if not account.has_method("support93_ui_read_scope") or not account.call("support93_ui_read_scope") or account.call("support93_ui_scope"): return {}
    return _read_verified(account,generation,token,false)

# New read-only consumer: current private B4C lineage, no write grant.
static func read_current(account: RefCounted,generation: int,token: String,form_id: int) -> Dictionary:
    if OS.get_environment("JN_O13_STAGE93D6T5C2_EXPLICIT_TEST")!="1" or account==null or form_id!=0: return {}
    return _read_verified(account,generation,token,true)

static func _read_verified(account: RefCounted,generation: int,token: String,current: bool) -> Dictionary:
    var h: Dictionary=account.call("account_view")
    if h.is_empty() or int(h["generation"])!=generation or str(h["token"])!=token or h.get("real_player_bound",true) or int(h.get("master_blocked",0))!=14: return {}
    var master: RefCounted=account.get("_master") as RefCounted
    var store: RefCounted=account.get("_store") as RefCounted
    if master==null or store==null: return {}
    if current:
        if not store.call("b4c_anchor_ok") or store.call("b4c_write_scope"): return {}
    elif not store.call("support93_t3_scope"): return {}
    var runtime: RefCounted=master.get("_runtime") as RefCounted
    if runtime==null: return {}
    var index: RefCounted=runtime.get("_live_index") as RefCounted
    if index==null: return {}
    var state: Dictionary=h["state"]
    var cards: Dictionary={}
    for c in state["cards"]:
        var iid: int=int(c["m_card_inst_id"])
        if cards.has(iid): return {}
        cards[iid]=c
    var pair: Dictionary={}
    var seen: Dictionary={}
    for f in state["forms"]:
        var fid: int=int(f["m_form_idx"])
        if fid not in [0,8] or pair.has(fid): return {}
        var positions: Array=[null,null,null,null,null,null]
        for slot in f["m_slots"]:
            var pos: int=int(slot["m_pos"])
            var iid: int=int(slot["m_card_inst_id"])
            if pos<0 or pos>=6 or positions[pos]!=null or seen.has(iid) or not cards.has(iid): return {}
            var owner_iid: Variant=index.call("form_card_at",fid,pos)
            if owner_iid==null or int(owner_iid)!=iid: return {}
            seen[iid]=true
            var packet: Dictionary=cards[iid]
            var live: Dictionary=index.call("card_by_inst_id",iid)
            if live.is_empty(): return {}
            for key in ["m_card_id","m_level","m_NowHp","m_NowMaxHp","m_NowDamagedState"]:
                if not live.has(key) or int(live[key])!=int(packet[key]): return {}
            var gear: Dictionary={}
            for equipment in packet["m_slots"]:
                var p: int=int(equipment["m_slot_idx"])
                var g: Dictionary=equipment["m_fabao"]
                var eid: int=int(g["m_fabao_inst_id"])
                var loc: Dictionary=index.call("owner_of_fabao",eid)
                if p<0 or p>=6 or gear.has(p) or loc.get("where")!="EQUIPPED" or int(loc.get("card",0))!=iid or int(loc.get("slot",-1))!=p: return {}
                gear[p]={"id":int(g["m_fabao_id"]),"instance_id":eid,"level":int(g["m_level"]),"enchant":int(g["m_enchant_level"])}
            var attr: Dictionary=account.call("ui_attributes",iid)
            if not attr.get("ok",false): return {}
            positions[pos]={"pos":pos,"instance_id":iid,"card_id":int(packet["m_card_id"]),"level":int(packet["m_level"]),"damage":int(packet["m_NowDamagedState"]),"stored_hp":int(packet["m_NowHp"]),"stored_max_hp":int(packet["m_NowMaxHp"]),"gear":gear,"attributes":attr.duplicate(true),"packet":packet.duplicate(true)}
        pair[fid]=positions
    if pair.size()!=2 or not pair.has(0) or not pair.has(8): return {}
    # Never put support members into the main fighter array. Preserve holes and source position.
    if not store.call("_same",h,account.call("account_view")): return {}
    return {"ok":true,"generation":generation,"token":token,"form_id":0,"main_slots":pair[0],"support_slots":pair[8],"player_level":int(state["packet_context"]["m_level"]),"combat_authorized":false,"real_transport":false,"server_result_present":false}.duplicate(true)
