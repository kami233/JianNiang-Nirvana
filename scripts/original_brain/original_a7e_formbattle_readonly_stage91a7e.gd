extends "res://scripts/original_brain/original_formal_formbattle_stage81c.gd"
# Explicit source OpenEquipFabao context test, no public battle caller or option write.
var _battle_token: String=""
var _battle_damage: Dictionary={}
func bind_context(_rows: Array,_lv: int,_iid: int,_fid: int) -> bool: return false
func bind_fixture(_rows: Array,_lv: int) -> bool: return false
func bind_wearing_inventory_fixture(_rows: Array) -> bool: return false
func _gesture_available() -> bool: return false
func _wearing_slot_hit(_cell: Control,_i: int) -> void: return
func _open_unload_confirm() -> void: return
func _open_wearing_candidates(_slot: int) -> bool: return false
func _o8b_submit_intent(_intent: Dictionary) -> void: return
func bind_account_context(rows: Array,token: String,iid: int,form_id: int,option_form: int) -> bool:
    if OS.get_environment("JN_O11A7E_EXPLICIT_TEST")!="1" or not _battle_token.is_empty() or token.length()!=64 or form_id!=0 or option_form!=0 or iid not in [901,902] or rows.size()!=2: return false
    var ids: Array=[];var attrs: Array=[]
    for row in rows:
        if not row is Dictionary or not row.get("attributes",{}).get("ok",false): return false
        ids.append(int(row["instance_id"]));attrs.append(row["attributes"].duplicate(true));_battle_damage[int(row["instance_id"])]=int(row["damage"])
    if ids!=[901,902]: return false
    if not super.bind_fixture(rows,12): return false
    for i in range(_cards.size()):_cards[i]["stats"]=attrs[i]
    _battle_token=token;_form_id=form_id;_selected=ids.find(iid);_rebuild()
    return _missing.is_empty()
func _portrait(p: Control,row: Dictionary) -> void:
    super._portrait(p,row)
    if row.is_empty(): return
    var pic: TextureRect=p.find_child("idHeadImg",true,false) as TextureRect
    if pic==null: return
    var atlas: AtlasTexture=pic.texture as AtlasTexture
    var damage: int=int(_battle_damage.get(int(row["iid"]),0));var suffix: int=damage-1 if damage>=2 else 0
    var tex: Texture2D=_tex("Cards/Alats/"+str(row["config"]["c_icon"])+"_"+str(suffix)+".png")
    if tex!=null and atlas!=null:
        var replacement:=AtlasTexture.new();replacement.atlas=tex;replacement.region=atlas.region;pic.texture=replacement
func report() -> Dictionary:
    var r: Dictionary=super.report();r["scope"]="A7E_FORMBATTLE_EXPLICIT_READONLY";r["token"]=_battle_token;r["option_context"]=0;r["option_persisted"]=false;r["stats_scope"]="A7_EXPLICIT_FORM0";return r
