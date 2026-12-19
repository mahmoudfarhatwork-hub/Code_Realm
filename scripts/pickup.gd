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
	if ProgressStore.collect_item(item_id, reward_gems):
		collected.emit(item_id)
		queue_free()
	elif ProgressStore.inventory.has(item_id):
		queue_free()
	else:
		push_warning("Pickup was not consumed because progress could not be saved: " + item_id)
