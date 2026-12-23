extends SceneTree
var scene: Control
var page: Control
var count: int=0
var done: bool=false
var watchdog: Timer
var visual: bool=false
var captures: Dictionary={}
func _initialize() -> void:
    watchdog=Timer.new();watchdog.one_shot=true;watchdog.wait_time=600.0;root.add_child.call_deferred(watchdog);watchdog.timeout.connect(func():finish(3));watchdog.start.call_deferred();call_deferred("_run")
func finish(code: int) -> void:
    if done: return
    done=true;call_deferred("_shutdown",code)
func _shutdown(code: int) -> void:
    if is_instance_valid(watchdog):watchdog.stop();watchdog.queue_free()
    if is_instance_valid(scene):scene.call("_close_native_page");scene.queue_free()
    for i in range(24):await process_frame
    if is_instance_valid(scene) or is_instance_valid(page) or is_instance_valid(watchdog):push_error("93D7K7_CHECK_FAIL SHUTDOWN_OBJECTS");quit(2);return
    if code==0:print("93D7K7_CLEAN_EXIT scene_freed=true page_freed=true watchdog_freed=true")
    quit(code)
func ck(ok: bool,tag: String) -> bool:
    if not ok:push_error("93D7K7_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D7K7_CHECK_PASS "+tag);return true
func same(a: Variant,b: Variant) -> bool:
    if a is Dictionary and b is Dictionary:
        if a.size()!=b.size():return false
        for k in a:
            if not b.has(k) or not same(a[k],b[k]):return false
        return true
    if a is Array and b is Array:
        if a.size()!=b.size():return false
        for i in range(a.size()):
            if not same(a[i],b[i]):return false
        return true
    if (a is int or a is float) and (b is int or b is float):return float(a)==float(b)
    return typeof(a)==typeof(b) and a==b
func report() -> Dictionary:return page.call("combined_result_report_k5")
func shot(name_s: String) -> bool:
    if not visual:return true
    await process_frame;await RenderingServer.frame_post_draw
    var im: Image=root.get_texture().get_image()
    return im!=null and not im.is_empty() and im.save_png(OS.get_environment("JN_O13_T8K5_SHOTS").path_join(name_s+".png"))==OK
func visible_shell() -> Array:
    var out: Array=[]
    for child in scene.get_children():
        var n: CanvasItem=child as CanvasItem
        if n!=null and n.visible:out.append(n.get_instance_id())
    return out
func ink_rect_k6(n: Label) -> Rect2:
    var f: Font=n.get_theme_font("font")
    var v: Vector2=f.get_string_size(n.text,HORIZONTAL_ALIGNMENT_LEFT,-1,n.get_theme_font_size("font_size"))
    return Rect2(n.position+Vector2(0,(n.size.y-v.y)*0.5),v)
func currency_rects_k6(panel: Control) -> Dictionary:
    var p: Control=panel.get_node("ResultPVE") as Control
    var out: Dictionary={}
    for k in ["idMoneyLB","MoneyIcon","idMoney","idGoldLB","GoldIcon","idGold"]:
        var n: Control=p.get_node(k) as Control
        out[k]=ink_rect_k6(n as Label) if n is Label else n.get_rect()
    return out
func visible_currency_k6(panel: Control) -> bool:
    var p: Control=panel.get_node("ResultPVE") as Control
    var r: Dictionary=currency_rects_k6(panel)
    for k in r:
        var n: Control=p.get_node(k) as Control
        var a: Rect2=r[k]
        if not n.is_visible_in_tree() or a.position.x<0 or a.position.y<0 or a.end.x>p.size.x or a.end.y>p.size.y: return false
    return true
func same_currency_style_k6a(panel: Control) -> bool:
    var p: Control=panel.get_node("ResultPVE") as Control
    for pair in [["idMoneyLB","idGoldLB"],["idMoney","idGold"]]:
        var a: Label=p.get_node(pair[0]) as Label
        var b: Label=p.get_node(pair[1]) as Label
        var af: Font=a.get_theme_font("font")
        var bf: Font=b.get_theme_font("font")
        print("93D7K6AH1_DETAIL FONT_SIZE ",pair," sizes=",a.get_theme_font_size("font_size"),"/",b.get_theme_font_size("font_size"))
        var ok: bool=af!=null and bf!=null and af==bf and a.get_theme_font_size("font_size") == 25 and b.get_theme_font_size("font_size") == 25 and a.get_theme_color("font_color")==b.get_theme_color("font_color") and a.horizontal_alignment==b.horizontal_alignment and a.vertical_alignment==b.vertical_alignment
        if not ok:
            print("93D7K6AH1_DETAIL STYLE ",pair," font_ids=",af.get_instance_id() if af!=null else 0,"/",bf.get_instance_id() if bf!=null else 0," sizes=",a.get_theme_font_size("font_size"),"/",b.get_theme_font_size("font_size")," colors=",a.get_theme_color("font_color"),"/",b.get_theme_color("font_color")," align=",a.horizontal_alignment,"/",b.horizontal_alignment," vertical=",a.vertical_alignment,"/",b.vertical_alignment)
            return false
    var text_ok: bool=(p.get_node("idGoldLB") as Label).text=="钻石:" and not p.has_node("GoldBack")
    if not text_ok:print("93D7K6AH1_DETAIL TEXT ",(p.get_node("idGoldLB") as Label).text," background=",p.has_node("GoldBack"))
    return text_ok
func same_currency_geometry_k6a(panel: Control) -> bool:
    var p: Control=panel.get_node("ResultPVE") as Control
    var ml: Label=p.get_node("idMoneyLB") as Label
    var gl: Label=p.get_node("idGoldLB") as Label
    var mv: Label=p.get_node("idMoney") as Label
    var gv: Label=p.get_node("idGold") as Label
    var mi: TextureRect=p.get_node("MoneyIcon") as TextureRect
    var gi: TextureRect=p.get_node("GoldIcon") as TextureRect
    var ok: bool=mi.size.is_equal_approx(gi.size) and (mi.position-ml.position).is_equal_approx(gi.position-gl.position) and (mv.position-ml.position).is_equal_approx(gv.position-gl.position) and gi.expand_mode==TextureRect.EXPAND_IGNORE_SIZE and gi.stretch_mode==TextureRect.STRETCH_KEEP_ASPECT_CENTERED and gi.get_meta("source_path")=="Res/UIPlay/gold.png"
    if not ok:print("93D7K6AH1_DETAIL GEOMETRY sizes=",mi.size,"/",gi.size," icon_offsets=",mi.position-ml.position,"/",gi.position-gl.position," value_offsets=",mv.position-ml.position,"/",gv.position-gl.position," expand=",gi.expand_mode," stretch=",gi.stretch_mode," source=",gi.get_meta("source_path"))
    return ok
func _run() -> void:
    visual=OS.get_environment("JN_O13_T8K5_VISUAL")=="1"
    var data: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T8K5_INPUT")))
    if not ck(data is Dictionary and data.has("key") and data.has("witness"),"INPUT"):return
    var key: String=data["key"];var expected: Dictionary=data["witness"]
    scene=load("res://Main.tscn").instantiate() as Control;root.add_child(scene);await process_frame;await process_frame
    if not ck(scene.get("_a5_ui_account")==null and scene.get("native_page_layer")==null,"FORMAL_MAIN_UNBOUND"):return
    var shell: Array=visible_shell()
    if not ck(scene.call("_result_entry_available_k7") and scene.get("_fight_result_owner_k7")==null,"ENTRY_INITIAL_OWNER"):return
    if not ck(not scene.call("_open_paid_result_k7","HISTORICAL_PAID",key) and not scene.call("_open_paid_result_k7","REPORT_PREVIEW",key) and same(shell,visible_shell()),"ENTRY_EXPLICIT_ROUTE_FENCE"):return
    OS.set_environment("JN_O13_T8J_EXPLICIT_TEST","0")
    if not ck(not scene.call("_open_t8j_paid_result",key) and same(shell,visible_shell()),"DEFAULT_FENCE"):return
    OS.set_environment("JN_O13_T8J_EXPLICIT_TEST","1");OS.set_environment("JN_O13_T8F_WRITE","1")
    if not ck(not scene.call("_open_t8j_paid_result",key) and same(shell,visible_shell()),"WRITE_FENCE"):return
    OS.set_environment("JN_O13_T8F_WRITE","0");OS.set_environment("JN_O13_T8J_MANUAL_TICK","1")
    if not ck(not scene.call("_open_t8j_paid_result","WRONG") and scene.get("native_page_layer")==null and same(shell,visible_shell()),"IDENTITY_FENCE"):return
    if not ck(scene.get("_fight_result_owner_k7")==null and scene.call("_result_entry_available_k7"),"FAILED_ENTRY_RELEASES_OWNER"):return
    OS.set_environment("JN_O13_T8K4_WRITE","1")
    if not ck(not scene.call("_open_t8j_paid_result",key) and same(shell,visible_shell()),"K4_WRITE_FENCE"):return
    OS.set_environment("JN_O13_T8K4_WRITE","0")
    if not ck(not scene.call("_open_t8j_paid_result",data["historical_key"]) and same(shell,visible_shell()),"OLD_BRANCH_IDENTITY_FENCE"):return
    if not ck(scene.call("_open_t8j_paid_result",key),"NATIVE_ENTRY"):return
    page=scene.get("native_page_layer") as Control;await process_frame
    if not ck(is_instance_valid(page) and page.name=="UIFight" and page.get_parent()==scene and page.has_meta("t8j_receipt_only") and scene.get("_a5_ui_account")==null,"NATIVE_OWNER"):return
    if not ck(not scene.call("_open_t8j_paid_result",key),"SINGLE_PAGE"):return
    if not ck(scene.get("_fight_result_owner_k7")==page and page.get_meta("result_entry_route_k7","")=="COMBINED_PAID" and not scene.call("_result_entry_available_k7"),"SHARED_NATIVE_OWNER"):return
    if not ck(not scene.call("_open_paid_result_k7","COMBINED_PAID",key) and not scene.call("_open_t7d3_report_preview",{},{},{},"PVC") and scene.get("native_page_layer")==page,"CROSS_ENTRY_FENCE"):return
    var v: Dictionary=report()
    var paid_view: Dictionary=page.get("_paid_view_t8j")
    var metadata: Dictionary=paid_view.get("display_metadata",{})
    var normal_meta: Dictionary=metadata.get("8001",{})
    var kill_meta: Dictionary=metadata.get("655101001",{})
    var metadata_ok: bool=metadata.size()==2 and int(normal_meta.get("id",0))==8001 and normal_meta.get("icon","")=="Res/Items/MiniItems/8001.png" and normal_meta.get("mark",null)=="" and int(kill_meta.get("id",0))==655101001 and kill_meta.get("icon","")=="Res/Cards/head/155101001.png" and kill_meta.get("mark","")=="Res/UIPlay/item-soul.png" and kill_meta.get("mark_anchor","")=="CENTER" and same(kill_meta.get("mark_offset",[]),[-2,1]) and paid_view.get("required_textures",[]).has("Res/UIPlay/item-soul.png")
    if not metadata_ok: print("93D7K6AH1_DETAIL DISPLAY_METADATA "+JSON.stringify(metadata))
    if not ck(metadata_ok and v.get("ready",false) and v["generation"]==288 and v["token"]==expected["token"] and v["receipt_sha256"]==expected["receipt_sha256"] and same(v["account"],expected["account_view"]),"RECEIPT_BINDING"):return
    var panel: Control=page.get_node("UIResult") as Control
    if not ck(v["leader"]=="Res/Cards/Alats/151102002_2.png" and panel.find_child("idDescExpendLabel",true,false)!=null and not v["trusted_report_bound"],"POSTBATTLE_PORTRAIT"):return
    if not ck(v["hp"].size()==2 and v["hp"][0]["instance_id"]==902 and v["hp"][0]["hp"]==2700 and v["hp"][0]["damage"]==3 and v["hp"][1]["instance_id"]==904 and v["hp"][1]["hp"]==547 and v["hp"][1]["damage"]==1,"BOUND_INSTANCE_HP"):return
    var bars: Array=v["report"]["bars"]
    if not ck(bars.size()==2 and is_equal_approx(float(bars[0]),67.5) and is_equal_approx(float(bars[1]),54700.0/601.0) and panel.find_child("idSprite1",true,false).get_meta("source_path")=="Res/Cards/head/151102002.png" and panel.find_child("idSprite2",true,false).get_meta("source_path")=="Res/Cards/head/156502004.png","INHERITED_HP_RENDER"):return
    var close_text: Control=panel.get_node("idBack/Text") as Control
    var glyphs: Array=[[210,66,32,32],[560,330,17,32],[105,0,32,32]]
    var font_ok: bool=close_text!=null and not (close_text is Label) and close_text.get_meta("text","")=="关 闭" and close_text.size==Vector2(75,30) and close_text.position==Vector2(49.5,19) and close_text.get_child_count()==3
    if font_ok:
        for i in range(3):
            var glyph: TextureRect=close_text.get_child(i) as TextureRect
            var atlas: AtlasTexture=glyph.texture as AtlasTexture
            var g: Array=glyphs[i]
            font_ok=font_ok and atlas!=null and atlas.region==Rect2(g[0],g[1],g[2],g[3]) and glyph.mouse_filter==Control.MOUSE_FILTER_IGNORE
    if not ck(font_ok,"CLOSE_SOURCE_FONT"):return
    if not ck(v["report"]["title"]=="战斗结算" and v["report"]["stars"]==0 and v["report"]["data"]["m_rank"]==1 and v["report"]["data"]["m_hurt"]==100 and v["report"]["data"]["m_total_hurt"]==100,"PVE_REPORT_MODE"):return
    if not ck(not v["exp_visible"] and not (panel.find_child("idExpLB",true,false) as CanvasItem).visible and v["raw_sha256"]==expected["raw_sha256"],"ZERO_EXP_SOURCE_RULE"):return
    if not ck(v["gold_back_available"]==(OS.get_environment("JN_O13_T8J_GOLD_BACK")=="1"),"GOLD_BACK_SOURCE_SCOPE"):return
    if not ck(v["level"]=="30" and v["exp"]=="0" and v["money"]=="0" and v["gold"]=="0" and v["percent"]==0 and not v["normal"][0]["visible"],"INITIAL_UI"):return
    var before: Dictionary=v.duplicate(true)
    if not ck(not page.call("tick_paid_result_t8j",-1.0,true) and not page.call("open_paid_kill_t8j") and not page.call("open_kill_d3c") and not page.call("open_box_logic_d3c1") and not page.call("open_box_visual_d3c1") and same(before,report()),"EARLY_POPUP_FENCE"):return
    if not ck(not v["close_enabled"] and (panel.get_node("idBack") as BaseButton).disabled,"CLOSE_HELD"):return
    for i in range(16):
        if not page.call("tick_paid_result_t8j",0.03,true):ck(false,"PRIZE_TICK");return
    v=report()
    if not ck(v["exp"]=="0" and v["money"]=="0" and v["gold"]=="0" and not v["normal"][0]["visible"],"SIXTEEN_SOURCE_FRAMES"):return
    if not ck(page.call("tick_paid_result_t8j",0.03,true),"FINAL_PRIZE_FRAME"):return
    v=report()
    if not ck(v["exp"]=="0" and v["money"]=="13" and v["gold"]=="2" and v["percent"]==0 and v["account"]["money"]==1755 and v["account"]["gold"]==3,"REWARD_NOT_BALANCE"):return
    if not ck(page.call("tick_paid_result_t8j",0.19,false) and not report()["normal"][0]["visible"] and not page.call("open_paid_kill_t8j"),"DROP_WAIT"):return
    if not ck(page.call("tick_paid_result_t8j",0.01,false) and report()["normal"][0]["visible"],"DROP_APPEAR"):return
    if not ck(page.call("tick_paid_result_t8j",0.30,false),"DROP_COMPLETE"):return
    v=report();var cell: Control=panel.get_node("ResultPVE/idItemMenu/idItem1") as Control
    if not ck(v["normal"].size()==1 and v["normal"][0]["id"]==8001 and v["normal"][0]["text"]=="x4" and is_equal_approx(cell.scale.x,0.9) and cell.get_node("idHeadImage").get_meta("source_path")=="Res/Items/MiniItems/8001.png","GOLD_KEY_RENDER"):return
    var rp: Control=panel.get_node("ResultPVE") as Control
    var rr: Dictionary=currency_rects_k6(panel)
    var money_r: Rect2=rr["idMoneyLB"];var gold_r: Rect2=rr["idGoldLB"]
    print("93D7K6AH1_DETAIL INK ",rr," money_font_size=",(rp.get_node("idMoneyLB") as Label).get_theme_font_size("font_size")," gold_font_size=",(rp.get_node("idGoldLB") as Label).get_theme_font_size("font_size"))
    var h: float=page.size.y;var eh: float=h*0.1375;var ey: float=h*0.265625+75.0+eh*0.5
    var g0: Dictionary=page.call("paid_currency_geometry_k6",ey,eh,false,true,true)
    var g1: Dictionary=page.call("paid_currency_geometry_k6",ey,eh,true,true,true)
    if not ck(is_equal_approx(money_r.position.x,213.0) and is_equal_approx(gold_r.position.x,213.0) and is_equal_approx(float(g0["gold_y"])-float(g0["money_y"]),50.0) and float(g0["gold_y"])<=ey+72.50001 and is_equal_approx((rp.get_node("MoneyIcon") as Control).get_rect().get_center().y,float(g0["money_y"])) and is_equal_approx((rp.get_node("GoldIcon") as Control).get_rect().get_center().y,float(g0["gold_y"])) ,"COMPACT_CURRENCY_ROWS"):return
    var gold_icon_rect: Rect2=rr["GoldIcon"];var gold_value_rect: Rect2=rr["idGold"];var money_icon_rect: Rect2=rr["MoneyIcon"]
    if not ck(visible_currency_k6(panel) and (rp.get_node("GoldIcon") as Control).get_meta("source_path")=="Res/UIPlay/gold.png" and gold_r.end.x<= gold_icon_rect.position.x and gold_icon_rect.end.x<= gold_value_rect.position.x,"GOLD_INK_IN_BOUNDS"):return
    var damage: Control=panel.get_node("idDescExpendLabel") as Control
    var clear: bool=true
    for key_s in rr:
        var r: Rect2=rr[key_s]
        clear=clear and r.end.y<damage.position.y
    if not ck(clear and money_icon_rect.end.y<gold_icon_rect.position.y,"CURRENCY_CLEAR_OF_DAMAGE"):return
    if not ck(g1["money_x"]==60.0 and g1["gold_x"]==335.0 and g1["money_y"]==g1["gold_y"] and float(g1["money_y"])>ey+22.5,"POSITIVE_EXP_LAYOUT"):return
    var stars_hidden: bool=true
    for i in range(1,4):
        stars_hidden=stars_hidden and not (panel.get_node("ResultHeader/idStar"+str(i)) as CanvasItem).is_visible_in_tree() and not (panel.get_node("ResultHeader/idStar"+str(i)+"Dis") as CanvasItem).is_visible_in_tree()
    if not ck(stars_hidden,"PVE_STAR_SOURCE_UNCHANGED"):return
    if not ck(same_currency_style_k6a(panel),"CURRENCY_STYLE_PARITY"):return
    if not ck(same_currency_geometry_k6a(panel),"CURRENCY_ICON_VALUE_ANCHORS"):return
    if not ck(await shot("CombinedResult"),"SHOT_RESULT"):return
    if not ck(page.call("open_paid_kill_t8j") and not page.call("open_paid_kill_t8j"),"LAST_HIT_ONCE"):return
    var popup: Control=panel.get_node("BattleKill") as Control;var prize: Control=popup.get_node("Panel/Menu/idPrize1") as Control;var mark: TextureRect=prize.get_node_or_null("idRecipe") as TextureRect
    if not ck(is_instance_valid(mark) and mark.get_meta("source_path")=="Res/UIPlay/item-soul.png" and mark.position+mark.size*0.5==Vector2(53,54) and prize.get_node("idHeadImage").get_meta("source_path")=="Res/Cards/head/155101001.png","SOUL_MARK_RENDER"):return
    v=report()
    if not ck(v["kill"]["rows"].size()==1 and same(v["kill"]["rows"],expected["last_hit"]["rows"]) and (prize.get_node("idName") as Label).text=="[航]辽宁号核心" and prize.get_node("idQuantity").get_meta("text")=="x2","LAST_HIT_ROW"):return
    if not ck(not v["close_enabled"] and not v["settlement_authorized"] and v["event_intents"].is_empty(),"NO_POPUP_GRANT"):return
    if not ck(await shot("CombinedLastHit"),"SHOT_LAST_HIT"):return
    captures["popup"]=v.duplicate(true)
    var confirm: BaseButton=popup.get_node("Panel/idGetPrize") as BaseButton;confirm.pressed.emit();await process_frame;await process_frame
    v=report()
    if not ck(not is_instance_valid(popup) and v["kill"]["closed"] and v["close_enabled"] and not page.call("open_paid_kill_t8j"),"CONFIRM_ONLY_ONCE"):return
    if not ck(same(v["box_hit_only"],expected["box_hit_only"]) and not v["box_visual_ready"] and not page.call("open_box_visual_d3c1") and not page.call("open_box_logic_d3c1"),"NO_BOX_IN_REPORT"):return
    if not ck(same(v["account"],expected["account_view"]) and not v["settlement_authorized"] and v["event_intents"].is_empty(),"ACCOUNT_UNCHANGED"):return
    captures["closed_popup"]=v.duplicate(true)
    (panel.get_node("idBack") as BaseButton).pressed.emit();await process_frame;await process_frame;await process_frame
    if not ck(not is_instance_valid(page) and scene.get("native_page_layer")==null and same(shell,visible_shell()),"NATIVE_CLOSE_RESTORE"):return
    # Fresh native entry, using its actual process callback instead of manual ticks.
    OS.set_environment("JN_O13_T8J_MANUAL_TICK","0")
    if not ck(scene.call("_open_t8j_paid_result",key),"REOPEN_ENTRY"):return
    page=scene.get("native_page_layer") as Control
    var wait_time: float=0.0
    while not report().get("kill",{}).get("dispatched",false) and wait_time<5.0:
        await create_timer(0.1).timeout;wait_time+=0.1
    v=report()
    if not ck(v.get("kill",{}).get("dispatched",false) and same(v["account"],expected["account_view"]) and v["exp"]=="0" and v["money"]=="13" and v["gold"]=="2" and not v["settlement_authorized"] and v["event_intents"].is_empty(),"AUTO_CLOCK_REOPEN"):return
    if not ck(visible_currency_k6(page.get_node("UIResult") as Control),"REOPEN_LAYOUT"):return
    if not ck(same_currency_style_k6a(page.get_node("UIResult") as Control) and same_currency_geometry_k6a(page.get_node("UIResult") as Control),"REOPEN_CURRENCY_STYLE"):return
    captures["auto"]=v.duplicate(true)
    # Force the actual Main close method, then attempt both entries before the queued free runs.
    scene.call("_close_native_page")
    if not ck(is_instance_valid(page) and page.is_queued_for_deletion() and scene.get("native_page_layer")==null and scene.get("_fight_result_owner_k7")==page and not scene.call("_result_entry_available_k7"),"RETIRING_OWNER_HELD"):return
    if not ck(not scene.call("_open_paid_result_k7","COMBINED_PAID",key) and not scene.call("_open_t7d3_report_preview",{},{},{},"PVC"),"SAME_FRAME_REENTRY_FENCE"):return
    for i in range(3): await process_frame
    if not ck(not is_instance_valid(page) and scene.get("_fight_result_owner_k7")==null and scene.call("_result_entry_available_k7") and same(shell,visible_shell()),"RETIREMENT_RELEASE_RESTORES_SHELL"):return
    if not ck(scene.call("_open_paid_result_k7","COMBINED_PAID",key),"EXPLICIT_ROUTE_REOPEN"):return
    page=scene.get("native_page_layer") as Control
    if not ck(scene.get("_fight_result_owner_k7")==page and page.get_meta("result_entry_route_k7","")=="COMBINED_PAID" and report().get("receipt_sha256")==expected["receipt_sha256"],"REOPEN_SAME_RECEIPT_OWNER"):return
    var f: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8K5_WITNESS"),FileAccess.WRITE)
    if not ck(f!=null,"WITNESS"):return
    f.store_string(JSON.stringify(captures,"",true,true));f.close();print("93D7K7_PASS checks="+str(count));finish(0)
