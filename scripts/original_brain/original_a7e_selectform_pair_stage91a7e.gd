extends "res://scripts/original_brain/original_formal_selectform_stage81d.gd"
# A partial pair is NOT the original SCForm.formsLen. 8 is the admitted pair delta only.
var _pair_token: String=""
var _pair_bound: bool=false
func setup(_f: Dictionary,_lv: int,_fid: int,_b: bool,_s: int=-1,_st: bool=false,_count: int=-1) -> bool: return false
func bind_pair(forms: Dictionary,token: String,level: int,form_id: int,selected: int) -> bool:
    if OS.get_environment("JN_O11A7E_EXPLICIT_TEST")!="1" or _pair_bound or token.length()!=64 or level!=12 or form_id not in [0,8] or forms.size()!=2 or not forms.has(0) or not forms.has(8): return false
    var seen: Array=[]
    for fi in [0,8]:
        if not forms[fi] is Array or forms[fi].size()!=6: return false
        for i in range(6):
            var raw: Variant=forms[fi][i]
            if raw==null: continue
            if not raw is Dictionary: return false
            var iid: int=int(raw.get("instance_id",0));var cid: int=int(raw.get("card_id",0));var cfg: Dictionary=_catalog.call("config","Cards",cid)
            if iid<=0 or seen.has(iid) or cfg.is_empty() or int(raw.get("level",0))<1 or int(raw["level"])>int(cfg["level_max"]) or int(raw.get("damage",-1)) not in [0,1,2,3]: return false
            seen.append(iid)
    if not forms[0][0] is Dictionary or not forms[0][1] is Dictionary or not forms[8][0] is Dictionary: return false
    if seen!=[901,902,904] or forms[0][0].get("instance_id")!=901 or forms[0][1].get("instance_id")!=902 or forms[8][0].get("instance_id")!=904: return false
    _forms=forms.duplicate(true);_pair_token=token;_pair_bound=true;_form_count=8;_level=level;_form=form_id;_battle=false;_standalone=false;_selected=selected if selected!=902 else -1
    name="idPage_1";size=Vector2(640,647);mouse_filter=Control.MOUSE_FILTER_STOP
    _host=self;_body=_node(self,"UISelectForm",Vector2.ZERO,Vector2(640,647));_host_missing=_missing.duplicate()
    _rebuild_queue();return _missing.is_empty()
func change_form(form_id: int) -> void:
    if not _pair_bound or OS.get_environment("JN_O11A7E_EXPLICIT_TEST")!="1" or form_id not in [0,8] or form_id==_form: return
    _form=form_id;_selected=-1;_rebuild_queue();form_changed.emit(_form)
func _select_iid(iid: int) -> void:
    if iid<=0 or iid==902 or is_support(): return # locked support slot, hidden attack slot, and additions stay fenced
    super._select_iid(iid)
func _ask_equip() -> void: return # ordinary FormMain queue does not have a battle callback
func _rebuild_queue() -> void:
    super._rebuild_queue()
    var board: Node=_body.get_node_or_null("xxx")
    if board==null: return
    var rows: Array=_rows()
    for i in range(rows.size()):
        var slot: Control=board.get_node("idForm"+str(i+1)) as Control
        var row: Variant=rows[i]
        if not row is Dictionary: continue
        slot.set_meta("instance_id",int(row["instance_id"])) # hidden row remains represented in source position
        var pic: TextureRect=slot.get_node_or_null("idHeadImg") as TextureRect
        if pic==null: continue
        var atlas: AtlasTexture=pic.texture as AtlasTexture
        var cfg: Dictionary=_catalog.call("config","Cards",int(row["card_id"]))
        var damage: int=int(row["damage"])
        var suffix: int=damage-1 if damage>=2 else 0
        var tex: Texture2D=_tex("Cards/Alats/"+str(cfg["c_icon"])+"_"+str(suffix)+".png")
        if tex!=null and atlas!=null:
            var replacement:=AtlasTexture.new();replacement.atlas=tex;replacement.region=atlas.region;pic.texture=replacement
    for i in range(6):
        var tap: BaseButton=board.get_node("idForm"+str(i+1)).get_node_or_null("idTap") as BaseButton
        if tap!=null and (rows[i]==null or is_support()): tap.disabled=true
func report() -> Dictionary:
    var r: Dictionary=super.report()
    r["scope"]="A7E_PARTIAL_PAIR_READONLY";r["token"]=_pair_token;r["pair_offset"]=8;r["global_form_count_known"]=false;r["supplied_forms"]=[0,8];r["hidden_iids"]=[902] if _form==0 else []
    r["slot_iids"]=[]
    for row in _rows():r["slot_iids"].append(int(row["instance_id"]) if row is Dictionary else 0)
    return r
