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
    if is_instance_valid(scene) or is_instance_valid(page) or is_instance_valid(watchdog):push_error("93D7J_CHECK_FAIL SHUTDOWN_OBJECTS");quit(2);return
    if code==0:print("93D7J_CLEAN_EXIT scene_freed=true page_freed=true watchdog_freed=true")
    quit(code)
func ck(ok: bool,tag: String) -> bool:
    if not ok:push_error("93D7J_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D7J_CHECK_PASS "+tag);return true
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
func report() -> Dictionary:return page.call("paid_result_report_t8j")
func shot(name_s: String) -> bool:
    if not visual:return true
    await process_frame;await RenderingServer.frame_post_draw
    var im: Image=root.get_texture().get_image()
    return im!=null and not im.is_empty() and im.save_png(OS.get_environment("JN_O13_T8J_SHOTS").path_join(name_s+".png"))==OK
func visible_shell() -> Array:
    var out: Array=[]
    for child in scene.get_children():
        var n: CanvasItem=child as CanvasItem
        if n!=null and n.visible:out.append(n.get_instance_id())
    return out
func _run() -> void:
    visual=OS.get_environment("JN_O13_T8J_VISUAL")=="1"
    var data: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T8J_INPUT")))
    if not ck(data is Dictionary and data.has("key") and data.has("witness"),"INPUT"):return
    var key: String=data["key"];var expected: Dictionary=data["witness"]
    scene=load("res://Main.tscn").instantiate() as Control;root.add_child(scene);await process_frame;await process_frame
    if not ck(scene.get("_a5_ui_account")==null and scene.get("native_page_layer")==null,"FORMAL_MAIN_UNBOUND"):return
    var shell: Array=visible_shell()
    OS.set_environment("JN_O13_T8J_EXPLICIT_TEST","0")
    if not ck(not scene.call("_open_t8j_paid_result",key) and same(shell,visible_shell()),"DEFAULT_FENCE"):return
    OS.set_environment("JN_O13_T8J_EXPLICIT_TEST","1");OS.set_environment("JN_O13_T8F_WRITE","1")
    if not ck(not scene.call("_open_t8j_paid_result",key) and same(shell,visible_shell()),"WRITE_FENCE"):return
    OS.set_environment("JN_O13_T8F_WRITE","0");OS.set_environment("JN_O13_T8J_MANUAL_TICK","1")
    if not ck(not scene.call("_open_t8j_paid_result","WRONG") and scene.get("native_page_layer")==null and same(shell,visible_shell()),"IDENTITY_FENCE"):return
    if not ck(scene.call("_open_t8j_paid_result",key),"NATIVE_ENTRY"):return
    page=scene.get("native_page_layer") as Control;await process_frame
    if not ck(is_instance_valid(page) and page.name=="UIFight" and page.get_parent()==scene and page.has_meta("t8j_receipt_only") and scene.get("_a5_ui_account")==null,"NATIVE_OWNER"):return
    if not ck(not scene.call("_open_t8j_paid_result",key),"SINGLE_PAGE"):return
    var v: Dictionary=report()
    if not ck(v.get("ready",false) and v["generation"]==288 and v["token"]==expected["token"] and v["receipt_sha256"]==expected["receipt_sha256"] and same(v["account"],expected["account_view"]),"RECEIPT_BINDING"):return
    var panel: Control=page.get_node("UIResult") as Control
    if not ck(panel.find_child("idCartoon",true,false)==null and panel.find_child("idDescExpendLabel",true,false)==null and panel.find_child("idPVEHurtVal",true,false)==null and not v["trusted_report_bound"],"UNBOUND_REPORT_FIELDS"):return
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
    if not ck(v["exp"]=="5" and v["money"]=="13" and v["gold"]=="2" and v["percent"]==0 and v["account"]["money"]==1755 and v["account"]["gold"]==3,"REWARD_NOT_BALANCE"):return
    if not ck(page.call("tick_paid_result_t8j",0.19,false) and not report()["normal"][0]["visible"] and not page.call("open_paid_kill_t8j"),"DROP_WAIT"):return
    if not ck(page.call("tick_paid_result_t8j",0.01,false) and report()["normal"][0]["visible"],"DROP_APPEAR"):return
    if not ck(page.call("tick_paid_result_t8j",0.30,false),"DROP_COMPLETE"):return
    v=report();var cell: Control=panel.get_node("ResultPVE/idItemMenu/idItem1") as Control
    if not ck(v["normal"].size()==1 and v["normal"][0]["id"]==8001 and v["normal"][0]["text"]=="x4" and is_equal_approx(cell.scale.x,0.9) and cell.get_node("idHeadImage").get_meta("source_path")=="Res/Items/MiniItems/8001.png","GOLD_KEY_RENDER"):return
    if not ck(await shot("PaidResult"),"SHOT_RESULT"):return
    if not ck(page.call("open_paid_kill_t8j") and not page.call("open_paid_kill_t8j"),"LAST_HIT_ONCE"):return
    var popup: Control=panel.get_node("BattleKill") as Control;var prize: Control=popup.get_node("Panel/Menu/idPrize1") as Control;var mark: TextureRect=prize.get_node_or_null("idRecipe") as TextureRect
    if not ck(is_instance_valid(mark) and mark.get_meta("source_path")=="Res/UIPlay/item-soul.png" and mark.position+mark.size*0.5==Vector2(53,54) and prize.get_node("idHeadImage").get_meta("source_path")=="Res/Cards/head/155101001.png","SOUL_MARK_RENDER"):return
    v=report()
    if not ck(v["kill"]["rows"].size()==1 and same(v["kill"]["rows"],expected["last_hit"]["rows"]) and (prize.get_node("idName") as Label).text=="[航]辽宁号核心" and prize.get_node("idQuantity").get_meta("text")=="x2","LAST_HIT_ROW"):return
    if not ck(not v["close_enabled"] and not v["settlement_authorized"] and v["event_intents"].is_empty(),"NO_POPUP_GRANT"):return
    if not ck(await shot("PaidLastHit"),"SHOT_LAST_HIT"):return
    captures["popup"]=v.duplicate(true)
    var confirm: BaseButton=popup.get_node("Panel/idGetPrize") as BaseButton;confirm.pressed.emit();await process_frame;await process_frame
    v=report()
    if not ck(not is_instance_valid(popup) and v["kill"]["closed"] and v["close_enabled"] and not page.call("open_paid_kill_t8j"),"CONFIRM_ONLY_ONCE"):return
    if not ck(same(v["box_hit_only"],expected["box_hit_only"]) and not v["box_visual_ready"] and not page.call("open_box_visual_d3c1") and not page.call("open_box_logic_d3c1"),"BOX_HIT_ONLY_HELD"):return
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
    if not ck(v.get("kill",{}).get("dispatched",false) and same(v["account"],expected["account_view"]) and v["exp"]=="5" and v["money"]=="13" and v["gold"]=="2" and not v["settlement_authorized"] and v["event_intents"].is_empty(),"AUTO_CLOCK_REOPEN"):return
    captures["auto"]=v.duplicate(true)
    var f: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8J_WITNESS"),FileAccess.WRITE)
    if not ck(f!=null,"WITNESS"):return
    f.store_string(JSON.stringify(captures));f.close();print("93D7J_PASS checks="+str(count));finish(0)
