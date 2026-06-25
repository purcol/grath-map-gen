extends LineEdit
class_name Creator
@onready var root_node:RootNode = get_tree().root.get_node("Main")

var Types = RootNode.Types

##кнопка на которую нажали
var button:DreamButton
var owner_button:DreamButton
var type = 0

signal value_entered

func reid_tmp_to_free(value:String, _owner_button:DreamButton) -> String:
	if value in _owner_button.conn: value = value+"1"; return reid_tmp_to_free(value, _owner_button)
	else: return value

func set_value(value:String,is_cansel:bool=false) -> void:
	visible = false
	editable = false
	root_node.set_diabled(false)
	match type:
		Types.IGNORE: pass
		Types.ID: 
			if value == "": value = button.id
			button.name = value; print(button.name," / ",value)
		Types.NAME:
			if value == "": value = button.id
			button.id = reid_tmp_to_free(value, owner_button); print(button.id," / ",value)
		Types.CONN_NUMBER: 
			if value == "": value = "0"
			button.conn_count = int(value); print(button.conn_count," / ",value)
		Types.CONN: 
			if value == "": button.conn = []
			else: 
				var conn_list:Array[StringName]
				for i in value.split(","):
					i.replace("[",""); i.replace("]","")
					conn_list.append(StringName(i))
				button.conn = conn_list
				print(button.conn," / ",value," / ", text)
		#Types.STYLE
	if !is_cansel: value_entered.emit()

func setup_text(_preset_button:DreamButton) -> String:
	match type:
		Types.IGNORE: text = ""; placeholder_text = ""
		Types.ID: 
			placeholder_text = "Введите ID"
			text = ""
		Types.NAME:  
			placeholder_text = "Введите название" 
			text = ""
		Types.CONN_NUMBER:  
			placeholder_text = "Введите кол-во соединений"
			text = ""
		Types.CONN: 
			placeholder_text = "Введите соединения (без плобелов, разделяя запятыми)"
			text = ""
		Types.STYLE: 
			placeholder_text = "Введите название стиля"
			text = ""
		_: text = ""; placeholder_text = ""
	return text

func setup_setter(_owner_button:DreamButton, preset_button:DreamButton, value_type:int, pos:Vector2 = Vector2.INF) -> void:
	visible = true
	editable = true
	grab_focus()
	root_node.set_diabled()
	button = preset_button
	owner_button = _owner_button
	type = value_type
	if pos != Vector2.INF: global_position = pos+Vector2(0,8)
	setup_text(preset_button)
	match type:
		Types.IGNORE: size.x = 100; clear_button_enabled = false
		Types.ID: size.x = 250; clear_button_enabled = true
		Types.NAME: size.x = 250; clear_button_enabled = true
		Types.CONN_NUMBER: size.x = 250; clear_button_enabled = false
		Types.CONN: size.x = 500; clear_button_enabled = false
		Types.STYLE: size.x = 250; clear_button_enabled = true
		_: size.x = 100; clear_button_enabled = false

func _input(event: InputEvent) -> void:
	if event is InputEventKey \
	 and event.is_pressed() \
	 and event.keycode == KEY_ENTER \
	 and button != null \
	 and visible:
		set_value(text)
