extends LineEdit
class_name Setter
@onready var root_node:RootNode = get_tree().root.get_node("Main")

var Types = RootNode.Types

##кнопка на которую нажали
var button:DreamButton
var type = 0

signal value_entered

func rename_to_free(value:String, _owner_button:DreamButton) -> String:
	if value in _owner_button.conn: value = value+"1"; return rename_to_free(value, _owner_button)
	else: return value

func set_value(value:String,is_cansel:bool=false) -> void:
	visible = false
	editable = false
	root_node.set_diabled(false)
	match type:
		Types.IGNORE: pass
		Types.ID:
			if value == "": value = button.id_tmp.to_lower().replace(" ","")
			else:  button.name = value; print(button.name," / ",value)
		Types.NAME: 
			if value == "": value = button.id
			else:
				print(button.conn) 
				button.id = rename_to_free(value, button); print(button.id," / ",value)
		Types.CONN_NUMBER: 
			if value == "": max(0,button.get_child_count())
			else: button.conn_count = max(int(value),button.get_child_count()); print(button.conn_count," / ",value)
		Types.CONN: 
			if value == "": button.conn = []
			else: 
				var conn_list:Array[StringName]
				for i in value.split(","):
					i.replace("[",""); i.replace("]","")
					conn_list.append(StringName(i))
				for node:DreamButton in root_node.grath_root.get_children(true):
					for node_con in node.conn:
						if node_con in conn_list:
							node.conn.erase(node_con)
				button.conn = conn_list
				print(button.conn," / ",value," / ", text)
		#Types.STYLE
		Types.OFFSET: 
			button.position -= button.offset
			if value == "": button.offset = Vector2.ZERO
			else: 
				var xy = value.split(",")
				xy = [int(xy[0]),int(xy[1])]
				button.offset = Vector2(xy[0],xy[1]);
			button.position += button.offset
		Types.WIDTH:
			if value == "": value = str(button.size.x)
			button.size.x = int(value)
	if !is_cansel: value_entered.emit()

func setup_cancel(value:String) -> void:
	$"Сancel".cansel_text = value

func setup_text(preset_button:DreamButton) -> String:
	match type:
		Types.IGNORE: text = ""; placeholder_text = ""
		Types.ID: 
			placeholder_text = "Введите ID"
			if preset_button.name != null:
				text = preset_button.name
			else: text = ""
		Types.NAME:  
			placeholder_text = "Введите название"
			if preset_button.id != null:
				text = preset_button.id
			else: text = ""
		Types.CONN_NUMBER:  
			placeholder_text = "Введите кол-во соединений"
			if preset_button.conn_count != null:
				text = str(preset_button.conn_count)
			else: text = ""
		Types.CONN: 
			placeholder_text = "Введите соединения (без плобелов, разделяя запятыми)"
			if preset_button.conn != null:
				text = str(preset_button.conn).replace("[","").replace("]","").replace("\"","").replace("&","")
			else: text = ""
		Types.OFFSET:
			placeholder_text = "Введите смещение по x и по y (без плобелов, разделяя запятыми)"
			if preset_button.offset != null:
				text = str(preset_button.offset.x)+","+str(preset_button.offset.y)
			else: text = ""
		Types.WIDTH:
			placeholder_text = "Введите ширину, не меньше 100px"
			if preset_button.size != null:
				text = str(size.x)
			else: text = ""
		_: text = ""; placeholder_text = ""
	return text

func setup_setter(preset_button:DreamButton, value_type:int, pos:Vector2 = Vector2.INF) -> void:
	if (value_type == Types.OFFSET or value_type == Types.WIDTH) \
	 and root_node.is_replesed_by_drag: return
	visible = true
	editable = true
	grab_focus()
	root_node.set_diabled()
	button = preset_button
	type = value_type
	if pos != Vector2.INF: global_position = pos+Vector2(0,8)
	setup_cancel(setup_text(preset_button))
	match type:
		Types.IGNORE: size.x = 100; clear_button_enabled = false
		Types.ID: size.x = 250; clear_button_enabled = true
		Types.NAME: size.x = 250; clear_button_enabled = true
		Types.CONN_NUMBER: size.x = 100; clear_button_enabled = false
		Types.CONN: size.x = 500; clear_button_enabled = false
		Types.OFFSET: size.x = 500; clear_button_enabled = false
		Types.WIDTH: size.x = 300; clear_button_enabled = true
		_: size.x = 100; clear_button_enabled = false

func _input(event: InputEvent) -> void:
	if event is InputEventKey \
	 and event.is_pressed() \
	 and event.keycode == KEY_ENTER \
	 and button != null \
	 and visible:
		set_value(text)
