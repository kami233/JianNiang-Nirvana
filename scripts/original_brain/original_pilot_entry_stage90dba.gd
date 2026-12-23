extends Control
# Temporary explicitly selected pilot entry, not the certified UICreatePlayer replica.
const Gate=preload("res://scripts/original_brain/original_offline_profile_gate_stage90db.gd")
const Store=preload("res://scripts/original_brain/original_persistent_player_store_stage90cb.gd")
const CODES=[12,59,36]
const IDS=[154401002,151101006,151102005]
const NAMES=["维克斯号","伊丽莎白女王号","中山舰"]
var _gate: RefCounted
var _raw: String=""
var _approval: Dictionary={}
var _checked: Dictionary={}
var _aid: int=0
var _path: String=""
var _creating: bool=false
var _auto: bool=false
var _selected: int=12
var _selection: Control
var _message: Label
var _confirm: Button
var _choices: Array[Button]=[]
var _exit_button: Button
var _opened: bool=false
var _finished: bool=false
var _checks: int=0
var _view: Dictionary={}
var _dbb: bool=false
var _dbb_detail: Control
var _dbb_name: LineEdit
var _dbb_invite: LineEdit
var _dbb_head: int=0
var _dbb_heads: Array[Button]=[]
var _dbb_submit: Button
var _dbb_feedback: Label
var _dbb_checks: int=0
var _dbb_confirmed: bool=false
func _fail(reason: String) -> void:
    if _finished: return
    _finished=true
    if _gate!=null and _opened: _gate.call("close_profile")
    _opened=false
    push_error("A12O10DBA_CHECK_FAIL "+reason)
    get_tree().quit(2)
func _check(ok: bool, tag: String) -> bool:
    if not ok:
        _fail(tag)
        return false
    _checks+=1
    print("A12O10DBA_CHECK_PASS "+tag)
    return true
func _ready() -> void:
    name="OfflinePilotEntry90DBA"
    z_index=500
    size=Vector2(640,1138)
    mouse_filter=Control.MOUSE_FILTER_IGNORE
    _auto=OS.get_environment("JN_O10DBA_AUTOMATED_UI")=="1"
    call_deferred("_setup")
func _setup() -> void:
    for key in ["JN_O10A_EXPLICIT_TEST","JN_O10B_EXPLICIT_TEST","JN_O10C_EXPLICIT_TEST","JN_O10CA_EXPLICIT_TEST","JN_O10CB_EXPLICIT_TEST","JN_O10DA_EXPLICIT_TEST","JN_O10DB_EXPLICIT_PILOT"]: OS.set_environment(key,"1")
    OS.unset_environment("JN_O10DB_AUTOMATED_TEST")
    var base: String=OS.get_environment("JN_O9D_SANDBOX_ROOT")
    _aid=int(OS.get_environment("JN_O10DB_ACCOUNT"))
    var mode: String=OS.get_environment("JN_O10DBA_MODE")
    _creating=mode=="CREATE"
    _dbb=_creating and OS.get_environment("JN_O10DBB_TWO_PHASE")=="1"
    _dbc=_dbb and OS.get_environment("JN_O10DBC_SOURCE_VISUAL")=="1"
    if not _check(mode in ["CREATE","OPEN"] and _aid>0 and get_parent().scene_file_path=="res://Main.tscn","FORMAL_MAIN_ENTRY"): return
    _path=base.path_join("JN_A11O9D_o9e_cb_da_"+str(_aid))
    _raw=FileAccess.get_file_as_string(base.path_join("PROFILE.json"))
    var approval_value: Variant=JSON.parse_string(FileAccess.get_file_as_string(base.path_join("APPROVAL.json")))
    if not _check(approval_value is Dictionary and FileAccess.get_file_as_string(base.path_join("STARTED.sha256"))==_raw.sha256_text(),"PERSISTED_APPROVAL"): return
    _approval=approval_value
    _gate=Gate.new()
    _checked=_gate.call("validate_profile",_raw,_approval,_aid)
    if not _check(_checked.get("ok",false) and CODES.has(_checked.get("choice_code")),"APPROVED_PROFILE"): return
    if not _check(FileAccess.file_exists(_path.path_join("commit_000001.json"))!=_creating and _gate.call("profile_view").is_empty(),"NO_EARLY_OWNER"): return
    _selection=Control.new()
    _selection.size=size
    _selection.mouse_filter=Control.MOUSE_FILTER_STOP
    add_child(_selection)
    var bg:=ColorRect.new()
    bg.color=Color(0.035,0.07,0.105)
    bg.size=size
    _selection.add_child(bg)
    bg.mouse_filter=Control.MOUSE_FILTER_IGNORE
    _label(_selection,"离线试航 · 创角确认" if _creating else "离线试航 · 账户重开",Vector2(20,75),Vector2(600,65),30)
    _label(_selection,str(_checked["packet"]["m_name"])+"   ID "+str(_aid),Vector2(20,155),Vector2(600,45),23)
    _label(_selection,"已批准："+NAMES[CODES.find(_checked["choice_code"])],Vector2(20,210),Vector2(600,40),23)
    var original: String=ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir().path_join("base_sign/assets/Res/UILogin")
    for i in range(3):
        var b:=Button.new()
        b.name="StarterChoice"+str(CODES[i])
        b.position=Vector2(12+i*207,290)
        b.size=Vector2(202,335)
        b.text=NAMES[i]
        b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
        b.vertical_icon_alignment=VERTICAL_ALIGNMENT_TOP
        b.expand_icon=true
        var img:=Image.load_from_file(original.path_join("small-id"+str(i+1)+".png"))
        if img==null or img.is_empty():
            _fail("CREATION_IMAGE_MISSING")
            return
        b.icon=ImageTexture.create_from_image(img)
        b.toggle_mode=true
        b.pressed.connect(_choose.bind(i))
        _selection.add_child(b)
        _choices.append(b)
    _message=_label(_selection,"",Vector2(20,650),Vector2(600,95),21)
    _confirm=Button.new()
    _confirm.name="ConfirmApprovedProfile"
    _confirm.text="下一步" if _dbb else ("确认创角" if _creating else "进入母港")
    _confirm.position=Vector2(120,790)
    _confirm.size=Vector2(400,80)
    _confirm.pressed.connect(_confirm_choice)
    _selection.add_child(_confirm)
    var cancel:=Button.new()
    cancel.text="退出（不进入旧存档）"
    cancel.position=Vector2(120,900)
    cancel.size=Vector2(400,60)
    cancel.pressed.connect(_cancel)
    _selection.add_child(cancel)
    _choose(0 if _creating else CODES.find(_checked["choice_code"]))
    if not _check(_choices.size()==3 and _choices[0].icon!=null and _choices[1].icon!=null and _choices[2].icon!=null,"SOURCE_CHOICE_WIDGETS"): return
    if _dbc:
        _dbc_build_cards()
        if _auto and not _finished: _dbc_auto_cards.call_deferred()
        return
    if _auto:
        var wrong: int=(CODES.find(_checked["choice_code"])+1)%3
        _choices[wrong].pressed.emit()
        _confirm.pressed.emit()
        if not _check(not _opened and _gate.call("profile_view").is_empty() and FileAccess.file_exists(_path.path_join("commit_000001.json"))!=_creating,"WRONG_CHOICE_NO_BIND"): return
        _choices[CODES.find(_checked["choice_code"])].pressed.emit()
        _confirm.pressed.emit()
        if _dbb and not _finished: _dbb_auto_detail()
func _label(parent: Control, text_value: String, pos: Vector2, extent: Vector2, font_size: int) -> Label:
    var l:=Label.new()
    l.text=text_value
    l.position=pos
    l.size=extent
    l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
    l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
    l.add_theme_font_size_override("font_size",font_size)
    l.mouse_filter=Control.MOUSE_FILTER_IGNORE
    parent.add_child(l)
    return l
func _choose(index: int) -> void:
    _selected=CODES[index]
    for i in range(_choices.size()): _choices[i].set_pressed_no_signal(i==index)
    if _message!=null: _message.text="当前选择："+NAMES[index]+"\n必须与已批准的档案一致"
func _confirm_choice() -> void:
    if _opened or _finished: return
    if _selected!=int(_checked["choice_code"]):
        _message.text="选择与批准档案不符；未初始化资产。"
        return
    if _dbb and not _dbb_confirmed:
        _dbb_show_detail()
        return
    var opened: Dictionary=_gate.call("bind_profile",_path,_raw,_approval,_aid,_creating)
    if not _check(opened.get("ok",false),"APPROVED_BIND"): return
    _opened=true
    _view=_gate.call("profile_view")
    var cards: Array=_view.get("master",{}).get("cards",[])
    if not _check(cards.size()==1 and cards[0]["m_card_id"]==IDS[CODES.find(_selected)] and cards[0]["m_card_inst_id"]==1 and int(_view["generation"])>=1 and (not _creating or int(_view["generation"])==1),"SELECTED_SINGLE_CARD"): return
    var store: RefCounted=Store.new()
    var packet: Dictionary=store.call("packet_from_state",_view["state"])
    if not _check(not packet.is_empty() and packet["m_MyId"]==_aid and packet["m_name"]==_checked["packet"]["m_name"] and packet["m_money"]==_view["master"]["money"] and packet["m_money"]==_view["state"]["resources"]["m_money"] and packet["m_gold"]==_view["state"]["resources"]["m_gold"] and (not _creating or packet["m_money"]==10000),"LEDGER_PACKET_ONLY"): return
    if not _check(not _view["real_player_bound"] and _view["master_blocked"]==14 and _view["state"]["bag"].is_empty(),"PRIVATE_OWNER_FENCE"): return
    _selection.hide()
    _selection.queue_free()
    if _dbb_detail!=null:
        _dbb_detail.hide()
        _dbb_detail.queue_free()
    if not _check(get_parent().call("_dba_mount_pilot_shell",self,packet),"ORIGINAL_SHELL_MOUNTED"): return
    var hud: Control=get_parent().get("headinfo_source_bindings")
    var witness: Dictionary=hud.call("pilot_hud_witness")
    var labels: Dictionary=witness.get("labels",{})
    if not _check(witness.get("gm_timer_absent",false) and labels.get("idName")==packet["m_name"] and labels.get("idMoney")==str(int(packet["m_money"])) and labels.get("idGold")==str(int(packet["m_gold"])) and labels.get("idEnergyProgressText")=="100/100" and labels.size()==5,"ACTUAL_HUD_LABELS"): return
    if not _check(_all_locked(get_parent()),"LEGACY_ACTIONS_LOCKED"): return
    _label(self,"离线试航 · 只读母港\n"+NAMES[CODES.find(_selected)]+" · LV1 · 持有1张\n旧签到、装备等写入口未接管",Vector2(15,315),Vector2(610,130),22)
    _exit_button=Button.new()
    _exit_button.name="ExitPilot"
    _exit_button.text="退出试航"
    _exit_button.position=Vector2(200,510)
    _exit_button.size=Vector2(240,65)
    _exit_button.pressed.connect(_leave)
    add_child(_exit_button)
    print("A12O10DBA_HUD_WITNESS ",JSON.stringify({"account":_aid,"choice":_selected,"generation":_view["generation"],"labels":labels,"gm_timer_absent":true}))
    if _auto: _after_frames.call_deferred()
func _all_locked(node: Node) -> bool:
    if node==self: return true
    if node is BaseButton and not node.disabled: return false
    for child in node.get_children():
        if not _all_locked(child): return false
    return true
func _after_frames() -> void:
    await get_tree().create_timer(1.2).timeout
    var hud: Control=get_parent().get("headinfo_source_bindings")
    if not _check(hud.call("pilot_hud_witness").get("labels",{}).get("idMoney")==str(int(_view["master"]["money"])) and _gate.call("profile_view")["generation"]==_view["generation"],"HUD_STABLE_NO_GM_POLL"): return
    _exit_button.pressed.emit()
func _leave() -> void:
    if not _opened or _finished: return
    var ok: bool=_gate.call("close_profile")
    _opened=false
    if not _check(ok and _gate.call("profile_view").is_empty(),"OWNER_RELEASED"): return
    if _dbb and _auto:
        if not _dbb_check(_dbb_confirmed and _dbb_checks==10,"OWNER_RELEASE_AFTER_DETAIL"): return
        print("A12O10DBB_PASS checks=",_dbb_checks)
    _finished=true
    print("A12O10DBA_PASS mode=",("CREATE" if _creating else "OPEN")," checks=",_checks," master_blocked=14")
    get_tree().quit(0)
func _cancel() -> void:
    if _opened: _leave()
    else:
        _finished=true
        print("A12O10DBA_CANCELLED_NO_GENESIS")
        get_tree().quit(0)
func _exit_tree() -> void:
    if _opened and _gate!=null: _gate.call("close_profile")

# Source-aligned second-phase behavior on the explicit pilot route only.
# This is not a certified recreation of UICreatePlayer geometry or animation.
func _dbb_check(ok: bool, tag: String) -> bool:
    if not ok:
        _fail("DBB_"+tag)
        return false
    _dbb_checks+=1
    print("A12O10DBB_CHECK_PASS "+tag)
    return true
func _dbb_show_detail() -> void:
    if _dbb_detail!=null: return
    _selection.hide()
    _dbb_detail=Control.new()
    _dbb_detail.name="PilotCreationDetails"
    _dbb_detail.size=size
    _dbb_detail.mouse_filter=Control.MOUSE_FILTER_STOP
    add_child(_dbb_detail)
    var bg:=ColorRect.new()
    bg.color=Color(0.035,0.07,0.105)
    bg.size=size
    bg.mouse_filter=Control.MOUSE_FILTER_IGNORE
    _dbb_detail.add_child(bg)
    _label(_dbb_detail,"创建角色 · 离线试航确认",Vector2(20,70),Vector2(600,55),28)
    _label(_dbb_detail,NAMES[CODES.find(_selected)]+" · 已批准档案",Vector2(20,135),Vector2(600,50),22)
    var original: String=ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir().path_join("base_sign/assets/Res/Cards/head")
    for i in range(6):
        var b:=Button.new()
        b.name="idHead"+str(i+1)
        b.text="头像 "+str(i)
        b.position=Vector2(35+(i%3)*190,220+floori(float(i)/3.0)*145)
        b.size=Vector2(180,135)
        b.toggle_mode=true
        b.expand_icon=true
        b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
        b.vertical_icon_alignment=VERTICAL_ALIGNMENT_TOP
        var path: String=original.path_join("create-"+str(i)+".png")
        if FileAccess.file_exists(path):
            var image:=Image.load_from_file(path)
            if image!=null and not image.is_empty(): b.icon=ImageTexture.create_from_image(image)
        if b.icon==null: b.text+="（原图缺失）"
        b.pressed.connect(_dbb_choose_head.bind(i))
        _dbb_detail.add_child(b)
        _dbb_heads.append(b)
    _dbb_name=LineEdit.new()
    _dbb_name.name="idNameEdit"
    _dbb_name.position=Vector2(90,540)
    _dbb_name.size=Vector2(460,60)
    _dbb_name.placeholder_text="角色名"
    _dbb_name.max_length=20
    _dbb_name.text=str(_checked["packet"]["m_name"])
    _dbb_detail.add_child(_dbb_name)
    _dbb_invite=LineEdit.new()
    _dbb_invite.name="idCDKeyEdit"
    _dbb_invite.position=Vector2(90,625)
    _dbb_invite.size=Vector2(460,60)
    _dbb_invite.placeholder_text="邀请码（暂未接通）"
    _dbb_invite.max_length=20
    _dbb_detail.add_child(_dbb_invite)
    _dbb_feedback=_label(_dbb_detail,"头像及角色名必须与批准档案一致。",Vector2(20,700),Vector2(600,95),20)
    _dbb_submit=Button.new()
    _dbb_submit.name="idOkBtn"
    _dbb_submit.text="确认创建"
    _dbb_submit.position=Vector2(120,810)
    _dbb_submit.size=Vector2(400,80)
    _dbb_submit.pressed.connect(_dbb_submit_details)
    _dbb_detail.add_child(_dbb_submit)
    var cancel:=Button.new()
    cancel.text="退出（不发放资产）"
    cancel.position=Vector2(120,910)
    cancel.size=Vector2(400,65)
    cancel.pressed.connect(_cancel)
    _dbb_detail.add_child(cancel)
    _dbb_choose_head(0)
    if _dbc: _dbc_build_heads()
func _dbb_choose_head(index: int) -> void:
    _dbb_head=index
    for i in range(_dbb_heads.size()): _dbb_heads[i].set_pressed_no_signal(i==index)
func _dbb_detail_reason() -> String:
    var raw_name: String=_dbb_name.text
    if raw_name.to_utf8_buffer().size()>22: return "NAME_BYTE_LIMIT"
    var trimmed: String=raw_name.replace(" ","")
    if trimmed.is_empty(): return "EMPTY_NAME"
    if trimmed!=str(_checked["packet"]["m_name"]): return "NAME_APPROVAL_MISMATCH"
    if _dbb_head!=int(_checked["packet"]["m_icon"]): return "HEAD_APPROVAL_MISMATCH"
    if not _dbb_invite.text.is_empty(): return "INVITE_NOT_CONNECTED"
    return ""
func _dbb_submit_details() -> void:
    if _opened or _finished or _dbb_confirmed: return
    var reason: String=_dbb_detail_reason()
    if not reason.is_empty():
        _dbb_feedback.text=reason
        return
    _dbb_confirmed=true
    _confirm_choice()
func _dbb_unbound() -> bool:
    return not _opened and _gate.call("profile_view").is_empty() and not FileAccess.file_exists(_path.path_join("commit_000001.json"))
func _dbb_auto_detail() -> void:
    if not _dbb_check(_dbb_detail!=null and not _selection.visible and _dbb_unbound(),"NEXT_NO_GENESIS"): return
    if not _dbb_check(_dbb_heads.size()==6 and _dbb_head==0 and _dbb_name.max_length==20 and _dbb_invite.max_length==20,"SIX_HEADS_AND_EDITS"): return
    var approved: String=str(_checked["packet"]["m_name"])
    _dbb_name.text="甲乙丙丁戊己庚辛"
    _dbb_submit.pressed.emit()
    var over_limit_denied: bool=_dbb_feedback.text=="NAME_BYTE_LIMIT" and _dbb_unbound()
    _dbb_name.text="甲乙丙丁戊己庚A"
    _dbb_submit.pressed.emit()
    if not _dbb_check(over_limit_denied and _dbb_feedback.text=="NAME_APPROVAL_MISMATCH" and _dbb_unbound(),"UTF8_24_DENIED"): return
    _dbb_name.text=""
    _dbb_submit.pressed.emit()
    if not _dbb_check(_dbb_feedback.text=="EMPTY_NAME" and _dbb_unbound(),"EMPTY_DENIED"): return
    _dbb_name.text="其他角色"
    _dbb_submit.pressed.emit()
    if not _dbb_check(_dbb_feedback.text=="NAME_APPROVAL_MISMATCH" and _dbb_unbound(),"OTHER_NAME_DENIED"): return
    _dbb_name.text=approved
    _dbb_heads[1].pressed.emit()
    _dbb_submit.pressed.emit()
    if not _dbb_check(_dbb_feedback.text=="HEAD_APPROVAL_MISMATCH" and _dbb_unbound(),"OTHER_HEAD_DENIED"): return
    _dbb_heads[0].pressed.emit()
    _dbb_invite.text="TESTINVITE"
    _dbb_submit.pressed.emit()
    if not _dbb_check(_dbb_feedback.text=="INVITE_NOT_CONNECTED" and _dbb_unbound(),"INVITE_FAIL_CLOSED"): return
    _dbb_invite.text=""
    _dbb_name.text=" "+approved+" "
    if not _dbb_check(_dbb_detail_reason().is_empty() and _dbb_unbound(),"SOURCE_ASCII_TRIM"): return
    _dbb_name.text=approved
    if not _dbb_check(_dbb_detail_reason().is_empty(),"APPROVED_DETAILS"): return
    if _dbc:
        _dbc_ok.pressed.emit()
        _dbc_ok.pressed.emit()
    else:
        _dbb_submit.pressed.emit()
        _dbb_submit.pressed.emit()
    if not _dbb_check(_opened and _dbb_confirmed and int(_view.get("generation",0))==1 and int(_gate.call("profile_view").get("generation",0))==1,"CONFIRM_ONCE"): return

# Explicit DBC source-backed visual subset. Missing big/desc frames are not substituted.
var _dbc: bool=false
var _dbc_card_layer: Control
var _dbc_head_layer: Control
var _dbc_cards: Array[Sprite2D]=[]
var _dbc_shadows: Array[Sprite2D]=[]
var _dbc_infos: Array[Sprite2D]=[]
var _dbc_avatars: Array[Sprite2D]=[]
var _dbc_light: Sprite2D
var _dbc_card_order: Array[int]=[0,1,2]
var _dbc_head_order: Array[int]=[0,1,2,3,4,5]
var _dbc_busy: bool=false
var _dbc_count: int=0
var _dbc_next: TextureButton
var _dbc_ok: TextureButton
var _dbc_left: Sprite2D
var _dbc_right: Sprite2D
var _dbc_head_left: Sprite2D
var _dbc_head_right: Sprite2D
var _dbc_mask_left: Sprite2D
var _dbc_mask_right: Sprite2D
var _dbc_origin: Vector2
var _dbc_down: bool=false
var _dbc_root: String=""
const DBC_CARD_POS=[Vector2(320,529),Vector2(120,594),Vector2(520,594)] # Menu origin: LeftBottom +80 source units
const DBC_CARD_SCALE=[1.0,0.6,0.6]
const DBC_CARD_Z=[3,1,2]
const DBC_HEAD_POS=[Vector2(320,489),Vector2(150,489),Vector2(-20,489),Vector2(830,489),Vector2(660,489),Vector2(490,489)]
const DBC_HEAD_SCALE=[1.0,0.7,0.7,0.7,0.7,0.7]
const DBC_HEAD_Z=[9,4,2,1,3,5]
func _dbc_assert(ok: bool, tag: String) -> bool:
    if not ok:
        _fail("DBC_"+tag)
        return false
    _dbc_count+=1
    print("A12O10DBC_CHECK_PASS "+tag)
    return true
func _dbc_tex(rel: String) -> Texture2D:
    var path: String=_dbc_root.path_join(rel)
    if not FileAccess.file_exists(path):
        _fail("DBC_RESOURCE_MISSING "+rel)
        return null
    var image:=Image.load_from_file(path)
    if image==null or image.is_empty():
        _fail("DBC_IMAGE_INVALID "+rel)
        return null
    return ImageTexture.create_from_image(image)
func _dbc_sprite(parent: Node, id: String, rel: String, pos: Vector2, z: int=0) -> Sprite2D:
    var node:=Sprite2D.new()
    node.name=id
    node.texture=_dbc_tex(rel)
    node.position=pos
    node.z_index=z
    parent.add_child(node)
    return node
func _dbc_texture_button(parent: Control, id: String, rel: String, pos: Vector2, extent: Vector2, action: Callable) -> TextureButton:
    var b:=TextureButton.new()
    b.name=id
    b.texture_normal=_dbc_tex(rel)
    b.ignore_texture_size=true
    b.stretch_mode=TextureButton.STRETCH_SCALE
    b.position=pos-extent/2.0
    b.size=extent
    b.z_index=1010
    b.pressed.connect(action)
    parent.add_child(b)
    return b
func _dbc_layer(parent: Control, id: String) -> Control:
    for child in parent.get_children():
        if child is CanvasItem: child.hide()
    var layer:=Control.new()
    layer.name=id
    layer.size=Vector2(640,1138)
    layer.clip_contents=true
    layer.mouse_filter=Control.MOUSE_FILTER_STOP
    parent.add_child(layer)
    return layer
func _dbc_arrow_motion(node: Sprite2D, direction: int) -> void:
    var x: float=node.position.x
    var tween:=node.create_tween().set_loops()
    tween.tween_property(node,"position:x",x+3*direction,0.5)
    tween.tween_property(node,"position:x",x-3*direction,0.5)
func _dbc_build_cards() -> void:
    _dbc_root=ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir().path_join("base_sign/assets/Res")
    _dbc_card_layer=_dbc_layer(_selection,"idCreatePlayerCard")
    _dbc_sprite(_dbc_card_layer,"CardBackground","UILogin/selectcard.jpg",Vector2(320,569),-20)
    _dbc_sprite(_dbc_card_layer,"CardLowerBG","UILogin/createBG.png",Vector2(320,779),-1)
    _dbc_sprite(_dbc_card_layer,"idBottomBack","UIPlay/biaotidikuang.png",Vector2(320,72.5),1001)
    _dbc_bitmap_title(_dbc_card_layer,"idChooseLab","请选择",Vector2(320,72.5))
    for i in range(3):
        var suffix: String=str(i+1)+".png"
        _dbc_cards.append(_dbc_sprite(_dbc_card_layer,"idPlayer"+str(i+1),"UILogin/small-id"+suffix,DBC_CARD_POS[i],DBC_CARD_Z[i]))
        _dbc_shadows.append(_dbc_sprite(_dbc_card_layer,"idBGPlayer"+str(i+1),"UILogin/nor-id"+suffix,DBC_CARD_POS[i],0))
        _dbc_infos.append(_dbc_sprite(_dbc_card_layer,"idInfoPlayer"+str(i+1),"UILogin/info-id"+suffix,Vector2(320,669),1000))
    _dbc_left=_dbc_sprite(_dbc_card_layer,"arrowLeft","UILogin/createArrow.png",Vector2(130,789),1003)
    _dbc_left.flip_h=true
    _dbc_right=_dbc_sprite(_dbc_card_layer,"arrowRight","UILogin/createArrow.png",Vector2(510,789),1003)
    _dbc_arrow_motion(_dbc_left,-1)
    _dbc_arrow_motion(_dbc_right,1)
    _dbc_next=_dbc_texture_button(_dbc_card_layer,"idCreateNextBtn","UILogin/selectcardok-nor.png",Vector2(320,929),Vector2(265,120),_dbc_next_pressed)
    _message.reparent(_dbc_card_layer,false)
    _message.position=Vector2(20,1010)
    _message.size=Vector2(600,76)
    _message.z_index=1011
    _message.show()
    var note:=_label(_dbc_card_layer,"试航复原：big/desc原图缺失；未替代",Vector2(10,0),Vector2(620,42),18)
    note.z_index=1011
    var cancel:=Button.new()
    cancel.text="退出试航（不发放资产）"
    cancel.position=Vector2(190,1090)
    cancel.size=Vector2(260,44)
    cancel.z_index=1011
    cancel.pressed.connect(_cancel)
    _dbc_card_layer.add_child(cancel)
    _dbc_card_layer.gui_input.connect(_dbc_input.bind(false))
    _dbc_card_settle()
func _dbc_next_pressed() -> void:
    if not _dbc_busy: _confirm.pressed.emit()
func _dbc_card_settle() -> void:
    for slot in range(3):
        var idx: int=_dbc_card_order[slot]
        var node: Sprite2D=_dbc_cards[idx]
        node.position=DBC_CARD_POS[slot]
        node.scale=Vector2.ONE*DBC_CARD_SCALE[slot]
        node.z_index=DBC_CARD_Z[slot]
        node.visible=slot==0
        _dbc_shadows[idx].position=DBC_CARD_POS[slot]
        _dbc_shadows[idx].visible=slot!=0
        _dbc_infos[idx].visible=slot==0
    _choose(_dbc_card_order[0])
func _dbc_move_cards(dir: int) -> void:
    if _dbc_busy or not _dbc_card_layer.visible: return
    _dbc_busy=true
    _dbc_next.disabled=true
    if dir==1: _dbc_card_order.append(_dbc_card_order.pop_front())
    else: _dbc_card_order.push_front(_dbc_card_order.pop_back())
    var t:=_dbc_card_layer.create_tween().set_parallel(true)
    for slot in range(3):
        var idx: int=_dbc_card_order[slot]
        var node: Sprite2D=_dbc_cards[idx]
        node.show()
        _dbc_shadows[idx].hide()
        _dbc_infos[idx].hide()
        node.z_index=DBC_CARD_Z[slot]
        t.tween_property(node,"position",DBC_CARD_POS[slot],0.4)
        t.tween_property(node,"scale",Vector2.ONE*DBC_CARD_SCALE[slot],0.4)
    await t.finished
    await get_tree().create_timer(0.01).timeout
    _dbc_card_settle()
    _dbc_busy=false
    _dbc_next.disabled=false
func _dbc_build_heads() -> void:
    _dbc_head_layer=_dbc_layer(_dbb_detail,"idCreatePlayerCamp")
    _dbc_sprite(_dbc_head_layer,"HeadBackground","UILogin/selectcard.jpg",Vector2(320,569),-20)
    _dbc_sprite(_dbc_head_layer,"testMask","UILogin/selectHeroBG.png",Vector2(320,471),-1)
    for i in range(6):
        _dbc_avatars.append(_dbc_sprite(_dbc_head_layer,"idHead"+str(i+1),"Cards/head/create-"+str(i)+".png",DBC_HEAD_POS[i],DBC_HEAD_Z[i]))
    _dbc_light=_dbc_sprite(_dbc_head_layer,"idHead7","UILogin/selectLight.png",Vector2(320,489),8)
    _dbc_mask_left=_dbc_sprite(_dbc_head_layer,"bgLeft","UILogin/topFrame.png",Vector2(19,488),20)
    _dbc_mask_left.flip_h=true
    _dbc_mask_right=_dbc_sprite(_dbc_head_layer,"bgRight","UILogin/topFrame.png",Vector2(621,488),20)
    _dbc_head_left=_dbc_sprite(_dbc_head_layer,"idLeftArrow","UIPlay/arrow-left.png",Vector2(24,489),21)
    _dbc_head_right=_dbc_sprite(_dbc_head_layer,"idRightArrow","UIPlay/arrow-right.png",Vector2(616,489),21)
    _dbc_arrow_motion(_dbc_head_left,-1)
    _dbc_arrow_motion(_dbc_head_right,1)
    _dbc_sprite(_dbc_head_layer,"idCreateBG","UIPlay/biaotidikuang.png",Vector2(340,72.5),1001)
    _dbc_bitmap_title(_dbc_head_layer,"idCreateRoleLab","创建角色",Vector2(340,72.5))
    # Cocos child coordinates relative to the 280x64 EditBox pre-size.
    _dbc_sprite(_dbc_head_layer,"NameFrame","UILogin/playerName.png",Vector2(320,697),30)
    _dbc_sprite(_dbc_head_layer,"InviteFrame","UILogin/cdkey_kuang.png",Vector2(320,825),30)
    _dbb_name.reparent(_dbc_head_layer,false)
    _dbb_invite.reparent(_dbc_head_layer,false)
    # DBC1: frame artwork includes its own title and (invite) footer.
    # Fit the editable controls inside the actual visible openings, not the XML pre-size.
    _dbb_name.position=Vector2(204,693)
    _dbb_name.size=Vector2(232,40)
    _dbb_invite.position=Vector2(204,809)
    _dbb_invite.size=Vector2(232,30)
    for edit in [_dbb_name,_dbb_invite]:
        edit.z_index=1005
        edit.alignment=HORIZONTAL_ALIGNMENT_CENTER
        edit.expand_to_text_length=false
        edit.clear_button_enabled=false
        edit.clip_contents=true
        for state in ["normal","focus","read_only"]:
            edit.add_theme_stylebox_override(state,StyleBoxEmpty.new())
        edit.show()
    _dbb_name.add_theme_font_size_override("font_size",26)
    _dbb_invite.add_theme_font_size_override("font_size",20)
    _dbb_invite.placeholder_text="请输入邀请码"
    _dbb_name.size=Vector2(232,40)
    _dbb_invite.size=Vector2(232,30)
    var random_button:=_dbc_texture_button(_dbc_head_layer,"idChangeNameBtn","UILogin/randbtn.png",Vector2(500,717),Vector2(67,72),_dbc_random_blocked)
    random_button.tooltip_text="试航档案名称已批准；随机名称待政策接管"
    _dbc_ok=_dbc_texture_button(_dbc_head_layer,"idOkBtn","UILogin/selectcardok-nor.png",Vector2(320,929),Vector2(265,120),_dbc_ok_pressed)
    _dbb_feedback.reparent(_dbc_head_layer,false)
    _dbb_feedback.position=Vector2(20,1010)
    _dbb_feedback.size=Vector2(600,76)
    _dbb_feedback.z_index=1011
    _dbb_feedback.show()
    var cancel:=Button.new()
    cancel.text="退出试航（不发放资产）"
    cancel.position=Vector2(190,1090)
    cancel.size=Vector2(260,44)
    cancel.z_index=1011
    cancel.pressed.connect(_cancel)
    _dbc_head_layer.add_child(cancel)
    _dbc_head_layer.gui_input.connect(_dbc_input.bind(true))
    _dbc_head_settle()
func _dbc_random_blocked() -> void:
    _dbb_feedback.text="随机名称尚未接管批准政策。"
func _dbc_ok_pressed() -> void:
    if not _dbc_busy: _dbb_submit.pressed.emit()
func _dbc_head_settle() -> void:
    for slot in range(6):
        var node: Sprite2D=_dbc_avatars[_dbc_head_order[slot]]
        node.position=DBC_HEAD_POS[slot]
        node.scale=Vector2.ONE*DBC_HEAD_SCALE[slot]
        node.z_index=DBC_HEAD_Z[slot]
    _dbc_light.show()
    _dbb_choose_head(_dbc_head_order[0])
func _dbc_move_heads(dir: int) -> void:
    if _dbc_busy or not _dbc_head_layer.visible: return
    _dbc_busy=true
    _dbc_ok.disabled=true
    if dir==1: _dbc_head_order.append(_dbc_head_order.pop_front())
    else: _dbc_head_order.push_front(_dbc_head_order.pop_back())
    _dbc_light.hide()
    var t:=_dbc_head_layer.create_tween().set_parallel(true)
    for slot in range(6):
        var node: Sprite2D=_dbc_avatars[_dbc_head_order[slot]]
        node.z_index=DBC_HEAD_Z[slot]
        t.tween_property(node,"position",DBC_HEAD_POS[slot],0.25)
        t.tween_property(node,"scale",Vector2.ONE*DBC_HEAD_SCALE[slot],0.25)
    await t.finished
    await get_tree().create_timer(0.01).timeout
    _dbc_head_settle()
    _dbc_busy=false
    _dbc_ok.disabled=false
func _dbc_input(event: InputEvent, heads: bool) -> void:
    if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
        if event.pressed:
            _dbc_origin=event.position
            _dbc_down=true
        elif _dbc_down:
            _dbc_down=false
            _dbc_gesture(event.position,heads)
    elif event is InputEventScreenTouch:
        if event.pressed:
            _dbc_origin=event.position
            _dbc_down=true
        elif _dbc_down:
            _dbc_down=false
            _dbc_gesture(event.position,heads)
func _dbc_gesture(pos: Vector2, heads: bool) -> void:
    if _dbc_busy: return
    var dx: float=pos.x-_dbc_origin.x
    if absf(dx)<5.0:
        # Original head layer ignores taps; card layer permits side taps.
        if heads: return
        for node in _dbc_cards:
            if node.get_rect().has_point(node.to_local(_dbc_card_layer.get_global_transform()*pos)):
                if node.position.x!=320: _dbc_move_cards(1 if node.position.x<320 else 0)
                return
        return
    if heads: _dbc_move_heads(1 if dx>0 else 0)
    else: _dbc_move_cards(1 if dx>0 else 0)
func _dbc_card_geometry() -> bool:
    for slot in range(3):
        var node: Sprite2D=_dbc_cards[_dbc_card_order[slot]]
        if node.position!=DBC_CARD_POS[slot] or not node.scale.is_equal_approx(Vector2.ONE*DBC_CARD_SCALE[slot]) or node.z_index!=DBC_CARD_Z[slot] or node.texture==null: return false
    return true
func _dbc_card_visibility() -> bool:
    for slot in range(3):
        var idx: int=_dbc_card_order[slot]
        if _dbc_cards[idx].visible!=(slot==0) or _dbc_shadows[idx].visible!=(slot!=0) or _dbc_infos[idx].visible!=(slot==0): return false
    return true
func _dbc_head_geometry() -> bool:
    for slot in range(6):
        var node: Sprite2D=_dbc_avatars[_dbc_head_order[slot]]
        if node.position!=DBC_HEAD_POS[slot] or not node.scale.is_equal_approx(Vector2.ONE*DBC_HEAD_SCALE[slot]) or node.z_index!=DBC_HEAD_Z[slot] or node.texture==null: return false
    return true
func _dbc_auto_cards() -> void:
    if not _dbc_assert(_dbc_cards.size()==3 and _dbc_shadows.size()==3 and _dbc_infos.size()==3 and _dbc_next.texture_normal!=null and _dbc_card_layer.get_node("idChooseLab").get_child_count()==3,"CARD_TEXTURES"): return
    if not _dbc_assert(_dbc_card_geometry() and _selected==12,"CARD_INITIAL_GEOMETRY"): return
    if not _dbc_assert(_dbc_card_visibility(),"CARD_INITIAL_VISIBILITY"): return
    await _dbc_capture("01_card_initial")
    _dbc_test_pointer(_dbc_card_layer,Vector2(200,450),Vector2(400,450))
    _dbc_test_pointer(_dbc_card_layer,Vector2(200,450),Vector2(400,450))
    if not _dbc_assert(_dbc_busy and _dbc_next.disabled and _dbc_card_order==[1,2,0] and _selected==12,"CARD_SHIFT_LOCK"): return
    while _dbc_busy: await get_tree().process_frame
    if not _dbc_assert(_dbc_card_geometry() and _dbc_card_visibility() and _selected==59,"CARD_SHIFT_END"): return
    _dbc_move_cards(0)
    while _dbc_busy: await get_tree().process_frame
    if not _dbc_assert(_dbc_card_order==[0,1,2] and _selected==12,"CARD_REVERSE"): return
    var wrong: int=(CODES.find(_checked["choice_code"])+1)%3
    while _dbc_card_order[0]!=wrong:
        _dbc_move_cards(1)
        while _dbc_busy: await get_tree().process_frame
    _dbc_next.pressed.emit()
    if not _check(not _opened and _gate.call("profile_view").is_empty() and not FileAccess.file_exists(_path.path_join("commit_000001.json")),"WRONG_CHOICE_NO_BIND"): return
    while _selected!=int(_checked["choice_code"]):
        _dbc_move_cards(1)
        while _dbc_busy: await get_tree().process_frame
    if not _dbc_assert(_dbc_card_geometry() and _dbc_card_visibility() and _selected==int(_checked["choice_code"]),"APPROVED_CENTER"): return
    await _dbc_capture("02_card_approved")
    _dbc_next.pressed.emit()
    if not _dbc_assert(_dbc_head_layer!=null and _dbb_unbound() and not _selection.visible,"DETAIL_NO_GENESIS"): return
    if not _dbc_assert(_dbc_head_geometry() and _dbc_head_order[0]==0 and _dbc_light.visible,"HEAD_INITIAL_GEOMETRY"): return
    await get_tree().process_frame
    if not _dbc1_check(_dbc1_inside(_dbb_name,Rect2(198,690,244,44)) and _dbc1_inside(_dbb_invite,Rect2(197,808,246,32)),"EDIT_INSIDE_FRAME"): return
    if not _dbc1_check(_dbb_name.alignment==HORIZONTAL_ALIGNMENT_CENTER and _dbb_invite.alignment==HORIZONTAL_ALIGNMENT_CENTER and _dbb_name.get_theme_font_size("font_size")==26 and _dbb_invite.get_theme_font_size("font_size")==20 and _dbb_invite.placeholder_text=="请输入邀请码","CENTERED_TEXT_AND_PLACEHOLDER"): return
    await _dbc_capture("03_head_initial")
    _dbb_invite.grab_focus()
    _dbb_invite.text="ABC123"
    await get_tree().process_frame
    if not _dbc1_check(_dbc1_inside(_dbb_invite,Rect2(197,808,246,32)) and _dbb_invite.get_theme_stylebox("focus") is StyleBoxEmpty and _dbb_name.get_theme_stylebox("focus") is StyleBoxEmpty and _dbb_invite.clip_contents and not _dbb_invite.expand_to_text_length and _dbb_unbound(),"FOCUS_AND_TYPED_TEXT_FENCE"): return
    await _dbc_capture("05_head_edit_focus")
    _dbb_invite.text=""
    _dbb_invite.release_focus()
    print("A12O10DBC1_EDIT_RECTS name=",Rect2(_dbb_name.position,_dbb_name.size)," invite=",Rect2(_dbb_invite.position,_dbb_invite.size))
    print("A12O10DBC1_PASS checks=3")
    _dbc_test_pointer(_dbc_head_layer,Vector2(200,490),Vector2(400,490))
    _dbc_test_pointer(_dbc_head_layer,Vector2(200,490),Vector2(400,490))
    if not _dbc_assert(_dbc_busy and _dbc_ok.disabled and not _dbc_light.visible and _dbc_head_order==[1,2,3,4,5,0] and _dbb_head==0,"HEAD_SHIFT_LOCK"): return
    while _dbc_busy: await get_tree().process_frame
    if not _dbc_assert(_dbc_head_geometry() and _dbc_light.visible and _dbb_head==1,"HEAD_SHIFT_END"): return
    await _dbc_capture("04_head_rotated")
    _dbc_move_heads(0)
    while _dbc_busy: await get_tree().process_frame
    if not _dbc_assert(_dbc_head_geometry() and _dbc_head_order==[0,1,2,3,4,5] and _dbb_head==0,"HEAD_REVERSE"): return
    if not _dbc_assert(_dbc_mask_left.flip_h and _dbc_mask_left.z_index>9 and _dbc_mask_right.z_index>9 and _dbb_name.visible and _dbb_invite.visible and _dbc_ok.texture_normal!=null and _dbc_head_layer.get_node("idCreateRoleLab").get_child_count()==4,"MASK_ORDER_AND_INPUT"): return
    _dbb_auto_detail()
    if not _dbc_assert(_opened and _dbb_confirmed and int(_view.get("generation",0))==1,"VISUAL_CONFIRM_ONCE"): return
    print("A12O10DBC_PASS checks=",_dbc_count)

const DBC_GLYPHS={"请":[140,495,32,32,-1,-1,30],"选":[70,528,32,32,-1,-1,30],"择":[315,264,32,32,-1,-1,30],"创":[35,99,32,32,-1,-1,30],"建":[105,231,32,32,-1,-1,30],"角":[385,462,32,32,-1,-1,30],"色":[140,462,32,32,-1,-1,30]}
func _dbc_bitmap_title(parent: Control, id: String, text_value: String, center: Vector2) -> void:
    var group:=Node2D.new()
    group.name=id
    group.z_index=1002
    group.position=center
    parent.add_child(group)
    var atlas: Texture2D=_dbc_tex("UIFont/30haohan_0.png")
    var total: float=0.0
    for i in range(text_value.length()): total+=float(DBC_GLYPHS[text_value.substr(i,1)][6])
    var pen: float=-total/2.0
    for i in range(text_value.length()):
        var row: Array=DBC_GLYPHS[text_value.substr(i,1)]
        var glyph:=Sprite2D.new()
        glyph.texture=atlas
        glyph.region_enabled=true
        glyph.region_rect=Rect2(row[0],row[1],row[2],row[3])
        glyph.centered=false
        glyph.position=Vector2(pen+float(row[4]),-15.0+float(row[5]))
        group.add_child(glyph)
        pen+=float(row[6])

func _dbc_capture(stem: String) -> void:
    var root: String=OS.get_environment("JN_O10DBC_CAPTURE_ROOT")
    if root.is_empty(): return
    await get_tree().process_frame
    await RenderingServer.frame_post_draw
    var frame:=get_viewport().get_texture().get_image()
    if frame==null or frame.is_empty() or frame.save_png(root.path_join(stem+".png"))!=OK:
        _fail("DBC_CAPTURE_FAILED "+stem)

func _dbc_test_pointer(layer: Control, start_pos: Vector2, end_pos: Vector2) -> void:
    var down:=InputEventMouseButton.new()
    down.button_index=MOUSE_BUTTON_LEFT
    down.pressed=true
    down.position=start_pos
    layer.gui_input.emit(down)
    var up:=InputEventMouseButton.new()
    up.button_index=MOUSE_BUTTON_LEFT
    up.pressed=false
    up.position=end_pos
    layer.gui_input.emit(up)

# DBC1 geometry is local to the original 640x1138 creation layer.
func _dbc1_inside(edit: LineEdit, opening: Rect2) -> bool:
    var rect:=Rect2(edit.position,edit.size)
    return opening.encloses(rect) and absf(rect.get_center().x-320.0)<0.1 and absf(rect.get_center().y-opening.get_center().y)<=1.0
func _dbc1_check(ok: bool, tag: String) -> bool:
    if not ok:
        _fail("DBC1_"+tag)
        return false
    print("A12O10DBC1_CHECK_PASS "+tag)
    return true
