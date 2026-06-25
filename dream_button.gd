extends Button
class_name  DreamButton
@onready var root_node:RootNode = get_tree().root.get_node("Main")

##ОСТРОЖНО! После свапа id и name оба могут работать не предсказуемо.
## id сейчас: показываемое имя.
@export var id:StringName = &"Dream button"
@export var conn_count:int = 0
@export var conn:Array[StringName]
var style
var offset:Vector2 = Vector2.ZERO

##ширина для распраделения детей
var avalible_area:float = 0
var original_index:int

func _pressed() -> void:
	if get_tree().root.has_node("Main"):
		root_node.conf.global_position = global_position
		root_node.conf.global_position.y += size.y*scale.y
		root_node.conf.button = self
		root_node.conf.show_popup()

func _process(_delta: float) -> void:
	text = id
	focus_mode = Control.FOCUS_NONE
	button_pressed = false

func _ready() -> void:
	connect("child_entered_tree",Callable(self,"_on_child_entered_tree"))
	connect("child_exiting_tree",Callable(self,"_on_child_exiting_tree"))
	original_index = z_index


func restructure():
	for i:DreamButton in get_children(true):
		i.reparent($"../../TPMNode",false)
	$"../../TPMNode".structure()

func calc_pos():
	var c = 1
	var sec_width = avalible_area/get_child_count()
	for i:DreamButton in get_children():
		if i.has_method("calc_pos"): i.avalible_area = sec_width; i.calc_pos()
		if get_child_count() == 1:
			i.position.x = (sec_width*c)-(sec_width)
		elif get_child_count() == 2:
			i.position.x = (sec_width*c)-(sec_width*1.5)
		elif get_child_count()%2 == 0:
			i.position.x = (sec_width*c)-(sec_width*(0.6*get_child_count()))
		else:
			@warning_ignore("integer_division")
			i.position.x = (sec_width*c)-(sec_width*(ceil(get_child_count()/2)+1))
		i.position.x += i.offset.x
		i.position.y = i.size.y*i.scale.y+32+(10*get_child_count()) + i.offset.y
		c += 1 
	for i:Button in get_children():
		i.queue_redraw()

func _draw() -> void:
	if root_node.show_original_position_on_drag:
		draw_original_pos()
	if conn_count == 0: return
	draw_connections_lines()
	if get_child_count() > 0: draw_outlined_dot(Color("505050FF"), Color("232323FF"), Vector2(size.x/2,size.y),0,180)
	if get_child_count() < conn_count:
		draw_outlined_dot(Color("929292ff"), Color("232323FF"), Vector2(size.x,size.y/2),-90,90)
	

func draw_outlined_dot(dot_color:Color, ountline_color:Color, dot_position:Vector2, start_angle:float, end_engle:float) -> void:
	draw_arc(dot_position,9,deg_to_rad(start_angle),deg_to_rad(end_engle),10,ountline_color,2)
	draw_circle(dot_position,7,dot_color,true,-1,true)

func draw_connections_lines() -> void:
	for i in range(conn_count):
		if i <= get_child_count()-1:
			draw_line( Vector2(size.x/2,size.y),
				get_child(i).position+Vector2(get_child(i).size.x/2,0),
				Color("232323FF"),8,true )
			draw_line( Vector2(size.x/2,size.y),
				get_child(i).position+Vector2(get_child(i).size.x/2,0),
				Color("3f3f3fff"),5,true )
			draw_outlined_dot(Color("505050FF"), Color("232323FF"),get_child(i).position+Vector2(get_child(i).size.x/2,0),0,-180)

func draw_original_pos():
	if root_node.state == root_node.MOUSE_INPUT_STATE.DRAG:
		draw_rect(Rect2(-offset,size),Color("0e0e0e25"),true,-1,true)

func _on_child_entered_tree(_node: Node):
	calc_pos()

func _on_child_exiting_tree(_node: Node):
	calc_pos()

func _on_focus_entered() -> void:
	z_index = 999

func _on_focus_exited() -> void:
	z_index = original_index

func _on_tpm_node_structured() -> void:
	var node:Node
	var repearent_list:Array = []
	for i in $"../../TPMNode".get_child_count():
		node = $"../../TPMNode".get_child(i)
		if node == null:
			await get_tree().create_timer(0.1).timeout
			repearent_list.append(node.get_path())
		else:
			repearent_list.append(node.get_path())
	for i in repearent_list:
		node = get_tree().root.get_node(i)
		get_tree().root.get_node(i).reparent(self,false)
		node.queue_redraw()
	calc_pos()
