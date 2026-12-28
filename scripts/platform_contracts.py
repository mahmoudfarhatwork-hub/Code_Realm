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
_UUID_PATTERN = re.compile(r"^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$")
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
    if any(ord(character) < 32 or character in '<>"|?*' for character in value):
        raise ValueError("control characters and Windows-invalid filename characters are not allowed")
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
    if not isinstance(value, str) or not _UUID_PATTERN.fullmatch(value):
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

    if type(message.get("protocol_version")) is not int or message["protocol_version"] != PROTOCOL_VERSION:
        raise ValueError("unsupported protocol version")
    if not _is_uuid(message.get("message_id")):
        raise ValueError("message_id must be a UUID")
    if not _is_uuid(message.get("project_id")):
        raise ValueError("project_id must be a UUID")

    kind = message.get("kind")
    operation = message.get("operation")
    if not isinstance(kind, str) or kind not in {"request", "response", "event"}:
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


_LANGUAGE_ID = re.compile(r"^[a-z][a-z0-9_-]{0,31}$")
_ADAPTER_ID = re.compile(r"^[a-z][a-z0-9_.-]{0,63}$")
_RUNTIME_PROFILE_ID = re.compile(r"^[a-z][a-z0-9_.-]{0,63}$")
_SHA256 = re.compile(r"^[a-fA-F0-9]{64}$")
_EXECUTION_CAPABILITIES = {
    "execution.run",
    "execution.build",
    "execution.test",
    "execution.repl",
}
_LANGUAGE_CAPABILITIES = {
    "editor.language_server",
    "editor.syntax",
    "execution.run",
    "execution.build",
    "execution.test",
    "execution.repl",
    "debug.adapter",
    "terminal.restricted",
    "packages.managed",
    "format",
    "lint",
}
_TOOLCHAIN_KINDS = {
    "interpreter",
    "compiler",
    "runtime",
    "database_engine",
}
_IMPLEMENTATION_STATUSES = {"mock", "experimental", "supported"}
_SUPPORTED_PLATFORMS = {
    "windows-x64",
    "windows-arm64",
    "linux-x64",
    "linux-arm64",
    "macos-x64",
    "macos-arm64",
    "android-arm64",
    "ios-arm64",
}


def _require_string(
    value: Any,
    field: str,
    *,
    maximum: int,
    pattern: re.Pattern[str] | None = None,
    allow_empty: bool = False,
) -> str:
    if not isinstance(value, str):
        raise ValueError(f"{field} must be a string")
    if not allow_empty and not value:
        raise ValueError(f"{field} must not be empty")
    if len(value) > maximum:
        raise ValueError(f"{field} exceeds {maximum} characters")
    if pattern is not None and not pattern.fullmatch(value):
        raise ValueError(f"{field} has an invalid format")
    return value


def validate_project_manifest(manifest: Mapping[str, Any]) -> dict[str, Any]:
    """Validate version-1 project/workspace metadata.

    Paths are logical workspace-relative names. The worker must still resolve
    them beneath the assigned workspace root and defend against symlink,
    junction, and reparse-point escapes at the filesystem boundary.
    """
    if not isinstance(manifest, Mapping):
        raise ValueError("project manifest must be an object")

    allowed = {
        "schema_version",
        "project_id",
        "name",
        "language_id",
        "runtime_profile_id",
        "entry_point",
        "files",
        "dependencies",
        "curriculum_ref",
        "created_by_app_version",
    }
    if set(manifest) - allowed:
        raise ValueError("project manifest contains unknown fields")

    if type(manifest.get("schema_version")) is not int or manifest["schema_version"] != 1:
        raise ValueError("unsupported project manifest schema_version")
    if not _is_uuid(manifest.get("project_id")):
        raise ValueError("project_id must be a UUID")

    _require_string(manifest.get("name"), "name", maximum=80)
    _require_string(
        manifest.get("language_id"),
        "language_id",
        maximum=32,
        pattern=_LANGUAGE_ID,
    )
    _require_string(
        manifest.get("runtime_profile_id"),
        "runtime_profile_id",
        maximum=64,
        pattern=_RUNTIME_PROFILE_ID,
    )

    entry_point = validate_relative_workspace_path(manifest.get("entry_point"))
    files = manifest.get("files")
    if not isinstance(files, list) or not 1 <= len(files) <= 10000:
        raise ValueError("files must be a list containing 1 to 10000 paths")

    validated_files: list[str] = []
    seen: set[str] = set()
    for file_path in files:
        path = validate_relative_workspace_path(file_path)
        if path in seen:
            raise ValueError(f"duplicate project file path: {path}")
        seen.add(path)
        validated_files.append(path)

    if entry_point not in seen:
        raise ValueError("entry_point must be present in files")

    dependencies = manifest.get("dependencies")
    if "dependencies" in manifest:
        if not isinstance(dependencies, Mapping):
            raise ValueError("dependencies must be an object")
        if set(dependencies) - {"manifest", "lockfile"}:
            raise ValueError("dependencies contains unknown fields")
        for key, path_value in dependencies.items():
            validate_relative_workspace_path(path_value)

    curriculum_ref = manifest.get("curriculum_ref")
    if "curriculum_ref" in manifest:
        if not isinstance(curriculum_ref, Mapping):
            raise ValueError("curriculum_ref must be an object")
        if set(curriculum_ref) - {"path_id", "content_version", "lesson_id"}:
            raise ValueError("curriculum_ref contains unknown fields")
        if not {"path_id", "content_version"}.issubset(curriculum_ref):
            raise ValueError("curriculum_ref requires path_id and content_version")
        _require_string(curriculum_ref["path_id"], "curriculum_ref.path_id", maximum=100)
        _require_string(
            curriculum_ref["content_version"],
            "curriculum_ref.content_version",
            maximum=64,
        )
        if "lesson_id" in curriculum_ref:
            _require_string(
                curriculum_ref["lesson_id"],
                "curriculum_ref.lesson_id",
                maximum=100,
            )

    if "created_by_app_version" in manifest:
        _require_string(
            manifest["created_by_app_version"],
            "created_by_app_version",
            maximum=64,
            allow_empty=True,
        )

    return dict(manifest)


def validate_language_adapter(adapter: Mapping[str, Any]) -> dict[str, Any]:
    """Validate a language adapter and prevent mocks being reported as runnable.

    A "supported" adapter must identify a pinned real toolchain, provide its
    SHA-256 digest, and declare at least one real execution/build/test/REPL
    capability. This metadata check does not install or execute that toolchain;
    release verification must independently hash and test the actual binary.
    """
    if not isinstance(adapter, Mapping):
        raise ValueError("language adapter descriptor must be an object")

    allowed = {
        "schema_version",
        "adapter_id",
        "language_id",
        "display_name",
        "adapter_api_version",
        "implementation_status",
        "toolchain",
        "capabilities",
        "platforms",
        "notes",
    }
    if set(adapter) - allowed:
        raise ValueError("language adapter contains unknown fields")

    if type(adapter.get("schema_version")) is not int or adapter["schema_version"] != 1:
        raise ValueError("unsupported language adapter schema_version")
    if type(adapter.get("adapter_api_version")) is not int or adapter["adapter_api_version"] != 1:
        raise ValueError("unsupported adapter_api_version")

    _require_string(
        adapter.get("adapter_id"),
        "adapter_id",
        maximum=64,
        pattern=_ADAPTER_ID,
    )
    _require_string(
        adapter.get("language_id"),
        "language_id",
        maximum=32,
        pattern=_LANGUAGE_ID,
    )
    _require_string(adapter.get("display_name"), "display_name", maximum=80)

    status = adapter.get("implementation_status")
    if not isinstance(status, str) or status not in _IMPLEMENTATION_STATUSES:
        raise ValueError("invalid implementation_status")

    toolchain = adapter.get("toolchain")
    if not isinstance(toolchain, Mapping):
        raise ValueError("toolchain must be an object")
    toolchain_allowed = {
        "kind",
        "distribution_id",
        "version",
        "executable_id",
        "pinned",
        "sha256",
        "redistribution_license",
    }
    if set(toolchain) - toolchain_allowed:
        raise ValueError("toolchain contains unknown fields")
    toolchain_kind = toolchain.get("kind")
    if not isinstance(toolchain_kind, str) or toolchain_kind not in _TOOLCHAIN_KINDS:
        raise ValueError("invalid toolchain.kind")
    _require_string(toolchain.get("distribution_id"), "toolchain.distribution_id", maximum=120)
    _require_string(toolchain.get("version"), "toolchain.version", maximum=80)
    _require_string(
        toolchain.get("executable_id"),
        "toolchain.executable_id",
        maximum=64,
        pattern=_ADAPTER_ID,
    )
    if type(toolchain.get("pinned")) is not bool:
        raise ValueError("toolchain.pinned must be a boolean")

    digest = toolchain.get("sha256")
    if "sha256" in toolchain and (
        not isinstance(digest, str) or not _SHA256.fullmatch(digest)
    ):
        raise ValueError("toolchain.sha256 must contain 64 hexadecimal characters")
    if "redistribution_license" in toolchain:
        _require_string(
            toolchain["redistribution_license"],
            "toolchain.redistribution_license",
            maximum=120,
            allow_empty=True,
        )

    capabilities = adapter.get("capabilities")
    if not isinstance(capabilities, list) or any(not isinstance(item, str) for item in capabilities):
        raise ValueError("capabilities must be a list of strings")
    if len(capabilities) != len(set(capabilities)):
        raise ValueError("capabilities must not contain duplicates")
    unknown_capabilities = set(capabilities) - _LANGUAGE_CAPABILITIES
    if unknown_capabilities:
        raise ValueError(f"unsupported language capabilities: {sorted(unknown_capabilities)}")

    execution_capabilities = set(capabilities) & _EXECUTION_CAPABILITIES
    if status == "mock" and execution_capabilities:
        raise ValueError("mock adapters cannot claim real execution capabilities")
    if status == "supported":
        if not toolchain["pinned"] or not isinstance(digest, str) or not _SHA256.fullmatch(digest):
            raise ValueError("supported adapters require a pinned toolchain and SHA-256 digest")
        if not execution_capabilities:
            raise ValueError("supported adapters require a real execution/build/test/REPL capability")

    platforms = adapter.get("platforms")
    if "platforms" in adapter:
        if not isinstance(platforms, list) or any(not isinstance(item, str) for item in platforms):
            raise ValueError("platforms must be a list of strings")
        if len(platforms) != len(set(platforms)):
            raise ValueError("platforms must not contain duplicates")
        unknown_platforms = set(platforms) - _SUPPORTED_PLATFORMS
        if unknown_platforms:
            raise ValueError(f"unsupported platforms: {sorted(unknown_platforms)}")

    if "notes" in adapter:
        _require_string(adapter["notes"], "notes", maximum=1000, allow_empty=True)

    return dict(adapter)



def validate_execution_policy(policy: Mapping[str, Any]) -> dict[str, Any]:
    """Validate a bounded least-privilege execution policy.

    This validates requested limits only. The operating-system worker must
    actually enforce them; accepting this object is not proof of sandboxing.
    """
    if not isinstance(policy, Mapping):
        raise ValueError("execution policy must be an object")

    allowed = {
        "policy_version",
        "filesystem_scope",
        "network_access",
        "resource_limits",
        "process_policy",
    }
    if set(policy) != allowed:
        raise ValueError("execution policy must contain exactly the required fields")

    if type(policy.get("policy_version")) is not int or policy["policy_version"] != 1:
        raise ValueError("unsupported execution policy version")
    if policy.get("filesystem_scope") != "workspace_only":
        raise ValueError("filesystem_scope must be workspace_only")
    network_access = policy.get("network_access")
    if not isinstance(network_access, str) or network_access not in {"deny", "approved_package_gateway"}:
        raise ValueError("network_access must be deny or approved_package_gateway")

    limit_ranges = {
        "wall_time_ms": (100, 300000),
        "memory_mib": (32, 8192),
        "cpu_time_ms": (50, 300000),
        "stdout_bytes": (1024, 10485760),
        "disk_mib": (1, 2048),
        "process_count": (1, 64),
    }
    limits = policy.get("resource_limits")
    if not isinstance(limits, Mapping) or set(limits) != set(limit_ranges):
        raise ValueError("resource_limits must contain exactly the defined limit fields")
    for field, (minimum, maximum) in limit_ranges.items():
        value = limits.get(field)
        if type(value) is not int or not minimum <= value <= maximum:
            raise ValueError(f"resource_limits.{field} must be an integer from {minimum} to {maximum}")

    process_policy = policy.get("process_policy")
    expected_process_policy = {
        "restricted_identity": True,
        "kill_process_tree": True,
        "inherit_host_environment": False,
    }
    if not isinstance(process_policy, Mapping) or dict(process_policy) != expected_process_policy:
        raise ValueError("process_policy must enforce a restricted identity, process-tree cleanup, and no host environment inheritance")

    return dict(policy)
