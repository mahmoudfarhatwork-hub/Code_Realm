extends Area3D
class_name RealmPickup

signal collected(item_id: String)

@export var item_id := "crystal"
@export var reward_gems := 1

func _ready() -> void:
	monitoring = true
	monitorable = true
	if ProgressStore.inventory.has(item_id):
		queue_free()
		return
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	if not body is PlayerController:
		return
	collected.emit(item_id)
	ProgressStore.gems += reward_gems
	ProgressStore.inventory.append(item_id)
	ProgressStore.save_game()
	ProgressStore.progress_changed.emit()
	queue_free()
