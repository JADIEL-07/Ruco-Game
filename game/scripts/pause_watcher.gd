extends Node
## Escucha la accion "pause" incluso con el arbol en pausa.

signal toggled


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		toggled.emit()
