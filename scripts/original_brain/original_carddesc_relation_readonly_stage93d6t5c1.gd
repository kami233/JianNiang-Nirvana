extends RefCounted
# CardDesc detail timeline projection; the certified T5A evaluator remains the owner of relation rules.
const Relations=preload("res://scripts/original_brain/original_full_relation_readonly_stage93d6t5a.gd")
const Catalog=preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const BUFF={"hp_max+":"生命","att+":"攻击","def+":"防御","hurt+":"伤害增加","hurt-":"伤害抵挡"}
var relation: RefCounted=Relations.new()
var catalog: RefCounted=Catalog.new()
func project(cid: int,iid: int,forms: Dictionary,form_id: int) -> Dictionary:
    var raw: Dictionary=relation.call("raw",cid)
    if raw.is_empty(): return {}
    var grouped: Dictionary=relation.call("groups",raw["relations"])
    var evaluated: Dictionary=relation.call("evaluate",grouped,iid,forms,form_id)
    if not evaluated.has("groups"): return {}
    var rows: Array=[]
    var first_rows: Dictionary={}
    for r in raw["relations"]:
        var key: String=str(int(r["group"]))
        if not first_rows.has(key): first_rows[key]=r
    for key in grouped:
        var r: Dictionary=evaluated["groups"][key]
        var other: int=int(first_rows[key]["card_id"])
        var cfg: Dictionary=catalog.call("config","Cards",other)
        if cfg.is_empty() or not BUFF.has(r["kind"]): return {}
        var active: bool=int(r["enable"])==1
        rows.append({"group":int(key),"name":str(r["name"]),"card_id":other,"kind":str(r["kind"]),"val":float(r["val"]),"first":bool(r["first"]),"second":bool(r["second"]),"enable":int(active),"sort":int(r["sort"]),"bonus":str(BUFF[r["kind"]])+"+"+str(int(floor(float(r["val"])*100.0)))+"%","partner":"与["+str(cfg["name"])+"]同队","color":"ffd15f" if active else "a8a8a8"})
    # Source orders by descending sort_value; equal-priority ties have no comparator.
    rows.sort_custom(func(a: Dictionary,b: Dictionary): return int(a["group"])<int(b["group"]) if a["sort"]==b["sort"] else int(a["sort"])>int(b["sort"]))
    return {"ok":true,"rows":rows,"card_id":cid,"iid":iid,"form_id":form_id,"raw_count":raw["relations"].size(),"read_only":true}
func read(account: RefCounted,gen: int,token: String,iid: int) -> Dictionary:
    if account==null or iid<=0: return {}
    var h: Dictionary=account.call("account_view")
    var roster: Dictionary=account.call("roster_read")
    if h.is_empty() or int(h.get("generation",0))!=gen or h.get("token","")!=token or h.get("real_player_bound",true) or int(h.get("master_blocked",0))!=14: return {}
    if not roster.get("ok",false) or int(roster.get("generation",0))!=gen or roster.get("token","")!=token: return {}
    var master: RefCounted=account.get("_master") as RefCounted
    var store: RefCounted=account.get("_store") as RefCounted
    if master==null or store==null: return {}
    var runtime: RefCounted=master.get("_runtime") as RefCounted
    if runtime==null: return {}
    var index: RefCounted=runtime.get("_live_index") as RefCounted
    if index==null: return {}
    var cards: Dictionary={}
    for c in roster["rows"]:
        var id: int=int(c["m_card_inst_id"])
        if cards.has(id): return {}
        cards[id]=c
    if not cards.has(iid): return {}
    var forms: Dictionary={};var seen: Dictionary={}
    for f in h["state"]["forms"]:
        var fid: int=int(f["m_form_idx"])
        if fid not in [0,8] or forms.has(str(fid)): return {}
        var members: Array=[]
        for sl in f["m_slots"]:
            var id: int=int(sl["m_card_inst_id"]);var pos: int=int(sl["m_pos"])
            if seen.has(id) or not cards.has(id): return {}
            var indexed: Variant=index.call("form_card_at",fid,pos)
            if indexed==null or int(indexed)!=id: return {}
            var live: Dictionary=index.call("card_by_inst_id",id)
            if live.is_empty() or int(live["m_card_id"])!=int(cards[id]["m_card_id"]): return {}
            seen[id]=true;members.append({"inst_id":id,"card_id":int(cards[id]["m_card_id"])})
        forms[str(fid)]=members
    if forms.size()!=2: return {}
    var live_owner: Dictionary=index.call("card_by_inst_id",iid)
    if live_owner.is_empty() or int(live_owner["m_card_id"])!=int(cards[iid]["m_card_id"]): return {}
    var out: Dictionary=project(int(cards[iid]["m_card_id"]),iid,forms,0)
    if out.is_empty() or not store.call("_same",h,account.call("account_view")): return {}
    out["generation"]=gen;out["token"]=token
    return out
