extends Control
class_name RootNode

var button_template = preload("res://dream_button.tscn")

@onready var grath_root:DreamButton = $"Buttons/PtepAwprRPpwtrpPtprepgerpPRGEpr"
@onready var conf:MenuButton = $ConfigPopup
@onready var setter:Setter = $ValueSetter
@onready var creator:Creator = $ValueCreator
@onready var picker:ColorPicker = $ModulatePicker
@onready var camera:Camera2D = $Camera2D

var is_replesed_by_drag:bool = true
var show_original_position_on_drag:bool = false
var hide_note:bool = true
var savefile_name:String

enum MOUSE_INPUT_STATE {
	NONE = 0,
	DRAG = 1,
	LENGTH = 2
} 
var state:MOUSE_INPUT_STATE = MOUSE_INPUT_STATE.NONE

enum Types{
	IGNORE = 0,
	NAME = 1,
	CONN_NUMBER = 2,
	ADD = 3,
	REMOVE = 4,
	STYLE = 5,
	OFFSET = 6,
	WIDTH = 7, 
	ID = 9,
	CONN = 10
}

func set_diabled(is_disabled:bool=true, for_filter:bool=false) -> void:
	if for_filter:
		for node:DreamButton in get_tree().get_nodes_in_group("Button"): node.mouse_filter = Control.MOUSE_FILTER_IGNORE if is_disabled else Control.MOUSE_FILTER_STOP
	else: 
		for node:DreamButton in get_tree().get_nodes_in_group("Button"): node.disabled = is_disabled

func save():
	if !DirAccess.dir_exists_absolute("user://saves/"):
			DirAccess.make_dir_recursive_absolute("user://saves/")
	for i in get_tree().get_nodes_in_group("Button"):
		print(i.name)
	var template:String = \
	"""    \"NAME\":{
                \"id\": \"ID\",
                \"conn_count\": COUNT,
                \"conn\": CONN,
                \"offset\": OFFSET,
                \"width\": WIdHT,
                \"style\": \"\"
        },\n"""
	var savefile_text:String = "{\n"
	
	for node:DreamButton in get_tree().get_nodes_in_group("Button"):
		if node.name != $Buttons/PtepAwprRPpwtrpPtprepgerpPRGEpr.name:
			savefile_text += template \
			.replace("NAME", node.name).replace("ID", node.id) \
			.replace("COUNT", str(node.conn_count)).replace("CONN", str(node.conn).replace("&","")) \
			.replace("OFFSET", "{\"x\":"+str(node.offset.x)+",\"y\":"+str(node.offset.y)+"}") \
			.replace("WIdHT", str(node.size.x))
	savefile_text += "}"
	var file = FileAccess.open("user://saves/"+savefile_name,FileAccess.WRITE)
	file.store_string(savefile_text)
	file.close()
	#$TextEdit.text = savefile_text

func load_save() -> void:
	if !DirAccess.dir_exists_absolute("user://saves/"):
			DirAccess.make_dir_recursive_absolute("user://saves/")
	var file = FileAccess.open("user://saves/"+savefile_name,FileAccess.READ)
	if file == null: push_error("Can't find file"); return
	file =  file.get_as_text()
	var json = JSON.new()
	var info_dic:Dictionary = {}
	var node_ins:DreamButton
	if json.parse(file) != OK: 
		push_error("Can't parse file: [",json.get_error_line(),"]", json.get_error_message())
		return
	for node in json.data:
		info_dic["name"] = node
		for info in json.data[node]:
			info_dic[info] = json.data[node][info]
		print(info_dic)
		node_ins = button_template.instantiate()
		node_ins.name = info_dic["name"]
		node_ins.id = info_dic["id"]
		node_ins.conn_count = info_dic["conn_count"]
		#print(Vector2(info_dic["offset"]["x"],info_dic["offset"]["y"]))
		for con in info_dic["conn"]:
			node_ins.conn.append(StringName(con))
		node_ins.size.x = info_dic["width"]
		node_ins.offset += Vector2(info_dic["offset"]["x"],info_dic["offset"]["y"])
		print(node_ins.offset)
		$TPMNode.add_child(node_ins)
	build_grath()
	await get_tree().create_timer(0.01).timeout
	$Buttons/PtepAwprRPpwtrpPtprepgerpPRGEpr.calc_pos()
	$Buttons/PtepAwprRPpwtrpPtprepgerpPRGEpr.queue_redraw()

func build_grath() -> int:
	var _root:Node = $"TPMNode"
	var cur_node:DreamButton
	var ban_list = []
	#очищяет древо
	for node:DreamButton in grath_root.get_children(false):
		node.queue_free()
	#строит новое древо комируя из _root
	for node:DreamButton in _root.get_children(false):
		cur_node = node.duplicate()
		cur_node.offset = node.offset
		cur_node.position -= node.offset
		for i in cur_node.conn:
			cur_node.add_child(_root.get_node(NodePath(i)).duplicate())
			ban_list.append(i)
		if !(node.name in ban_list): 
			grath_root.add_child(cur_node)
			grath_root.conn.append(node.name)
			grath_root.conn_count += 1
	$Buttons.calc_pos()
	grath_root.queue_redraw()
	#очищяет _root
	for node:DreamButton in _root.get_children(false):
		node.queue_free()
	return 1
