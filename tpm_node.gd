extends Control
@onready var root_node:RootNode = get_tree().root.get_node("Main")

signal structured

func structure():
	for node:DreamButton in get_children():
		for i_node:DreamButton in get_children():
			if i_node.name_tmp in node.conn:
				if i_node.name_tmp != node.name_tmp:
					print(i_node.name_tmp, "|", i_node.conn, "|", node.name_tmp, "|", node.conn)
					i_node.reparent(node)

@warning_ignore("confusable_identifier")
func _on_корень_pressed() -> void:
	structured.emit()
