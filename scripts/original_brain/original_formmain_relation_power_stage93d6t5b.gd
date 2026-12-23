extends RefCounted
const Relation=preload("res://scripts/original_brain/original_full_relation_readonly_stage93d6t5a.gd")
const Power=preload("res://scripts/original_brain/original_formation_power_readonly_stage93d6t5.gd")
const Attr=preload("res://scripts/original_brain/original_full_catalog_attributes_stage57.gd")
var relation: RefCounted=Relation.new()
var power: RefCounted=Power.new()
func display_rows(raw: Dictionary,iid: int,forms: Dictionary) -> Array:
    var grouped: Dictionary=relation.call("groups",raw["relations"])
    var evaluation: Dictionary=relation.call("evaluate",grouped,iid,forms,0)
    if not evaluation.has("groups"): return []
    var out: Array=[]
    for key in grouped:
        var r: Dictionary=evaluation["groups"][key].duplicate(true)
        r["group"]=key;out.append(r)
    # Lua orders descending by sort_value; equal-priority ties have no source comparator.
    out.sort_custom(func(a: Dictionary,b: Dictionary):
        if a["sort"]==b["sort"]: return int(a["group"])<int(b["group"])
        return int(a["sort"])>int(b["sort"]))
    return out
func equipment_rows(raw: Dictionary,packet: Dictionary) -> Array:
    var items: Array=raw["equipment"]
    if items.is_empty(): return []
    var first: String=str(items[0]["c_name"]);var last: String=""
    for item in items:
        if str(item["c_name"])!=first: last=str(item["c_name"])
    var out: Array=[]
    for title in [first,last]:
        if title.is_empty(): continue
        var active: bool=false
        for item in items:
            if item["c_name"]!=title: continue
            for slot in packet["m_slots"]:
                if int(slot["m_fabao"]["m_fabao_id"])==int(item["id"]): active=true
        var rx:=RegEx.new();rx.compile("【(.*?)】(.*?)【(.*?)】")
        var parts: Array=[]
        for match_ in rx.search_all(title):
            parts.append({"route":match_.get_string(1),"text":match_.get_string(2)})
        out.append({"source":title,"active":active,"parts":parts})
    return out
func read(account: RefCounted,gen: int,token: String,iid: int) -> Dictionary:
    if account==null or not account.has_method("account_view") or not account.has_method("ui_attributes"): return {}
    var h: Dictionary=account.call("account_view")
    if h.is_empty() or int(h.get("generation",0))!=gen or h.get("token","")!=token or h.get("real_player_bound",true) or int(h.get("master_blocked",0))!=14: return {}
    var master: RefCounted=account.get("_master") as RefCounted
    var store: RefCounted=account.get("_store") as RefCounted
    if master==null or store==null: return {}
    var runtime: RefCounted=master.get("_runtime") as RefCounted
    if runtime==null: return {}
    var index: RefCounted=runtime.get("_live_index") as RefCounted
    if index==null: return {}
    var cards: Dictionary={};var forms: Dictionary={};var seen: Dictionary={}
    for c in h["state"]["cards"]:
        var id: int=int(c["m_card_inst_id"])
        if cards.has(id): return {}
        cards[id]=c
    for f in h["state"]["forms"]:
        var fid: int=int(f["m_form_idx"])
        if fid not in [0,8] or forms.has(str(fid)): return {}
        var members: Array=[]
        for slot in f["m_slots"]:
            var id: int=int(slot["m_card_inst_id"]);var pos: int=int(slot["m_pos"])
            if seen.has(id) or not cards.has(id) or pos<0 or pos>=6: return {}
            var indexed: Variant=index.call("form_card_at",fid,pos)
            if indexed==null or int(indexed)!=id: return {}
            seen[id]=true;members.append({"inst_id":id,"card_id":int(cards[id]["m_card_id"])})
        forms[str(fid)]=members
    if forms.size()!=2 or not seen.has(iid): return {}
    var packet: Dictionary=cards[iid];var live: Dictionary=index.call("card_by_inst_id",iid)
    if live.is_empty() or int(live["m_card_id"])!=int(packet["m_card_id"]) or int(live["m_level"])!=int(packet["m_level"]): return {}
    for slot in packet["m_slots"]:
        var loc: Dictionary=index.call("owner_of_fabao",int(slot["m_fabao"]["m_fabao_inst_id"]))
        if loc.get("where")!="EQUIPPED" or int(loc.get("card",0))!=iid or int(loc.get("slot",-1))!=int(slot["m_slot_idx"]): return {}
    var raw: Dictionary=relation.call("raw",int(packet["m_card_id"]))
    if raw.is_empty(): return {}
    # SCCard.GetCapByInstId normalizes RECENTLY_FIGHT_FORM to the main pair, even for a selected support member.
    var attr: Dictionary=Attr.new().call("read_attributes",index,iid,0,0.0,0.0)
    var cap: Dictionary=power.call("calculate",{"packet":packet,"attributes":attr},gen,token,iid,0)
    if cap.is_empty() or not store.call("_same",h,account.call("account_view")): return {}
    return {"ok":true,"generation":gen,"token":token,"iid":iid,"card_id":int(packet["m_card_id"]),"power":cap["cap"],"power_attributes":attr,"relations":display_rows(raw,iid,forms),"equipment":equipment_rows(raw,packet),"read_only":true}
