extends Control

const PROTOCOL_VERSION: int = 1
const ALLOWED_MESSAGES: Array[String] = [
    "spike.ping",
    "spike.request_info",
]

@onready var web_view: Control = $WebView


func _ready() -> void:
    web_view.set("full_window_size", true)
    web_view.set("data_directory", "user://coderealm_ide_host_spike")
    web_view.set("focused_when_created", true)
    web_view.set("forward_input_events", false)
    web_view.set("zoom_hotkeys", true)
    web_view.set("clipboard", true)
    web_view.set("devtools", true)

    var ipc_error: Error = web_view.connect(
        "ipc_message",
        Callable(self, "_on_web_view_ipc_message")
    )
    if ipc_error != OK:
        push_error("Could not connect WebView ipc_message signal.")
        return

    var page_error: Error = web_view.connect(
        "page_load_finished",
        Callable(self, "_on_page_load_finished")
    )
    if page_error != OK:
        push_error("Could not connect WebView page_load_finished signal.")
        return

    web_view.call("load_url", "res://ui/index.html")


func _on_page_load_finished(_url: String) -> void:
    _send_to_page({
        "type": "host.ready",
        "protocol_version": PROTOCOL_VERSION,
        "message": "WebView host is ready.",
    })


func _on_web_view_ipc_message(raw_message: String) -> void:
    var parsed: Variant = JSON.parse_string(raw_message)
    if typeof(parsed) != TYPE_DICTIONARY:
        _send_error("invalid_json_object")
        return

    var message: Dictionary = parsed
    if int(message.get("protocol_version", -1)) != PROTOCOL_VERSION:
        _send_error("unsupported_protocol_version")
        return

    var message_type: String = str(message.get("type", ""))
    if not ALLOWED_MESSAGES.has(message_type):
        _send_error("unsupported_message_type")
        return

    match message_type:
        "spike.ping":
            _send_to_page({
                "type": "host.pong",
                "protocol_version": PROTOCOL_VERSION,
                "request_id": str(message.get("request_id", "")),
                "echo": str(message.get("value", "")),
            })
        "spike.request_info":
            var version_info: Dictionary = Engine.get_version_info()
            _send_to_page({
                "type": "host.info",
                "protocol_version": PROTOCOL_VERSION,
                "request_id": str(message.get("request_id", "")),
                "godot_version": str(version_info.get("string", "unknown")),
                "platform": OS.get_name(),
            })


func _send_error(reason: String) -> void:
    _send_to_page({
        "type": "host.error",
        "protocol_version": PROTOCOL_VERSION,
        "reason": reason,
    })


func _send_to_page(payload: Dictionary) -> void:
    if is_instance_valid(web_view):
        web_view.call("post_message", JSON.stringify(payload))
