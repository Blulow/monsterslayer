extends ColorRect

const TRANSITION_SPEED: float = 0.01

var progress: float = 0.0
var transition: bool = false

var closed: bool = false
var mission_id: int

func _ready() -> void:
	MissionManager.map_transition.connect(_on_map_transition)

func _process(delta: float) -> void:
	if not transition: return
	
	if progress < 1.0:
		set_instance_shader_parameter("progress", progress)
		if progress >= 0.5 and not closed:
			MissionManager.map_closed.emit(mission_id)
			closed = true
		progress += TRANSITION_SPEED
	else:
		progress = 0
		visible = false
		closed = false
		transition = false

func _on_map_transition(_mission_id: int) -> void:
	visible = true
	transition = true
	mission_id = _mission_id
	
