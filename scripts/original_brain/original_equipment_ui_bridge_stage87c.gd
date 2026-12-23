extends RefCounted
# Read-only bridge from the existing isolated O7B journal. No commit or save API.
const JournalScript=preload("res://scripts/original_brain/original_equipment_resource_journal_stage87b.gd")
const CatalogScript=preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const SCOPE="ISOLATED_RESOURCE_JOURNAL_UI_READONLY"
const PROP_FIELDS=["m_enchant_level","m_enchant_exp","m_enchant_prop_id1","m_enchant_prop_id2","m_enchant_prop_id3"]
var _journal: RefCounted
var _level: int=-1
var _roster_ids: Array=[]
var _generation: int=0
var _token: String=""
var _document: Dictionary={}
func _deny(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason,"scope":SCOPE,"gameplay_authorized":false,"master_blocked":14}
func attach(root_path: String,player_level: int,roster_ids: Array) -> bool:
    if _journal!=null or player_level<1 or player_level>100 or roster_ids.size()>6: return false
    var seen: Dictionary={}
    for iid in roster_ids:
        if not iid is int or iid<=0 or iid>4294967295 or seen.has(iid): return false
        seen[iid]=true
    # Do not attach to a project or its real save; underlying journal also enforces its own marker.
    var path: String=root_path.replace("\\","/").simplify_path()
    var project: String=ProjectSettings.globalize_path("res://").replace("\\","/").trim_suffix("/")
    var save_root: String=project.get_base_dir().path_join("_SAVE")
    var user_root: String=ProjectSettings.globalize_path("user://").replace("\\","/").trim_suffix("/")
    for denied in [project,save_root,user_root]:
        if path.to_lower()==denied.to_lower() or path.to_lower().begins_with(denied.to_lower()+"/"): return false
    var reader: RefCounted=JournalScript.new()
    if not reader.call("attach",path): return false
    _journal=reader; _level=player_level; _roster_ids=roster_ids.duplicate()
    if not read_state().get("ok",false):
        _journal=null; _level=-1; _roster_ids=[]; return false
    return true
func read_state() -> Dictionary:
    if _journal==null: return _deny("NO_ISOLATED_JOURNAL")
    var receipt: Dictionary=_journal.call("load_latest")
    if not receipt.get("ok",false) or not receipt.get("published",false): return _deny(str(receipt.get("reason","NO_COMMITTED_STATE")))
    var gen: int=int(receipt["generation"]); var token: String=str(receipt["token"])
    var doc: Dictionary=receipt["document"]
    if gen<_generation or (gen==_generation and token!=_token): return _deny("SESSION_ROLLBACK_OR_REWRITE")
    if _generation>0:
        var prefix: Dictionary=doc.duplicate(true)
        prefix["responses"]=prefix["responses"].slice(0,_generation-1)
        if JSON.stringify(prefix,"",true,true)!=JSON.stringify(_document,"",true,true): return _deny("SESSION_HISTORY_CHANGED")
    var p: Dictionary=receipt["projection"]
    if not p.get("ok",false) or p.get("gameplay_authorized",true) or p.get("master_blocked")!=14: return _deny("PROJECTION_UNQUALIFIED")
    var snap: Dictionary=p["snapshot"]
    var cat: RefCounted=CatalogScript.new()
    var raw_gear: Dictionary={}; var cards: Dictionary={}; var raw_locs: Dictionary={}
    for g in snap["m_fabao_set"]["m_fabaos"]:
        var iid: int=int(g["m_fabao_inst_id"])
        raw_gear[iid]=g; raw_locs[iid]={"where":"BAG"}
    for c in snap["m_card_set"]["m_cards"]:
        var ci: int=int(c["m_card_inst_id"])
        cards[ci]=c
        for sl in c["m_slots"]:
            var g: Dictionary=sl["m_fabao"]; var iid: int=int(g["m_fabao_inst_id"])
            raw_gear[iid]=g; raw_locs[iid]={"where":"EQUIPPED","card":ci,"slot":int(sl["m_slot_idx"])}
    var rows: Array=[]; var inventory: Array=[]; var by_id: Dictionary={}
    for rr in p["rows"]:
        var fb: Dictionary=rr["fabao"].duplicate(true); var loc: Dictionary=rr["location"].duplicate(true)
        var iid: int=int(fb["m_fabao_inst_id"]); var fid: int=int(fb["m_fabao_id"])
        var cfg: Dictionary=cat.call("config","Fabaos",fid)
        if by_id.has(iid) or not raw_gear.has(iid) or raw_locs[iid]!=loc or cfg.is_empty(): return _deny("STATE_ROW_MISMATCH")
        # Keep explicit committed instance fields, not defaults silently filled from config.
        for key in PROP_FIELDS:
            if raw_gear[iid].has(key): fb[key]=int(raw_gear[iid][key])
            else: fb.erase(key)
        var host: int=int(loc.get("card",0)); var slot: int=int(loc.get("slot",-1))
        var host_cfg: Dictionary={}
        if loc["where"]=="EQUIPPED":
            if not cards.has(host): return _deny("MISSING_HOST")
            host_cfg=cat.call("config","Cards",int(cards[host]["m_card_id"]))
            if host_cfg.is_empty(): return _deny("MISSING_HOST_CONFIG")
        var row: Dictionary={"ok":true,"instance_id":iid,"fabao":fb,"config":cfg,"location":loc,"host_name":str(host_cfg.get("name","")),"host_color":str(host_cfg.get("color","")),"authority":SCOPE,"gameplay_authorized":false}
        rows.append(row); by_id[iid]=row
        var witness: Dictionary={"id":fid,"instance_id":iid,"level":int(fb["m_level"]),"host":host,"slot":slot,"host_name":row["host_name"],"host_color":row["host_color"]}
        for key in PROP_FIELDS:
            if fb.has(key): witness[key]=fb[key]
        inventory.append(witness)
    if rows.size()!=raw_gear.size(): return _deny("ROW_COUNT_MISMATCH")
    var roster: Array=[]
    for ci in _roster_ids:
        if not cards.has(ci): return _deny("FORMATION_MEMBER_UNKNOWN")
        var c: Dictionary=cards[ci]
        var gear: Dictionary={}
        for sl in c["m_slots"]:
            var g: Dictionary=sl["m_fabao"]
            gear[int(sl["m_slot_idx"]) ]={"id":int(g["m_fabao_id"]),"instance_id":int(g["m_fabao_inst_id"]),"level":int(g["m_level"]),"enchant":int(g.get("m_enchant_level",-1))}
        roster.append({"instance_id":ci,"card_id":int(c["m_card_id"]),"level":int(c["m_level"]),"gear":gear})
    # The O7B envelope certifies complete ordinary item inventory. Chips stay separate.
    var counts: Dictionary={"7011":0,"7012":0,"7013":0,"7014":0}
    for it in p["item_rows"]: counts[str(int(it["m_item_id"]))]=int(it["m_quantity"])
    _generation=gen; _token=token; _document=doc.duplicate(true)
    return {"ok":true,"scope":SCOPE,"generation":gen,"token":token,"rows":rows,"inventory":inventory,"roster":roster,"level":_level,"counts":counts,"chip_rows":p["chip_rows"].duplicate(true),"money":int(p["m_money"]),"gold":int(p["m_gold"]),"bag_count":int(p["bag_count"]),"gameplay_authorized":false,"master_blocked":14}
