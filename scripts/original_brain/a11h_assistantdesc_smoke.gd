extends SceneTree
const AssistantProjectionScript=preload("res://scripts/original_brain/original_formal_assistantdesc_projection_stage74.gd")
const AssistantViewScript=preload("res://scripts/original_brain/original_formal_assistantdesc_view_stage74.gd")
var checks: int=0
func check(ok: bool,label: String) -> bool:
    if not ok:
        push_error("A11H_CHECK_FAIL "+label)
        quit(2)
        return false
    checks+=1
    print("A11H_CHECK_PASS "+label)
    return true
func _initialize() -> void:
    call_deferred("_run")
func _run() -> void:
    var projection: RefCounted=AssistantProjectionScript.new()
    var oracle: Dictionary=projection.call("_data")
    if not check(oracle.get("rows",{}).size()==186 and int(oracle.get("counts",{}).get("xb",0))==62 and int(oracle.get("counts",{}).get("yb",0))==62 and int(oracle.get("counts",{}).get("tb",0))==62,"SOURCE_COUNTS"): return
    var all_ok: bool=true
    for key in oracle["rows"]:
        var d: Dictionary=projection.call("project_config",int(key))
        all_ok=all_ok and d.get("ok",false) and d.get("info",{})==oracle["rows"][key] and d.get("instance_id")==0 and not d.get("gameplay_authorized",true)
    if not check(all_ok,"ALL_186_CONFIG_PROJECTIONS"): return
    if not check(not projection.call("project_config",221111001).get("ok",true) and not projection.call("project_config",0).get("ok",true),"ORDINARY_AND_UNKNOWN_FENCED"): return
    var main: Node=load("res://Main.tscn").instantiate()
    root.add_child(main)
    await process_frame
    var btn: TextureButton=main.get("quick_buttons").get("idZhuangBei")
    if not check(is_instance_valid(btn),"FORMAL_MAIN_ENTRY"): return
    btn.pressed.emit()
    await process_frame
    var page: Control=main.get("native_page_layer")
    if not check(is_instance_valid(page) and page.name=="NativePage_FabaoTabs_A11F","FORMAL_FIXTURE_HOST"): return
    var original: Dictionary=page.call("report")
    var host: Control=page.get_node("UIFabaoTabs")
    var ids: Array[int]=[237100001,237200001,237300001,237100101]
    var expected: Array[String]=["+50.4","+71.4","+102.9","+100.8"]
    var names: Array[String]=["攻击","伤害抵挡","生命","攻击"]
    var classes: Array[String]=["攻击","抗性","耐久","攻击"]
    var fields_ok: bool=true
    var geometry_ok: bool=true
    var fonts_ok: bool=true
    var wraps_ok: bool=true
    var hide_ok: bool=true
    var close_ok: bool=true
    var link_ok: bool=true
    for i in range(ids.size()):
        var d: Dictionary=projection.call("project_config",ids[i])
        var view: Control=AssistantViewScript.new()
        page.add_child(view)
        if not view.call("configure",d):
            push_error("A11H_CHECK_FAIL VIEW_CONFIGURE "+str(view.get("missing")))
            quit(2)
            return
        host.hide()
        view.connect("close_requested",func(): view.hide(); page.remove_child(view); view.queue_free(); host.show())
        await process_frame
        view.call("sync_source_link_position")
        await process_frame
        var desc: Label=view.find_child("idDesc",true,false) as Label
        var title: Label=view.find_child("idMainTitle",true,false) as Label
        var dim: Control=view.find_child("idDescDim",true,false) as Control
        var link: RichTextLabel=view.find_child("idGetPathLink",true,false) as RichTextLabel
        var mod_label: Label=view.find_child("idGaiZaoLevel",true,false) as Label
        fields_ok=fields_ok and view.find_child("idShuXingNum",true,false).text==expected[i] and view.find_child("idShuXingName",true,false).text==names[i] and view.find_child("idClassName",true,false).text==classes[i] and view.find_child("idUseForName",true,false).text=="所有舰型" and desc.text==d["info"]["desc"]
        geometry_ok=geometry_ok and dim.position.is_equal_approx(Vector2(48,53)) and dim.size.is_equal_approx(Vector2(500,100)) and desc.size.is_equal_approx(Vector2(500,100)) and view.find_child("idIntroSection",true,false).position.is_equal_approx(Vector2(30,216)) and view.find_child("idGetSection",true,false).position.is_equal_approx(Vector2(30,381)) and view.find_child("idDescView",true,false)==null
        fonts_ok=fonts_ok and title.get_theme_font("font").resource_path=="res://legacy_res/UIFont/a11g2/30haohan.fnt" and title.get_theme_font_size("font_size")==30 and desc.get_theme_font("font").resource_path=="res://legacy_res/UIFont/fzzy.ttf" and desc.get_theme_font_size("font_size")==25 and mod_label.get_theme_font_size("font_size")==20
        wraps_ok=wraps_ok and dim.clip_contents and desc.get_line_count()>0 and desc.get_line_count()==desc.get_visible_line_count()
        hide_ok=hide_ok and not view.find_child("idLevel",true,false).visible and not view.find_child("idKaiFaLevelDi",true,false).visible and mod_label.visible==(i==3) and (i!=3 or mod_label.text=="+1")
        link_ok=link_ok and link.size.is_equal_approx(Vector2(453,188)) and link.position.is_equal_approx(Vector2(50,68+link.get_content_height())) and link.text.contains("豪夺之野望")
        var back: TextureButton=view.find_child("idWinClose",true,false) as TextureButton
        close_ok=close_ok and is_instance_valid(back) and back.pressed.get_connections().size()==1
        print("A11H_LAYOUT ",ids[i]," desc=",desc.size," lines=",desc.get_line_count()," visible=",desc.get_visible_line_count()," links=",link.position," content_h=",link.get_content_height())
        var capture_dir: String=OS.get_environment("JN_A11H_CAPTURE_DIR")
        if not capture_dir.is_empty():
            await RenderingServer.frame_post_draw
            var img: Image=root.get_texture().get_image()
            if img==null or img.save_png(capture_dir.path_join("AssistantDesc_%d.png"%ids[i]))!=OK:
                push_error("A11H_CHECK_FAIL SCREENSHOT")
                quit(2)
                return
        back.pressed.emit()
        close_ok=close_ok and not view.is_inside_tree() and host.visible
        await process_frame
    if not check(fields_ok,"FOUR_SOURCE_FIELDS"): return
    if not check(geometry_ok,"SOURCE_SECTION_DIM_ANCHORS"): return
    if not check(fonts_ok,"SOURCE_FONT_BINDINGS"): return
    if not check(wraps_ok,"SOURCE_DESC_NO_LOST_LINES"): return
    if not check(hide_ok,"AUX_LEVEL_ENCHANT_HIDDEN_MOD_VISIBLE"): return
    if not check(link_ok,"SOURCE_LINK_POSITION_ADAPTER"): return
    if not check(close_ok,"SINGLE_RETURN_RESTORE_HOST"): return
    if not check(page.call("report")==original,"NO_ASSET_MUTATION"): return
    var list_back: TextureButton=page.find_child("idClose",true,false) as TextureButton
    list_back.pressed.emit()
    await process_frame
    if not check(main.get("native_page_layer")==null and not is_instance_valid(page),"FORMAL_CLOSE"): return
    main.queue_free()
    await process_frame
    print("A11H_ASSISTANTDESC_SMOKE_PASS checks=%d configs=186 visual_cases=4 master_blocked=14"%checks)
    quit(0)
