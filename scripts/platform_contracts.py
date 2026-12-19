"""P1 contract checks for portable workspace paths and worker IPC envelopes.

These validators are defensive preflight checks, not an OS sandbox. The actual
worker must enforce filesystem containment and resource limits at the OS level.
"""
from __future__ import annotations

import json
import re
import uuid
from typing import Any, Mapping

PROTOCOL_VERSION = 1
MAX_MESSAGE_BYTES = 1_048_576
MAX_WORKSPACE_PATH_LENGTH = 240

REQUEST_OPERATIONS = {
    "session.start",
    "session.stop",
    "workspace.list",
    "workspace.read",
    "workspace.write",
    "language.run",
    "language.build",
    "language.test",
    "language.stdin",
    "execution.cancel",
    "terminal.open",
    "terminal.input",
    "terminal.close",
    "worker.health",
}
RESPONSE_OPERATIONS = REQUEST_OPERATIONS | {
    "worker.ready",
    "worker.stdout",
    "worker.stderr",
    "worker.diagnostics",
    "worker.progress",
    "worker.exit",
    "worker.failure",
}

_WINDOWS_RESERVED_NAMES = {
    "CON", "PRN", "AUX", "NUL",
    *(f"COM{i}" for i in range(1, 10)),
    *(f"LPT{i}" for i in range(1, 10)),
}


def validate_relative_workspace_path(value: str) -> str:
    """Validate a portable logical path before resolving it under a workspace.

    This rejects ambiguous Windows/POSIX path forms. It does not resolve
    symlinks or junctions; the worker must still canonicalize the final path
    and verify that it stays under the assigned workspace root.
    """
    if not isinstance(value, str) or not value:
        raise ValueError("workspace path must be a non-empty string")
    if len(value) > MAX_WORKSPACE_PATH_LENGTH:
        raise ValueError("workspace path is too long")
    if "\x00" in value or "\\" in value:
        raise ValueError("NUL bytes and backslashes are not allowed")
    if value.startswith("/") or re.match(r"^[A-Za-z]:", value):
        raise ValueError("absolute paths are not allowed")
    if ":" in value:
        raise ValueError("alternate data streams and drive syntax are not allowed")

    parts = value.split("/")
    if any(part in {"", ".", ".."} for part in parts):
        raise ValueError("empty, dot, and parent path segments are not allowed")

    for part in parts:
        if part.endswith((" ", ".")):
            raise ValueError("path segments cannot end with a space or dot")
        device_stem = part.split(".", 1)[0].upper()
        if device_stem in _WINDOWS_RESERVED_NAMES:
            raise ValueError("reserved Windows device names are not allowed")

    return value


def _is_uuid(value: Any) -> bool:
    if not isinstance(value, str):
        return False
    try:
        uuid.UUID(value)
    except (ValueError, AttributeError, TypeError):
        return False
    return True


def validate_worker_message(message: Mapping[str, Any]) -> dict[str, Any]:
    """Validate a bounded, versioned worker message envelope.

    This checks protocol shape only. Authorization, project ownership,
    session binding, IPC peer identity, and worker quotas must be checked by
    the supervisor/worker at runtime.
    """
    if not isinstance(message, Mapping):
        raise ValueError("message must be an object")

    allowed_fields = {
        "protocol_version",
        "message_id",
        "correlation_id",
        "kind",
        "operation",
        "project_id",
        "session_id",
        "payload",
        "sent_at_utc",
    }
    if set(message.keys()) - allowed_fields:
        raise ValueError("message contains unknown top-level fields")

    if message.get("protocol_version") != PROTOCOL_VERSION:
        raise ValueError("unsupported protocol version")
    if not _is_uuid(message.get("message_id")):
        raise ValueError("message_id must be a UUID")
    if not _is_uuid(message.get("project_id")):
        raise ValueError("project_id must be a UUID")

    kind = message.get("kind")
    operation = message.get("operation")
    if kind not in {"request", "response", "event"}:
        raise ValueError("unsupported message kind")
    if not isinstance(operation, str):
        raise ValueError("operation must be a string")

    if kind == "request" and operation not in REQUEST_OPERATIONS:
        raise ValueError("operation is not allowed for requests")
    if kind in {"response", "event"} and operation not in RESPONSE_OPERATIONS:
        raise ValueError("operation is not allowed for responses/events")

    session_id = message.get("session_id")
    if session_id is not None and not _is_uuid(session_id):
        raise ValueError("session_id must be null or a UUID")

    correlation_id = message.get("correlation_id")
    if correlation_id is not None and not _is_uuid(correlation_id):
        raise ValueError("correlation_id must be null or a UUID")

    payload = message.get("payload")
    if not isinstance(payload, Mapping):
        raise ValueError("payload must be an object")

    if operation in {"workspace.read", "workspace.write"}:
        validate_relative_workspace_path(payload.get("path"))

    if operation == "terminal.open":
        profile_id = payload.get("terminal_profile_id")
        if not isinstance(profile_id, str) or not re.fullmatch(
            r"[a-z][a-z0-9_.-]{0,63}", profile_id
        ):
            raise ValueError("terminal.open requires a named restricted profile")
        if {"command", "shell", "executable_path", "working_directory"} & set(payload):
            raise ValueError("raw shell commands and host paths are not accepted")

    encoded = json.dumps(message, ensure_ascii=False, separators=(",", ":")).encode("utf-8")
    if len(encoded) > MAX_MESSAGE_BYTES:
        raise ValueError("message exceeds the maximum encoded size")

    return dict(message)
