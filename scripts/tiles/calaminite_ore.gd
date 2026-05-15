extends Tile

@onready var explosion_area = $ExplosionArea

const IMPACT_FORCE: float = 5000.0

func _on_broke(is_broken_by_player: bool) -> void:
	if not is_broken_by_player: return
	
	for i in explosion_area.get_overlapping_bodies():
		if i != self:
			if i.is_in_group("tile") and not i.is_in_group("border_tile"):
				i.break_block()
			elif i.is_in_group("player"):
				i.hit(5)
				i.velocity += (i.position - position).normalized() * IMPACT_FORCE
