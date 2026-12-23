extends RefCounted
# Explicit formal-page bridge, synthetic FD account only. No legacy publisher.
const Account=preload("res://scripts/original_brain/original_canonical_serial_response_stage89fd.gd")
const AssistantAccount=preload("res://scripts/original_brain/original_canonical_assistant_response_stage89feca.gd")
const FormationAccount=preload("res://scripts/original_brain/original_canonical_formation_response_stage89fec.gd")
const ExtendedAccount=preload("res://scripts/original_brain/original_canonical_extra_equipment_response_stage89feb.gd")
const Catalog=preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const FullFill=preload("res://scripts/original_brain/original_full_catalog_fill_stage56.gd")
const Store=preload("res://scripts/original_brain/original_canonical_equipment_owner_stage89e.gd")
const SCOPE="ISOLATED_RESOURCE_JOURNAL_UI_READONLY"
const PROP_FIELDS=["m_enchant_level","m_enchant_exp","m_enchant_prop_id1","m_enchant_prop_id2","m_enchant_prop_id3"]
var _account: RefCounted
var _host: Node
var _host_handle: int=-1
var _page_ref: WeakRef
var _page_handle: int=-1
var _make_enabled: bool=false
var _feb_enabled: bool=false
var _fec_enabled: bool=false
var _feca_enabled: bool=false
func _deny(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason,"published":false,"scope":SCOPE,"gameplay_authorized":false,"master_blocked":14}
func open_session(host: Node,path: String) -> bool:
    if _account!=null or OS.get_environment("JN_O9FE_EXPLICIT_TEST")!="1": return false
    var use_feb: bool=OS.get_environment("JN_O9FEB_EXPLICIT_EXTRA")=="1"
    var use_fec: bool=OS.get_environment("JN_O9FEC_EXPLICIT_FORM") == "1"
    var use_feca: bool=OS.get_environment("JN_O9FECA_EXPLICIT_ASSISTANT")=="1"
    if use_fec and not use_feb: return false
    if use_feca and (not use_fec or not use_feb or OS.get_environment("JN_O9FEA_EXPLICIT_MAKE")!="1"): return false
    var a: RefCounted=AssistantAccount.new() if use_feca else (FormationAccount.new() if use_fec else (ExtendedAccount.new() if use_feb else Account.new()))
    if not a.call("open_session",host,path): return false
    _account=a
    _feb_enabled=use_feb
    _fec_enabled=use_fec
    _feca_enabled=use_feca
    _make_enabled=OS.get_environment("JN_O9FEA_EXPLICIT_MAKE")=="1"
    _host=host
    _host_handle=int(a.call("attach_view",host))
    if _host_handle<=0 or not read_state().get("ok",false):
        a.call("close_session")
        _account=null
        _host=null
        return false
    return true
func _view() -> Dictionary:
    if _account==null or not is_instance_valid(_host): return {}
    return _account.call("snapshot",_host,_host_handle)
func _row(raw: Dictionary,loc: Dictionary,host_cfg: Dictionary,cat: RefCounted,fill: RefCounted) -> Dictionary:
    var fb: Dictionary=raw.duplicate(true)
    for key in fb:
        fb[key]=int(fb[key])
    var iid: int=int(fb["m_fabao_inst_id"])
    var cfg: Dictionary=cat.call("config","Fabaos",int(fb["m_fabao_id"]))
    if cfg.is_empty(): return {}
    for key in ["name","color","c_icon","element_type","power","power_grow"]:
        if not cfg.has(key): return {}
    # Same A10P FillInfo used by the old isolated owner/replay path. Only a display copy.
    fill.call("fill_fabao",fb)
    # Exact O7C rule: committed instance properties win, including explicit zero.
    for key in PROP_FIELDS:
        if raw.has(key): fb[key]=int(raw[key])
        else: fb.erase(key)
    for key in ["element_type","power","color"]:
        if not fb.has(key): return {}
    fb["m_host"]=int(loc.get("card",-1))
    if loc["where"]=="EQUIPPED": fb["m_slot"]=int(loc["slot"])
    return {"ok":true,"instance_id":iid,"fabao":fb,"config":cfg,"location":loc,"host_name":str(host_cfg.get("name","")),"host_color":str(host_cfg.get("color","")),"authority":SCOPE,"gameplay_authorized":false}
func read_state() -> Dictionary:
    var v: Dictionary=_view()
    if not v.get("ok",false) or not v.get("state") is Dictionary: return _deny("FE_NO_CANONICAL_VIEW")
    var s: Dictionary=v["state"]
    if s.get("scope")!="O9D_EXPLICIT_TEST_ONLY": return _deny("FE_SCOPE")
    var cat: RefCounted=Catalog.new()
    var fill: RefCounted=FullFill.new()
    var rows: Array=[]
    var inventory: Array=[]
    var seen: Dictionary={}
    for g in s["bag"]:
        rows.append(_row(g,{"where":"BAG"},{},cat,fill))
    for card in s["cards"]:
        var cfg: Dictionary=cat.call("config","Cards",int(card["m_card_id"]))
        if cfg.is_empty(): return _deny("FE_HOST_CONFIG")
        for slot in card["m_slots"]:
            rows.append(_row(slot["m_fabao"],{"where":"EQUIPPED","card":int(card["m_card_inst_id"]),"slot":int(slot["m_slot_idx"])},cfg,cat,fill))
    for row in rows:
        if row.is_empty() or seen.has(row["instance_id"]): return _deny("FE_ROW")
        seen[row["instance_id"]]=true
        var fb: Dictionary=row["fabao"]
        var loc: Dictionary=row["location"]
        var inv: Dictionary={"id":int(fb["m_fabao_id"]),"instance_id":int(fb["m_fabao_inst_id"]),"level":int(fb["m_level"]),"host":int(loc.get("card",0)),"slot":int(loc.get("slot",-1)),"host_name":row["host_name"],"host_color":row["host_color"]}
        for key in PROP_FIELDS:
            if fb.has(key): inv[key]=fb[key]
        inventory.append(inv)
    var counts: Dictionary={"7011":0,"7012":0,"7013":0,"7014":0}
    for key in s["resources"]["items"]: counts[key]=int(s["resources"]["items"][key])
    var chips: Array=[]
    for key in s["resources"]["chips"]: chips.append({"m_item_id":int(key),"m_quantity":int(s["resources"]["chips"][key])})
    var roster: Array=[]
    if _fec_enabled:
        var projected: Dictionary=_form_roster(s)
        if not projected.get("ok",false): return _deny("FEC_FORM_ROSTER")
        roster=projected["rows"]
    # 30 is the explicit UI fixture level used by the certified O8C witness; not account authority.
    return {"ok":true,"scope":SCOPE,"generation":int(v["generation"]),"token":v["token"],"rows":rows,"inventory":inventory,"roster":roster,"level":50 if _make_enabled else 30,"counts":counts,"chip_rows":chips,"money":int(s["resources"]["m_money"]),"gold":int(s["resources"]["m_gold"]),"bag_count":s["bag"].size(),"gameplay_authorized":false,"master_blocked":14}
# Exact O7C roster contract; explicit form zero membership, not all owned cards.
func _form_roster(s: Dictionary) -> Dictionary:
    var found: Array=[]
    for form in s["forms"]:
        if int(form["m_form_idx"])==0: found.append(form)
    if found.size()!=1: return {}
    var members: Array=found[0]["m_slots"].duplicate(true)
    if members.is_empty() or members.size()>6: return {}
    members.sort_custom(func(a: Dictionary,b: Dictionary): return int(a["m_pos"])<int(b["m_pos"]))
    var cards: Dictionary={}
    for c in s["cards"]: cards[int(c["m_card_inst_id"])]=c
    var roster: Array=[]
    for member in members:
        var ci: int=int(member["m_card_inst_id"])
        if not cards.has(ci): return {}
        var c: Dictionary=cards[ci]
        var gear: Dictionary={}
        for sl in c["m_slots"]:
            var g: Dictionary=sl["m_fabao"]
            gear[int(sl["m_slot_idx"]) ]={"id":int(g["m_fabao_id"]),"instance_id":int(g["m_fabao_inst_id"]),"level":int(g["m_level"]),"enchant":int(g.get("m_enchant_level",-1))}
        roster.append({"instance_id":ci,"card_id":int(c["m_card_id"]),"level":int(c["m_level"]),"gear":gear})
    return {"ok":true,"rows":roster}
func form_enabled() -> bool:
    return _account!=null and _fec_enabled
func issue_form(page: Node,tx: String,code: int,packet: Dictionary,generation: int,token: String) -> Dictionary:
    if not form_enabled() or not code in [1056,1077]: return _deny("FEC_FORM_SCOPE")
    return _issue_page("_o8b_begin_from_form",page,tx,code,packet,generation,token)
func assistant_enabled() -> bool:
    return _account!=null and _feca_enabled
func issue_assistant_make(page: Node,tx: String,packet: Dictionary,generation: int,token: String) -> Dictionary:
    if not assistant_enabled() or packet.get("m_recipe_id")!=1237300101: return _deny("FECA_RECIPE_SCOPE")
    return _issue_page("_o8gdaa_begin_from_assistant",page,tx,1059,packet,generation,token)
func issue_assistant_sale(page: Node,tx: String,packet: Dictionary,generation: int,token: String) -> Dictionary:
    if not assistant_enabled(): return _deny("FECA_SALE_SCOPE")
    return _issue_page("_o8gdb_begin_assistant_sale",page,tx,1065,packet,generation,token)
func make_enabled() -> bool:
    return _account!=null and _make_enabled
func issue_enhance(page: Node,tx: String,code: int,packet: Dictionary,generation: int,token: String) -> Dictionary:
    if code!=1058 and (not _feb_enabled or not code in [1450,1451]): return _deny("FE_ROUTE_SCOPE")
    return _issue_page("_o8c_begin_from_list",page,tx,code,packet,generation,token)
func extra_enabled() -> bool:
    return _account!=null and _feb_enabled
func issue_sale(page: Node,tx: String,packet: Dictionary,generation: int,token: String) -> Dictionary:
    if not extra_enabled(): return _deny("FEB_SALE_SCOPE")
    return _issue_page("_o8d_begin_from_sale",page,tx,1065,packet,generation,token)
func issue_make(page: Node,tx: String,packet: Dictionary,generation: int,token: String) -> Dictionary:
    if not make_enabled() or not packet.get("m_recipe_id") in [1221111001,1241111001]: return _deny("FEA_RECIPE_SCOPE")
    return _issue_page("_o8f_begin_from_make",page,tx,1059,packet,generation,token)
func _issue_page(route: String,page: Node,tx: String,code: int,packet: Dictionary,generation: int,token: String) -> Dictionary:
    if _account==null or not is_instance_valid(page) or page!=_host.get("native_page_layer") or not page.is_inside_tree() or page.is_queued_for_deletion(): return _deny("FE_ROUTE_SCOPE")
    if _page_ref==null or _page_ref.get_ref()!=page:
        _page_handle=int(_account.call("attach_view",page))
        _page_ref=weakref(page)
    if _page_handle<=0: return _deny("FE_PAGE_LEASE")
    return _account.call("issue_route",route,page,_page_handle,tx,code,122,packet,generation,token)
func pending_for_ui() -> Dictionary:
    if _account==null: return {}
    var p: Dictionary=_account.call("pending_ticket")
    if not p.is_empty(): p["request_code"]=p["code"]
    return p
func accept(ticket: String,code: int,dest: int,response_code: int,body: Variant) -> Dictionary:
    if _account==null or not (code==1058 or (code==1059 and _make_enabled) or (_feb_enabled and code in [1450,1451,1065]) or (_fec_enabled and code in [1056,1077])): return _deny("FE_ROUTE_SCOPE")
    return _account.call("accept",ticket,code,dest,response_code,body)
func close_session() -> bool:
    if _account==null or not _account.call("close_session"): return false
    _account=null
    _make_enabled=false
    _feb_enabled=false
    _fec_enabled=false
    _feca_enabled=false
    _host=null
    _page_ref=null
    _page_handle=-1
    _host_handle=-1
    return true
