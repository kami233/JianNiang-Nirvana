extends SceneTree

const ProjectionScript = preload("res://scripts/original_brain/original_formal_assistantdesc_projection_stage74.gd")
const ViewScript = preload("res://scripts/original_brain/original_formal_assistantdesc_view_stage74.gd")

var checks: int = 0
var last_step: String = "INITIALIZE"
var finished: bool = false

func watchdog() -> void:
    if not finished:
        push_error("A11H1_CHECK_FAIL WATCHDOG last_step=" + last_step + " checks=" + str(checks))
        quit(3)

func step(label: String) -> void:
    last_step = label
    print("A11H1B_STEP " + label)

func check(ok: bool, label: String) -> bool:
    if not ok:
        push_error("A11H1_CHECK_FAIL " + label)
        finished = true
        quit(2)
        return false
    checks += 1
    print("A11H1_CHECK_PASS " + label)
    return true

func _initialize() -> void:
    create_timer(20.0, true, false, true).timeout.connect(watchdog)
    call_deferred("_run")

func _run() -> void:
    step("LOAD_FORMAL_MAIN")
    var main: Node = load("res://Main.tscn").instantiate()
    root.add_child(main)
    await process_frame

    step("LOOKUP_FORMAL_ENTRY")
    var raw_buttons: Variant = main.get("quick_buttons")
    var entry: TextureButton = null
    if raw_buttons is Dictionary:
        var buttons: Dictionary = raw_buttons
        entry = buttons.get("idZhuangBei") as TextureButton
    if not check(raw_buttons is Dictionary and is_instance_valid(entry), "FORMAL_MAIN_ENTRY"):
        return
    step("OPEN_FORMAL_FABAO_TABS")
    entry.pressed.emit()
    await process_frame

    var page: Control = main.get("native_page_layer")
    if not check(is_instance_valid(page) and page.name == "NativePage_FabaoTabs_A11F", "FORMAL_ASSISTANT_HOST"):
        return
    var host: Control = page.get_node_or_null("UIFabaoTabs") as Control
    if not is_instance_valid(host):
        push_error("A11H1_CHECK_FAIL MISSING_FORMAL_HOST")
        finished = true
        quit(2)
        return
    var original_report: Dictionary = page.call("report")
    step("PROJECT_SOURCE_CONFIG")
    var projection: RefCounted = ProjectionScript.new()
    var data: Dictionary = projection.call("project_config", 237100001)
    var info: Dictionary = data.get("info", {})
    if not check(data.get("ok", false) and info.get("suit", "") == "所有舰型", "SOURCE_SUIT_VALUE"):
        return

    step("BUILD_ASSISTANT_VIEW")
    var view: Control = ViewScript.new()
    page.add_child(view)
    if not check(view.call("configure", data), "ASSISTANT_VIEW_CONFIGURE"):
        return
    host.hide()
    view.connect("close_requested", func(): view.hide(); page.remove_child(view); view.queue_free(); host.show())
    await process_frame
    view.call("sync_source_link_position")
    await process_frame
    step("MEASURE_LABEL_GEOMETRY")

    var title: Label = view.find_child("idSuitTitle", true, false) as Label
    var value: Label = view.find_child("idUseForName", true, false) as Label
    # The XML parent is a natural-size LabelTTF, not an explicit 65x27.5 Dim.
    # Godot may enforce its font minimum. Keep the source anchor and exact
    # requested size unless the actual minimum forces an expansion.
    var expected_title_size := Vector2(65.0, 27.5)
    if is_instance_valid(title):
        var minimum: Vector2 = title.get_combined_minimum_size()
        expected_title_size = Vector2(maxf(65.0, minimum.x), maxf(27.5, minimum.y))
        print("A11H1B_TITLE position=", title.position, " size=", title.size, " minimum=", minimum, " expected=", expected_title_size)
    if is_instance_valid(value):
        print("A11H1B_VALUE position=", value.position, " size=", value.size, " minimum=", value.get_combined_minimum_size())
    if not check(
        is_instance_valid(title)
        and title.position.is_equal_approx(Vector2(250.0, 148.5))
        and title.size.is_equal_approx(expected_title_size)
        and title.get_line_count() == 1
        and title.get_visible_line_count() == 1,
        "SOURCE_PARENT_LABEL_GEOMETRY"
    ):
        return
    if not check(
        is_instance_valid(value)
        and value.position.is_equal_approx(Vector2(315.0, 148.5))
        and value.size.is_equal_approx(Vector2(250.0, 60.0))
        and value.get_line_count() == 1
        and value.get_visible_line_count() == 1,
        "SOURCE_CHILD_LABEL_GEOMETRY"
    ):
        return
    if not check(
        title.vertical_alignment == VERTICAL_ALIGNMENT_TOP
        and value.vertical_alignment == VERTICAL_ALIGNMENT_TOP
        and title.get_parent() == value.get_parent()
        and is_equal_approx(title.position.y, value.position.y)
        and is_equal_approx(title.position.x + title.size.x, value.position.x),
        "SHARED_TOP_BASELINE"
    ):
        return
    if not check(
        title.text == "适用:"
        and value.text == "所有舰型"
        and title.get_theme_font("font").resource_path == value.get_theme_font("font").resource_path
        and title.get_theme_font_size("font_size") == 25
        and value.get_theme_font_size("font_size") == 25,
        "SAME_FONT_AND_SOURCE_TEXT"
    ):
        return

    var capture_dir: String = OS.get_environment("JN_A11H1_CAPTURE_DIR")
    if not capture_dir.is_empty():
        step("CAPTURE_FRAME")
        await RenderingServer.frame_post_draw
        var image: Image = root.get_texture().get_image()
        if image == null or image.save_png(capture_dir.path_join("AssistantSuitAlignment_237100001.png")) != OK:
            push_error("A11H1_CHECK_FAIL SCREENSHOT")
            finished = true
            quit(2)
            return

    step("CLOSE_AND_RESTORE_HOST")
    var back: TextureButton = view.find_child("idWinClose", true, false) as TextureButton
    var close_ok: bool = is_instance_valid(back)
    if close_ok:
        back.pressed.emit()
        # The signal removes the view synchronously, then queues it for free.
        close_ok = is_instance_valid(view) and not view.is_inside_tree() and host.visible
    await process_frame
    close_ok = close_ok and not is_instance_valid(view) and is_instance_valid(host) and host.visible and page.call("report") == original_report
    var list_back: TextureButton = page.find_child("idClose", true, false) as TextureButton
    if is_instance_valid(list_back):
        list_back.pressed.emit()
        await process_frame
        close_ok = close_ok and main.get("native_page_layer") == null and not is_instance_valid(page)
    else:
        close_ok = false
    if not check(close_ok, "CLOSE_RESTORES_FORMAL_HOST"):
        return

    step("FREE_MAIN")
    main.queue_free()
    await process_frame
    finished = true
    print("A11H1_ASSISTANT_SUIT_ALIGNMENT_SMOKE_PASS checks=%d source_anchor=27.5 baseline=PASS master_blocked=14" % checks)
    quit(0)
