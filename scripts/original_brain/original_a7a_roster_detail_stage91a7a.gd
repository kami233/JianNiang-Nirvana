extends "res://scripts/original_brain/original_a6a_roster_detail_page_stage91a6a.gd"
# V13 only, original detail and equipment renderer retained; no asset writes.
func detail_read(iid: int) -> Dictionary:
    if OS.get_environment("JN_O11A7A_EXPLICIT_TEST")!="1" or OS.get_environment("JN_O11A7_EXPLICIT_TEST")!="1" or (_a5_generation!=13 and not (OS.get_environment("JN_O11A14A_EXPLICIT_TEST")=="1" and (_a5_generation==67 or (OS.get_environment("JN_O11A14B_EXPLICIT_TEST")=="1" and _a5_generation>=67)))):
        return {"ok":false,"reason":"A7A_SCOPE_DENIED"}
    return super.detail_read(iid)
# Stage28 equipped_alias writes m_host/m_slot to the source object. This read-only
# projection uses the already validated live topology and copies only the host slot.
func _equipped_readonly(index: RefCounted,iid: int,pos: int,fid: int) -> Dictionary:
    var loc: Dictionary=index.call("owner_of_fabao",fid)
    if loc.get("where")!="EQUIPPED" or int(loc.get("card",0))!=iid or int(loc.get("slot",-1))!=pos: return {}
    var live_card: Dictionary=index.call("card_by_inst_id",iid)
    if live_card.is_empty() or int(live_card.get("m_card_inst_id",0))!=iid: return {}
    var found: Dictionary={}
    for slot in live_card["m_slots"]:
        if int(slot["m_slot_idx"])!=pos: continue
        if not found.is_empty() or int(slot["m_fabao"].get("m_fabao_inst_id",0))!=fid: return {}
        found=slot["m_fabao"].duplicate(true)
    return found
func formation_read() -> Dictionary:
    if OS.get_environment("JN_O11A7A_EXPLICIT_TEST")!="1" or _a5_owner==null or _a5_generation!=13 or not _status.get("ok",false): return {"ok":false,"reason":"A7A_SCOPE_DENIED"}
    var v: Dictionary=_a5_owner.call("account_view")
    if v.is_empty() or v.get("token","")!=_a5_token or int(v.get("generation",0))!=13: return {"ok":false,"reason":"A7A_STALE"}
    var master: RefCounted=_a5_owner.get("_master") as RefCounted
    if master==null: return {"ok":false,"reason":"A7A_NO_MASTER"}
    var runtime: RefCounted=master.get("_runtime") as RefCounted
    if runtime==null: return {"ok":false,"reason":"A7A_NO_RUNTIME"}
    var index: RefCounted=runtime.get("_live_index") as RefCounted
    if index==null: return {"ok":false,"reason":"A7A_NO_INDEX"}
    var forms: Array=[]
    var seen: Dictionary={}
    var catalog: RefCounted=Catalog.new()
    for f in v["state"]["forms"]:
        var fi: int=int(f["m_form_idx"])
        if fi not in [0,8]: return {"ok":false,"reason":"A7A_FORM_SCOPE"}
        var members: Array=[]
        for s in f["m_slots"]:
            var pos: int=int(s["m_pos"])
            var iid: int=int(s["m_card_inst_id"])
            var indexed_iid: Variant=index.call("form_card_at",fi,pos)
            if seen.has(iid) or indexed_iid==null or int(indexed_iid)!=iid: return {"ok":false,"reason":"A7A_FORM_INDEX"}
            seen[iid]=true
            var d: Dictionary=detail_read(iid)
            if not d.get("ok",false) or not d.get("attributes",{}).get("ok",false): return {"ok":false,"reason":"A7A_ATTR"}
            var packet: Dictionary=d["packet"]
            var equipment: Array=[]
            for slot in packet["m_slots"]:
                var fb: Dictionary=slot["m_fabao"]
                var fid: int=int(fb["m_fabao_inst_id"])
                var loc: Dictionary=index.call("owner_of_fabao",fid)
                var indexed: Dictionary=_equipped_readonly(index,iid,int(slot["m_slot_idx"]),fid)
                if loc.get("where")!="EQUIPPED" or int(loc.get("card",0))!=iid or int(loc.get("slot",-1))!=int(slot["m_slot_idx"]) or indexed.is_empty(): return {"ok":false,"reason":"A7A_GEAR_INDEX"}
                for k in fb:
                    if not indexed.has(k) or typeof(indexed[k]) not in [TYPE_INT,TYPE_FLOAT] or typeof(fb[k]) not in [TYPE_INT,TYPE_FLOAT] or float(indexed[k])!=float(fb[k]): return {"ok":false,"reason":"A7A_GEAR_PACKET"}
                var cfg: Dictionary=catalog.call("config","Fabaos",int(fb["m_fabao_id"]))
                if cfg.is_empty(): return {"ok":false,"reason":"A7A_GEAR_CONFIG"}
                equipment.append({"slot":int(slot["m_slot_idx"]),"packet":fb.duplicate(true),"owner":loc,"config":cfg})
            members.append({"pos":pos,"iid":iid,"packet":packet,"attributes":d["attributes"],"equipment":equipment,"detail_render_ok":d.get("render_ok",false)})
        forms.append({"index":fi,"members":members})
    return {"ok":true,"generation":13,"token":_a5_token,"forms":forms,"gameplay_authorized":false}.duplicate(true)
func report() -> Dictionary:
    var d: Dictionary=super.report()
    d["scope"]="A7A_ISOLATED_V13_DETAIL"
    return d
