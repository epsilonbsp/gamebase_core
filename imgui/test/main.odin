package temp_test

import "core:fmt"
import imd "../../imd"
import platform "../../platform"
import renderer "../../renderer"
import temp "../"

init :: proc() {
    imd.init()
    temp.init()

    fmt.println(size_of(temp.Block))
}

destroy :: proc() {
    imd.destroy()
    temp.destroy()
}

is_draggin_scroll: bool
scroll_offset: f32

Shape :: enum {
    Circle,
    Square,
    Triangle,
}

widgets: struct {
    shape: Shape,
    is_checked: bool,
    option: i32,
    drag_i: i32,
    drag_f3: [3]f32,
    slider_i: i32,
    slider_f2: [2]f32,
    input_i: i32,
    input_f2: [2]f32,
    text_buffer: [64]u8,
    text_length: int,
    dropdown_index: int,
    color3: [3]f32,
    color4: [4]f32,
}

step :: proc() {
    for event in platform.get_events() {
        #partial switch event.type {
        case .Window_Quit:
            platform.set_window_is_quit(true)
        }

        temp.process_event(event)
    }

    viewport := platform.get_window_size()

    renderer.set_viewport(0, 0, viewport.x, viewport.y)
    renderer.clear(color = [4]f32{0.5, 0.5, 0.5, 1}, depth = 1)

    temp.begin()

    mouse := platform.get_mouse_position()

    if temp.begin_window("Window", {100, -100}, {200, 200}) {
        temp.rect({40, 40}, 0xff0000ff)
        temp.rect({40, 40}, 0xff0000ff)
        temp.rect({500, 40}, 0xff0000ff)
        temp.rect({40, 40}, 0xff0000ff)
        temp.rect({40, 40}, 0xff0000ff)
        temp.next_stride()
        temp.rect({40, 40}, 0xff0000ff)
        temp.rect({40, 40}, 0xff0000ff)
        temp.rect({40, 40}, 0xff0000ff)
        temp.rect({40, 40}, 0xff0000ff)
        temp.next_stride()
        temp.rect({40, 40}, 0xff0000ff)
        temp.rect({40, 40}, 0xff0000ff)
        temp.rect({40, 40}, 0xff0000ff)
        temp.rect({40, 40}, 0xff0000ff)
        temp.next_stride()
        temp.rect({40, 40}, 0xff0000ff)
        temp.rect({40, 40}, 0xff0000ff)
        temp.rect({40, 40}, 0xff0000ff)
        temp.rect({40, 40}, 0xff0000ff)
        temp.next_stride()
        temp.rect({40, 40}, 0xff0000ff)
        temp.rect({40, 40}, 0xff0000ff)
        temp.rect({40, 40}, 0xff0000ff)
        temp.rect({40, 40}, 0xff0000ff)
        temp.next_stride()
        temp.rect({40, 40}, 0xff0000ff)
        temp.rect({40, 40}, 0xff0000ff)
        temp.rect({40, 40}, 0xff0000ff)
        temp.rect({40, 40}, 0xff0000ff)
    }

    temp.end_window()

    if temp.begin_window("Widgets", {340, -100}, {320, 360}) {
        if temp.accordion("Basic") {
            if temp.button("Button") {
                fmt.println("clicked")
            }

            temp.checkbox("Checkbox", &widgets.is_checked)
            temp.radio("A##radio", &widgets.option, 0)
            temp.radio("B##radio", &widgets.option, 1)
        }

        if temp.accordion("Fields") {
            temp.drag_int("Drag int", &widgets.drag_i)
            temp.drag_float3("Drag float3", &widgets.drag_f3)
            temp.slider_int("Slider int", &widgets.slider_i, 0, 10)
            temp.slider_float2("Slider float2", &widgets.slider_f2, -1, 1)
            temp.slider_enum("Slider enum", &widgets.shape)
            temp.separator()
            temp.dropdown("Dropdown", {"First", "Second", "Third"}, &widgets.dropdown_index)
            temp.color_edit3("Color3", &widgets.color3)
            temp.color_edit4("Color4", &widgets.color4)
            temp.input_int("Input int", &widgets.input_i)
            temp.input_float2("Input float2", &widgets.input_f2)
            temp.input_text("Input text", widgets.text_buffer[:], &widgets.text_length)
        }

        if temp.begin_tree("Tree") {
            temp.text("Leaf")

            if temp.begin_tree("Nested", false) {
                temp.text("Nested leaf")
                temp.end_tree()
            }

            temp.end_tree()
        }
    }

    temp.end_window()

    temp.end()
}
