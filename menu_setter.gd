extends LineEdit
@onready var root_node:RootNode = get_tree().root.get_node("Main")
signal value_entered
enum Types {
	SAVE = 0,
	LOAD = 1
}

var act:Types = Types.LOAD

func setup_setter():
	visible = true
	editable = true
	grab_focus()

func set_value(value:String,type:Types) -> void:
	root_node.savefile_name = value.replace(".json","")+".json"
	match type:
		0: 
			root_node.save()
		1:
			root_node.load_save()
	value_entered.emit()

func _input(event: InputEvent) -> void:
	if event is InputEventKey \
	 and event.is_pressed() \
	 and event.keycode == KEY_ENTER \
	 and editable \
	 and visible:
		visible = false
		editable = false
		set_value(text,act)

@warning_ignore("confusable_identifier")
func _on_файл_id_pressed(id: int) -> void:
	if id == 0:
		text = ""
		act = Types.SAVE
		placeholder_text = "название сохранения"
		setup_setter()
	elif id == 1:
		text = ""
		act = Types.LOAD
		placeholder_text = "название сохранения для загрузки"
		setup_setter()
	elif id == 3:
		root_node.grath_root.conn_count = 0
		root_node.grath_root.conn = []
		for node in root_node.grath_root.get_children():
			node.queue_free()
	elif id == 4:
		if !DirAccess.dir_exists_absolute("user://saves/"):
			DirAccess.make_dir_recursive_absolute("user://saves/")
		OS.shell_open(ProjectSettings.globalize_path("user://saves/"))
	#elif id == 2:
		#for node in root_node.grath_root.get_children(true):
			#$"../../TPMNode".add_child(node.duplicate())
		#root_node.grath_root.conn_count = 0
		#root_node.grath_root.conn = []
		#root_node.build_grath()

@warning_ignore("confusable_identifier")
func _on_настройки_id_pressed(id: int) -> void:
	if id == 0:
		$"..".ivert_zoom = !$"..".ivert_zoom
		$"../MenuBar/Настройки".set_item_checked(0,$"..".ivert_zoom)
	elif id == 1:
		root_node.is_replesed_by_drag = !root_node.is_replesed_by_drag
		$"../MenuBar/Настройки".set_item_checked(1,root_node.is_replesed_by_drag)
	elif id == 2:
		root_node.show_original_position_on_drag = !root_node.show_original_position_on_drag
		$"../MenuBar/Настройки".set_item_checked(2,root_node.show_original_position_on_drag)
	elif id == 3:
		root_node.hide_note = !root_node.hide_note
		$"../MenuBar/Настройки".set_item_checked(3,root_node.hide_note)
