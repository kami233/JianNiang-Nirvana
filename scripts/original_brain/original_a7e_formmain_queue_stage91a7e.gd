extends "res://scripts/original_brain/original_a7b_formmain_readonly_stage91a7b.gd"
const PairView=preload("res://scripts/original_brain/original_a7e_selectform_pair_stage91a7e.gd")
const BattleView=preload("res://scripts/original_brain/original_a7e_formbattle_readonly_stage91a7e.gd")
var _pair: Dictionary={}
var _battle_view: Control
func bind_account_projection(f: Dictionary,account: Dictionary) -> bool:
    if OS.get_environment("JN_O11A7E_EXPLICIT_TEST")!="1": return false
    if not super.bind_account_projection(f,account): return false
    for form in f["forms"]:
        var rows: Array=[null,null,null,null,null,null]
        var fid: int=int(form["index"])
        for m in form["members"]:
            var pos: int=int(m["pos"]);var packet: Dictionary=m["packet"];var gear: Dictionary={}
            if pos<0 or pos>=6 or rows[pos]!=null: return false
            for item in m["equipment"]:
                var g: Dictionary=item["packet"]
                gear[int(item["slot"]) ]={"id":int(g["m_fabao_id"]),"instance_id":int(g["m_fabao_inst_id"]),"level":int(g["m_level"]),"enchant":int(g["m_enchant_level"])}
            rows[pos]={"instance_id":int(m["iid"]),"card_id":int(packet["m_card_id"]),"level":int(packet["m_level"]),"damage":int(packet["m_NowDamagedState"]),"gear":gear,"attributes":m["attributes"].duplicate(true)}
        _pair[fid]=rows
    if _pair.size()!=2 or not _pair.has(0) or not _pair.has(8): return false
    var btn: BaseButton=_panel.get_node("idListBtn") as BaseButton;btn.disabled=false
    return true
func set_queue_fixture(_forms: Dictionary,_count: int) -> bool: return false
func _open_queue() -> void:
    if OS.get_environment("JN_O11A7E_EXPLICIT_TEST")!="1" or _pair.is_empty() or _queue_busy or is_instance_valid(_queue) or is_instance_valid(_battle_view): return
    var q: Control=PairView.new()
    var iid: int=int(_cards[_selected]["iid"]) if _selected>=0 else -1
    var anchor: Control=_node(_panel,"idSelectSpr",Vector2(0,204.5),Vector2(640,647));anchor.z_index=112;anchor.add_child(q)
    if not q.call("bind_pair",_pair,_bound["token"],_level,_queue_form_id,iid):
        _panel.remove_child(anchor);anchor.queue_free();return
    _queue=q;q.position=Vector2(640,50)
    var up: Control=_node(_panel,"idSelectUp",Vector2(0,34),Vector2(640,260));up.z_index=1
    _image(up,"idTopStrip","UIPlay/FormMain/FormMain_up.png",Vector2(0,30),Vector2(0,1))
    var title: TextureRect=_image(up,"idTitleBG","UIPlay/FormMain/FormMain_titile_bk.png",Vector2(320,35))
    _label(title,"idTitleLabel","队 列",Vector2(title.size.x*0.5+9,35),30,"ffffff",Vector2(0.5,0.5),"UIFont/a11g2/30haohan.fnt")
    (_panel.get_node("idListBtn") as Control).hide();q.connect("form_changed",_queue_header);_queue_header(_queue_form_id)
    _queue_busy=true;queue_opened.emit(q)
    var t:=create_tween().set_parallel(true)
    t.tween_property(_panel.get_node("idEquipUp"),"position:x",-640.0,0.2);t.tween_property(_cover,"position:x",-640.0,0.2);t.tween_property(q,"position:x",0.0,0.2)
    await t.finished
    _queue_busy=false
func _queue_header(form_id: int) -> void:
    super._queue_header(form_id)
    var unknown: BaseButton=_panel.get_node_or_null("idDef") as BaseButton
    if unknown!=null: unknown.disabled=true # no defense snapshot: do not invent an empty one
func _back_or_close() -> void:
    if _queue_busy or is_instance_valid(_battle_view): return
    if not is_instance_valid(_queue):close_requested.emit();return
    var selected: int=int(_queue.call("report")["selected"])
    await super._back_or_close()
    if selected>0:
        for i in range(_cards.size()):
            if int(_cards[i]["iid"])==selected:_select(i);break
# Explicit harness entry only. The actual source SelectForm battle callback is still not owned.
func open_test_formbattle(iid: int,form_id: int,option_form: int,token: String) -> bool:
    if OS.get_environment("JN_O11A7E_EXPLICIT_TEST")!="1" or token!=_bound.get("token","BAD") or form_id!=0 or option_form!=0 or iid not in [901,902] or _queue_busy or is_instance_valid(_queue) or is_instance_valid(_battle_view):return false
    var rows: Array=[]
    for row in _pair.get(0,[]):
        if row is Dictionary:rows.append(row.duplicate(true))
    var p: Control=BattleView.new();add_child(p);p.call("configure")
    if not p.call("bind_account_context",rows,token,iid,form_id,option_form):remove_child(p);p.queue_free();return false
    _battle_view=p;_panel.hide()
    p.connect("close_requested",func():
        if is_instance_valid(p) and _battle_view==p:
            remove_child(p);p.queue_free();_battle_view=null;_panel.show())
    return true
func report() -> Dictionary:
    var r: Dictionary=super.report();r["scope"]="A7E_V13_FORMMAIN_READONLY";r["pair_only"]=true;r["global_form_count_known"]=false;return r
