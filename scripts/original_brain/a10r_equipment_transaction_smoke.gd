extends SceneTree
const Record=preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Owner=preload("res://scripts/original_brain/original_card_fabao_form_owner_stage28.gd")
const Index=preload("res://scripts/original_brain/original_card_fabao_form_live_index_stage29.gd")
const Attr=preload("res://scripts/original_brain/original_full_catalog_attributes_stage57.gd")
const Port=preload("res://scripts/original_brain/original_full_catalog_equipment_response_stage58.gd")
var checks: int=0
var trace: Array=[]
var index: RefCounted
var owner: RefCounted
var port: RefCounted
var attr: RefCounted=Attr.new()
var observed_ok: bool=true
var reentrant_blocked: bool=false
func check(ok: bool,label: String) -> bool:
    if not ok:
        push_error("A10R_CHECK_FAIL "+label)
        quit(2)
        return false
    checks+=1
    print("A10R_CHECK_PASS "+label)
    return true
func _initialize() -> void:
    call_deferred("_run")
func gear(fid: int,iid: int) -> Dictionary:
    return {"m_fabao_id":fid,"m_fabao_inst_id":iid,"m_level":3,"m_enchant_level":1,"m_enchant_prop_id1":151,"m_enchant_prop_id2":200,"m_enchant_prop_id3":0}
func wire(cid: int,iid: int) -> Dictionary:
    return {"m_card_id":cid,"m_card_inst_id":iid,"m_level":30 if iid==1 else 12,"m_NowHp":7,"m_slots":[]}
func gear_str(fb: Dictionary) -> String:
    return "%d:%d:%d" % [fb["m_fabao_inst_id"],fb["m_level"],fb["power"]]
func observe(arg: Variant,name: String) -> void:
    var bag: PackedStringArray=[]
    for f in owner.get("_bag"): bag.append(gear_str(f))
    var parts: PackedStringArray=[name+":"+str(arg),"B="+",".join(bag)]
    for c in owner.get("_cards"):
        var slots: PackedStringArray=[]
        for s in c["m_slots"]: slots.append(str(s["m_slot_idx"])+":"+gear_str(s["m_fabao"]))
        parts.append("C"+str(c["m_card_inst_id"])+"="+",".join(slots))
    trace.append("|".join(parts))
    observed_ok=observed_ok and bool(index.call("_state_ok")) and bool(attr.call("read_attributes",index,1,null,0.0,0.0).get("ok",false))
    if trace.size()==1: reentrant_blocked=not port.call("level_success","reentrant",101,5).get("ok",true)
func _run() -> void:
    var rec: RefCounted=Record.new()
    owner=Owner.new()
    index=Index.new()
    port=Port.new()
    var bag: Array=[gear(221111001,101),gear(221111001,102),gear(221111001,103),gear(257100601,104)]
    var cards: Array=[wire(156502004,1),wire(156502005,2)]
    var forms: Array=[{"m_form_idx":0,"m_slots":[{"m_pos":0,"m_card_inst_id":1}]},{"m_form_idx":8,"m_slots":[{"m_pos":0,"m_card_inst_id":2}]}]
    if not check(owner.call("open_isolated",rec) and owner.call("stage_full_catalog_subset",cards,bag,forms).get("ok",false) and owner.call("run_source_onloaded_subset").get("ok",false) and index.call("attach_full_catalog_readonly",rec,owner),"EXISTING_FULL_GRAPH"): return
    if not check(port.call("attach",index) and not Port.new().call("attach",index),"EXCLUSIVE_PORT"): return
    var bus: RefCounted=owner.get("_bus")
    var t1: int=bus.call("add_listener","Event_FabaoList_Changed",observe.bind("Event_FabaoList_Changed"))
    var t2: int=bus.call("add_listener","Event_Card_Changed",observe.bind("Event_Card_Changed"))
    var a: Dictionary=index.call("card_by_inst_id",1)
    var g: Dictionary=index.call("fabao_by_inst_id",101)
    var h: Dictionary=index.call("fabao_by_inst_id",104)
    var bare: Dictionary=attr.call("read_attributes",index,1,null,0.0,0.0)
    if not check(bare.get("ok",false) and not port.call("equip_success","wrong_type",1,3,101,false,0).get("ok",true) and not port.call("equip_success","wrong_host",1,0,101,true,2).get("ok",true) and not port.call("equip_success","locked",2,2,101,false,0).get("ok",true) and trace.is_empty() and index.call("revision")==1,"PRECHECK_NO_WRITE"): return
    if not check(port.call("equip_success","e1",1,0,101,false,0).get("ok",false) and is_same(g,index.call("fabao_by_inst_id",101)),"BAG_EQUIP_ALIAS"): return
    if not check(reentrant_blocked and not port.call("equip_success","e1",1,0,101,false,0).get("ok",true),"REPLAY_AND_REENTRY_BLOCKED"): return
    var equipped: Dictionary=attr.call("read_attributes",index,1,null,0.0,0.0)
    if not check(equipped.get("ok",false) and equipped["att"]>bare["att"] and a["m_NowHp"]==7,"ATTRIBUTE_LINK"): return
    if not check(port.call("equip_success","e2",1,2,102,false,0).get("ok",false),"SECOND_SLOT"): return
    if not check(port.call("equip_success","e3",1,2,101,true,1).get("ok",false) and index.call("owner_of_fabao",101).get("slot")==2 and index.call("owner_of_fabao",102).get("slot")==0,"SAME_CARD_SWAP"): return
    if not check(port.call("equip_success","e4",1,2,103,false,0).get("ok",false) and is_same(g,owner.call("bag_alias",101)) and g["m_host"]==-1,"REPLACE_RETURNS_OLD"): return
    if not check(port.call("equip_success","e5",2,0,103,true,1).get("ok",false) and index.call("owner_of_fabao",103).get("card")==2,"CROSS_CARD_TRANSFER"): return
    if not check(port.call("equip_success","e6",1,3,104,false,0).get("ok",false) and is_same(h,index.call("fabao_by_inst_id",104)),"AUXILIARY_EQUIP"): return
    if not check(port.call("level_success","l1",104,4).get("ok",false) and h["m_level"]==4 and h["power"]==0,"EQUIPPED_FULL_FILL"): return
    if not check(port.call("level_success","l2",101,4).get("ok",false) and g["power"]==96 and g["m_level"]==4,"BAG_FULL_FILL"): return
    if not check(port.call("unequip_success","u1",1,0).get("ok",false) and index.call("owner_of_fabao",102).get("where")=="BAG","UNEQUIP_ONE"): return
    if not check(port.call("unequip_success","u2",1,0,true).get("ok",false) and a["m_slots"].is_empty(),"UNEQUIP_ALL"): return
    if not check(port.call("unequip_success","u3",2,0,true).get("ok",false) and owner.get("_bag").size()==4,"CONSERVATION"): return
    var oracle: Variant=JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A10R_EQUIPMENT_EVENT_ORACLE.json"))
    if trace!=oracle.get("events",[]): print("A10R_TRACE ",JSON.stringify(trace))
    if not check(trace.size()==21 and trace==oracle.get("events",[]),"SOURCE_EVENT_SNAPSHOTS"): return
    if not check(observed_ok and index.call("revision")==22 and attr.call("read_attributes",index,1,null,0.0,0.0)==bare and a["m_NowHp"]==7,"INDEX_AND_ATTRIBUTE_AT_EVENT_BOUNDARIES"): return
    if not check(not index.call("change_fabao_level",101,5).get("ok",true) and not index.call("equip_from_bag",1,0,101).get("ok",true) and cards[0]["m_slots"].is_empty() and bag[0]["m_level"]==3,"LEGACY_AND_INPUT_FENCES"): return
    bus.call("remove_listener","Event_FabaoList_Changed",t1)
    bus.call("remove_listener","Event_Card_Changed",t2)
    port.call("close")
    index.call("close_quarantine")
    owner.call("close_isolated")
    if not check(not port.call("level_success","late",101,5).get("ok",true) and rec.get("m_info")==null and not owner.call("can_bind_master"),"CLOSED_MASTER_FENCE"): return
    print("A10R_EQUIPMENT_TRANSACTION_SMOKE_PASS checks=%d master_blocked=14"%checks)
    quit(0)
