extends RefCounted
# Source-proven input channels only. No server damage formula, no effective power invented.
const T5C2BattleInputReader=preload("res://scripts/original_brain/original_battle_input_readonly_stage93d6t4.gd")
const Rel=preload("res://scripts/original_brain/original_full_relation_readonly_stage93d6t5a.gd")
const Catalog=preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const Fill=preload("res://scripts/original_brain/original_full_catalog_fill_stage56.gd")
const Power=preload("res://scripts/original_brain/original_formation_power_readonly_stage93d6t5.gd")
var rel: RefCounted=Rel.new()
var catalog: RefCounted=Catalog.new()
# Pure config projection: equipment IDs are not proof of ownership or legal equip.
func project(cid: int,iid: int,forms: Dictionary,ids: Array) -> Dictionary:
    var cfg: Dictionary=catalog.call("config","CardDesc",cid)
    var raw: Dictionary=rel.call("raw",cid)
    if cfg.is_empty() or raw.is_empty() or not cfg.get("talentList") is Dictionary: return {}
    var talents: Array=rel.call("numeric_rows",cfg["talentList"])
    if talents.size()!=cfg["talentList"].size(): return {}
    var grouped: Dictionary=rel.call("groups",raw["relations"])
    var evaluation: Dictionary=rel.call("evaluate",grouped,iid,forms,0)
    if not evaluation.has("groups"): return {}
    var damage: Array=[]
    for key in evaluation["groups"]:
        var row: Dictionary=evaluation["groups"][key]
        if row["kind"] in ["hurt+","hurt-"]:
            damage.append({"group":int(key),"kind":row["kind"],"val":row["val"],"enable":row["enable"]})
    damage.sort_custom(func(a: Dictionary,b: Dictionary): return int(a["group"])<int(b["group"]))
    var matches: Array=[];var active: bool=false
    for id in ids:
        if not catalog.call("_integer",id) or int(id)<=0 or catalog.call("config","Fabaos",int(id)).is_empty(): return {}
        var one: Array=[]
        for row in raw["equipment"]:
            if int(row["id"])==int(id):
                one.append({"id":int(row["id"]),"group":int(row["group"]),"power_ratio":row["power_ratio"]});active=true
        matches.append(one)
    return {"talents":talents,"damage_relations":damage,"equipment_matches":matches,"display_active":active,"display_ratio":null if raw["equipment"].is_empty() else raw["equipment"][0]["power_ratio"],"raw_equipment_count":raw["equipment"].size()}

# SCFabao.FillInfo exposes base power and two separate source metadata fields.
func gear_source(packet: Dictionary) -> Dictionary:
    var cfg: Dictionary=catalog.call("config","Fabaos",int(packet.get("m_fabao_id",0)))
    if cfg.is_empty() or int(packet.get("m_level",0))<1: return {}
    var copy_packet: Dictionary=packet.duplicate(true)
    Fill.new().call("fill_fabao",copy_packet)
    return {"id":int(packet["m_fabao_id"]),"instance_id":int(packet["m_fabao_inst_id"]),"level":int(packet["m_level"]),"base_power":copy_packet["power"],"c_special_cards":cfg.get("c_special_cards"),"c_power_ratio":cfg.get("c_power_ratio"),"element_type":cfg["element_type"]}

func read(account: RefCounted,gen: int,token: String) -> Dictionary:
    var input: Dictionary=T5C2BattleInputReader.read_current(account,gen,token,0)
    if input.is_empty(): return {}
    var h: Dictionary=account.call("account_view")
    if int(h.get("generation",0))!=gen or h.get("token","")!=token: return {}
    var forms: Dictionary={"0":[],"8":[]}
    for key in ["main_slots","support_slots"]:
        for row in input[key]:
            if row is Dictionary: forms["0" if key=="main_slots" else "8"].append({"inst_id":row["instance_id"],"card_id":row["card_id"]})
    for key in ["main_slots","support_slots"]:
        for row in input[key]:
            if not row is Dictionary: continue
            var ids: Array=[];var equipment: Array=[]
            for sl in row["packet"]["m_slots"]:
                var g: Dictionary=gear_source(sl["m_fabao"])
                if g.is_empty(): return {}
                g["slot"]=int(sl["m_slot_idx"]);ids.append(g["id"]);equipment.append(g)
            var m: Dictionary=project(int(row["card_id"]),int(row["instance_id"]),forms,ids)
            if m.is_empty(): return {}
            row["modifier_source"]=m;row["gear_source"]=equipment
            # These are SCFabao scoring terms, not battle damage coefficients.
            var score: Dictionary=Power.new().call("calculate",row,gen,token,int(row["instance_id"]),0 if key=="main_slots" else 8)
            if score.is_empty(): return {}
            row["gear_score_terms"]=score["gear"]
    var store: RefCounted=account.get("_store") as RefCounted
    if not store.call("_same",h,account.call("account_view")): return {}
    input["damage_formula_status"]="SERVER_FORMULA_UNAVAILABLE"
    input["effective_power_status"]="UNRESOLVED"
    return input.duplicate(true)
