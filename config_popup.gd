extends MenuButton
@onready var root_node:RootNode = get_tree().root.get_node("Main")

var button_template = preload("res://dream_button.tscn")

var Types = RootNode.Types

##кнопка на которую нажали
var button:DreamButton
@onready var popup:PopupMenu = get_popup()

func _ready() -> void:
	popup.connect("index_pressed", Callable(self, "_on_index_pressed"))

func remove_node(passed_button:DreamButton) -> int:
	passed_button.get_node("../").conn.erase(passed_button.name)
	passed_button.get_node("../").conn_count -= 1
	passed_button.queue_free()
	return -1

func _process(_delta: float) -> void:
	if button == null: return
	if button.name == &"PtepAwprRPpwtrpPtprepgerpPRGEpr":
		popup.set_item_disabled(4,true)
		popup.set_item_disabled(9,true)
	else:
		popup.set_item_disabled(4,false)
		popup.set_item_disabled(9,false)

func _on_index_pressed(id: int):
	print(id," ",button.get_path())
	if id != Types.ADD:
		if id == Types.STYLE: root_node.picker.setup_picker(button,global_position)
		elif id == Types.REMOVE: remove_node(button)
		elif id == Types.OFFSET and root_node.is_replesed_by_drag: 
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
			root_node.set_diabled(true, true)
			root_node.state = root_node.MOUSE_INPUT_STATE.DRAG
		elif id == Types.WIDTH and root_node.is_replesed_by_drag:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
			root_node.set_diabled(true, true)
			root_node.state = root_node.MOUSE_INPUT_STATE.LENGTH
		else: root_node.setter.setup_setter(button,id,global_position)
	else:
		var button_instance = button_template.instantiate()
		#ввод имени
		root_node.creator.setup_setter(button,
		  button_instance,
		  Types.NAME,
		  global_position
		)
		await root_node.creator.value_entered
		
		if !button_instance.id.is_empty():
			#ввод кол-ва соеденений
			root_node.creator.setup_setter(button,
			  button_instance,
			  Types.CONN_NUMBER,
			  global_position
			)
			await root_node.creator.value_entered
			
			#присваение id, добовления соединения родителю, +1 к соединениям родителя,
			button_instance.name = StringName(button_instance.id.to_lower().replace(" ",""))
			button.conn.append(button_instance.name)
			button.conn_count += 1
			#добовление новой ноды и пересчёт позиций
			button.add_child(button_instance)
			root_node.grath_root.get_node("../").calc_pos()
		else:
			root_node.creator.visible = false
			root_node.creator.editable = false

func _unhandled_input(event: InputEvent) -> void:
	if root_node.state == root_node.MOUSE_INPUT_STATE.NONE: return
	if event is InputEventMouseMotion:
		if root_node.state == root_node.MOUSE_INPUT_STATE.DRAG:
			button.position -= button.offset
			button.offset += event.relative / root_node.camera.zoom
			button.position += button.offset
			button.get_node("../").queue_redraw()
			button.queue_redraw()
		if root_node.state == root_node.MOUSE_INPUT_STATE.LENGTH:
			button.size.x = max(button.size.x + event.relative.x, 100)
			button.get_node("../").queue_redraw()
	if (event is InputEventKey \
	 and event.is_pressed() \
	 and event.keycode == KEY_ENTER) or \
	 (event.button_mask == MOUSE_BUTTON_MASK_RIGHT \
	 or event.button_mask == MOUSE_BUTTON_MASK_MIDDLE \
	 or event.button_mask == MOUSE_BUTTON_MASK_LEFT):
		root_node.state = root_node.MOUSE_INPUT_STATE.NONE
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		root_node.set_diabled(false, true)
		await get_tree().create_timer(0.01).timeout
		button.get_node("../").queue_redraw()
