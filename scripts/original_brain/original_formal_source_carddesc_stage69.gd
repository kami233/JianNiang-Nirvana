extends "res://scripts/original_brain/original_formal_owned_carddesc_stage68.gd"
# A11C: source identity detail branch, explicit fixture only. No live player authority.
const IdentityPath = "res://legacy_ui/original_brain/A11C_CARDDESC_SOURCE_IDENTITY.json"
var _identity: Dictionary = {}
var _identity_contract: Dictionary = {}

func configure_instance(projected: Dictionary) -> bool:
    if not projected.get("ok",false) or projected.get("mode")!="LOCAL_INSTANCE_DETAIL_READONLY" or projected.get("live_player",true) or projected.get("gameplay_authorized",true): return false
    if not projected.get("attributes",{}).get("ok",false): return false
    var loaded: Variant=JSON.parse_string(FileAccess.get_file_as_string(IdentityPath))
    if not loaded is Dictionary: return false
    _identity_contract=loaded
    var cfg: Dictionary=projected.get("config",{})
    var cid: int=int(projected.get("card_id",0))
    var rec: Dictionary=_identity_contract.get("records",{}).get(str(cid),{})
    if rec.is_empty() and OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_STAGE7_LIVE")=="1" and not cfg.is_empty():
        var icon_u: String = str(cfg.get("c_icon", str(int(cfg.get("id", 0)))))
        var col_u: String = str(cfg.get("color", "orange"))
        var p_u: String = "Res/Cards/Alats/" + icon_u + "_0.png"
        var q_u: String = "Res/UIPlay/Lib/" + col_u + ".png"
        var s_u: String = str(cfg.get("c_huashi", ""))
        var tmpl_recs: Array = loaded.get("records", {}).values()
        rec = (tmpl_recs[0] as Dictionary).duplicate(true) if not tmpl_recs.is_empty() else {}
        rec["id"] = int(cfg.get("id", 0)); rec["name"] = str(cfg.get("name", ""))
        rec["icon"] = icon_u; rec["color"] = col_u; rec["portrait"] = p_u
        rec["quality"] = q_u if ResourceLoader.exists("res://legacy_res/" + q_u.trim_prefix("Res/")) else "Res/UIPlay/Lib/orange.png"
        rec["signature"] = ("Res/Cards/huashi/" + s_u + ".png") if (not s_u.is_empty() and ResourceLoader.exists("res://legacy_res/Cards/huashi/" + s_u + ".png")) else ""
        if rec.get("image_lib_record") is Dictionary:
            var ilr: Dictionary = rec["image_lib_record"]
            var cid_u: String = str(int(cfg.get("id", 0)))
            var lib_d: Dictionary = {}
            if FileAccess.file_exists("res://legacy_ui/original_brain/ImageLib.json"):
                var lp: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/ImageLib.json"))
                if lp is Dictionary:
                    lib_d = lp.get(cid_u, {})
                    if lib_d.is_empty() and cid_u.length() == 9 and cid_u.begins_with("13"): lib_d = lp.get("14" + cid_u.substr(2), {})
                    if lib_d.is_empty() and cid_u.length() == 9: lib_d = lp.get("15" + cid_u.substr(2), {})
            var prof_map: Dictionary = {1: "战列舰", 2: "潜艇", 3: "护卫舰", 4: "驱逐舰", 5: "航空母舰", 6: "巡洋舰"}
            var prof_i: int = int(lib_d.get("profession_id", int(cfg.get("c_profession", 6))))
            var prof_txt: String = str(lib_d.get("profession", ""))
            if prof_txt.is_empty(): prof_txt = str(prof_map.get(prof_i, "战舰"))
            var cls_txt: String = str(lib_d.get("type", ""))
            if cls_txt.is_empty(): cls_txt = str(cfg.get("name", "")).rstrip("+0123456789").trim_suffix("号") + "级"
            var nat_txt: String = str(lib_d.get("nation", ""))
            if nat_txt.is_empty(): nat_txt = "中国"
            ilr["id"] = int(cfg.get("id", 0))
            ilr["class"] = cls_txt
            ilr["countries"] = nat_txt
            ilr["profession"] = prof_i
            ilr["huashi"] = str(lib_d.get("huashi", ""))
            rec["profession_text"] = prof_txt
            var desc_d: Dictionary = projected.get("desc", {}) if projected.get("desc") is Dictionary else {}
            var story_s: String = str(lib_d.get("desc", desc_d.get("c_story", desc_d.get("c_desc", ""))))
            var from_s: String = str(desc_d.get("c_from", ""))
            rec["card_story"] = {"c_from": from_s, "c_story": story_s}
    if rec.is_empty() or int(cfg.get("id",0))!=cid or cfg.get("name")!=rec.get("name") or str(cfg.get("c_icon"))!=rec.get("icon") or cfg.get("color")!=rec.get("color"): return false
    for k in ["portrait","quality","signature"]:
        var p: String=rec[k]
        if not p.is_empty() and not ResourceLoader.exists("res://legacy_res/"+p.trim_prefix("Res/")): return false
    _instance_view=projected.duplicate(true)
    _identity=rec.duplicate(true)
    return true

func setup() -> void:
    if _identity.is_empty(): return
    super.setup()
    name="A11C_Formal_Source_CardDesc"
    set_meta("a11c_scope","SOURCE_DETAIL_FIXTURE_ONLY")
    # A8C's static relation binder is specific to Ninghai; never run it here.
    if is_instance_valid(_a8c_binding):
        _a8c_binding.set_process(false)
        _a8c_binding.queue_free()
        _a8c_binding=null

func _activate_page(number: int) -> void:
    if _identity.is_empty() or (number!=1 and not (number==3 and get_meta("a11d_equipment_fixture",false))): return
    # card_static_preview.setup loads the Ninghai seed before calling this virtual method.
    # Replace the entire seed before the original native layer or timeline reads it.
    data={"base_card":_instance_view["config"].duplicate(true),"image_lib_record":_identity["image_lib_record"].duplicate(true),"card_story":_identity["card_story"].duplicate(true)}
    super._activate_page(number)

func _lang(key: int) -> String:
    return str(_identity_contract["languages"].get("UI_CARDDESC_"+str(key),""))

func _buff(key: String) -> String:
    return str(_identity_contract["buff_text"].get(key,""))

func _source_text(fx: Control, sid: String, value: String, origin: String, px: int=25, x: float=0.0, w: float=210.0, h: float=40.0, grey: bool=false, wrap: bool=false) -> void:
    # Bypass the A11B/A8C stat rewrite. Preserve native source binder positions.
    var ok: bool=bool(fx.call("bind_source_text",sid,value,px,x,w,h,grey,wrap))
    info_source_bindings[sid]={"bound":ok,"origin":origin,"text":value}
    if not ok: info_unresolved.append(sid)

func _bind_known_static_content() -> void:
    if _fx_nodes.size()!=2:
        info_unresolved.append("SOURCE_TIMELINE_COUNT")
        return
    var top: Control=_fx_nodes[0]
    var lower: Control=_fx_nodes[1]
    var img: Dictionary=_identity["image_lib_record"]
    var story: Dictionary=_identity["card_story"]
    _source_text(top,"idTujian_zi_A_01",_identity["name"],"Cards.name",30)
    _source_text(top,"idTujian_zi_A_02",img["class"],"ImageLib.class",30)
    _source_text(top,"idTujian_zi_A_03",_identity["profession_text"],"cn.txt.UI_CARDDESC",30)
    _source_text(top,"idTujian_zi_A_04",img["countries"],"ImageLib.countries",30)
    _info_sprite(top,"idTujian_pinzhi_A",_identity["quality"],"Cards.color")
    if not str(_identity["signature"]).is_empty():
        _info_sprite(top,"idTujian_qianming",_identity["signature"],"ImageLib.huashi")
    var attrs: Dictionary=_instance_view["attributes"]
    _source_text(lower,"idLV",_a8e_level_label({}),"SCCard.instance.level")
    _source_text(lower,"idTujian_zi_A_07",_lang(10)+str(int(attrs["hp"])),"cn.txt+GetHpAttandDefNum",25,-70)
    _source_text(lower,"idTujian_zi_A_08",_lang(11)+str(int(attrs["att"])),"cn.txt+GetHpAttandDefNum",25,-70)
    _source_text(lower,"idTujian_zi_A_09",_lang(12)+str(int(attrs["def"])),"cn.txt+GetHpAttandDefNum",25,-70)
    _source_text(lower,"idTujian_zi_A_22",story["c_from"],"CardStory.c_from",25,-225,450,140,false,true)
    _source_text(lower,"idTujian_zi_A_23",story["c_story"],"CardStory.c_story",25,-225,450,140,false,true)
    var talent: Dictionary=_instance_view["desc"].get("talentList",{}).get("$n:1",{})
    if not talent.is_empty():
        _source_text(lower,"idTujian_zi_A_06",_buff(talent["type"])+str(int(floor(float(talent["val"])*100.0)))+"%","Levels.GetTextByBuff+talentList[1]",25,-115)
        var rule: Dictionary=_instance_view["desc"]["slotList"]
        var slots: Array=_instance_view["slots"]
        var fit: int=0
        var n: int=slots.size()
        for slot in slots:
            if slot["equipped"] and slot["fabao"].get("element_type")==slot["source_rule"].get("type"): fit+=1
        var val: float=float(rule["val"])*100.0
        if fit>0 and fit<n: val=val*fit/n
        _source_text(lower,"idTujian_zi_A_05",_buff(rule["type"])+str(int(floor(val)))+"%("+str(fit)+"/"+str(n)+")","SCCard.GetComposeInfo",25,-115,265,40,fit==0)
        if fit>0: _set_bound_color(lower,"idTujian_zi_A_05",Color("ffd15f"))
    var special: Dictionary=_instance_view["desc"].get("spFabaoList",{})
    var first: Dictionary=special.get("$n:1",{})
    if not first.is_empty():
        var has_special: bool=false
        for slot in _instance_view["slots"]:
            if not slot["equipped"]: continue
            for sp in special.values():
                if sp is Dictionary and int(sp.get("id",-1))==int(slot["fabao"].get("m_fabao_id",0)): has_special=true
        var ratio: float=float(first["power_ratio"])*100.0
        var ratio_text: String=str(int(ratio)) if ratio==floor(ratio) else str(ratio)
        _source_text(lower,"idTujian_zi_A_16",_lang(14)+_identity["special_name"]+"]","cn.txt+GetItemName",20,-100,255,42,not has_special)
        _source_text(lower,"idTujian_zi_A_17",_lang(13)+"+"+ratio_text+"%","CardDesc.spFabaoList[1]",20,-80,230,42,not has_special)
        if has_special:
            _set_bound_color(lower,"idTujian_zi_A_16",Color("ffcc4f"))
            _set_bound_color(lower,"idTujian_zi_A_17",Color("ffcc4f"))
    # Do not fabricate role-relation groups, voice playback, marriage, protection,
    # damaged artwork state or a live formation. Detail only; equipment tab fenced.
    set_meta("a11c_unresolved",["ROLE_RELATION_FORM_CONTEXT","VOICE_PLAYBACK","MARRIAGE_PROTECTION","DAMAGE_STATE","OWNED_EQUIPMENT_PAGE"])
    set_meta("a11c_cv",{"zh":_lang(19)+str(img["zhongyin"]),"jp":_lang(20)+str(img["riyin"])})
    if OS.get_environment("JN_O13_STAGE93D6T5C1_EXPLICIT_TEST")=="1" and _instance_view.has("t5c1_relation"):
        _t5c1_bind_relation(lower)

func _t5c1_bind_relation(lower: Control) -> void:
    var r: Dictionary=_instance_view["t5c1_relation"]
    var rows: Array=r["rows"]
    if not r.get("ok",false) or int(r["iid"])!=int(_instance_view["instance_id"]) or int(r["card_id"])!=int(_instance_view["card_id"]) or int(r["generation"])!=int(_instance_view["generation"]) or r["token"]!=_instance_view["token"] or rows.size()>4 or rows.is_empty(): return
    var all_ok: bool=true
    for i in range(rows.size()):
        var row: Dictionary=rows[i]
        var n: int=24+i*3
        var values: Array=[row["name"],row["bonus"],row["partner"]]
        var offsets: Array=[0.0,-73.0,-110.0]
        for j in range(3):
            var sid: String="idTujian_zi_A_"+str(n+j)
            _source_text(lower,sid,str(values[j]),"SCCard.GetRoleIstRelationList+UICardDesc",20,float(offsets[j]),210,35,int(row["enable"])==0)
            _set_bound_color(lower,sid,Color(str(row["color"])))
            all_ok=all_ok and bool(info_source_bindings.get(sid,{}).get("bound",false))
    if all_ok:
        var pending: Array=get_meta("a11c_unresolved",[])
        pending.erase("ROLE_RELATION_FORM_CONTEXT")
        set_meta("a11c_unresolved",pending)
    set_meta("t5c1_relation_bound",all_ok)


func _set_bound_color(fx: Control,sid: String,color: Color) -> void:
    var node: Node=fx.call("_original_node",sid)
    if is_instance_valid(node):
        var label: Label=node.find_child("A7J_LuaBound_"+sid,false,false) as Label
        if is_instance_valid(label): label.add_theme_color_override("font_color",color)

func identity_report() -> Dictionary:
    return _identity.duplicate(true)
