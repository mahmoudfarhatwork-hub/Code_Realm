from __future__ import annotations

import json
import sys
import unittest
import uuid
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from scripts.platform_contracts import (  # noqa: E402
    MAX_MESSAGE_BYTES,
    validate_relative_workspace_path,
    validate_worker_message,
)


SCHEMA_DIR = ROOT / "docs" / "architecture" / "contracts" / "schemas"


class WorkspacePathTests(unittest.TestCase):
    def test_accepts_workspace_relative_paths(self) -> None:
        self.assertEqual(
            validate_relative_workspace_path("src/main.py"),
            "src/main.py",
        )
        self.assertEqual(
            validate_relative_workspace_path("docs/مقدمة.md"),
            "docs/مقدمة.md",
        )

    def test_rejects_absolute_or_traversal_paths(self) -> None:
        invalid_paths = [
            "",
            "/etc/passwd",
            "../secrets.txt",
            "src/../../outside.py",
            r"..\outside.py",
            r"C:\Users\Student\file.py",
            r"\\server\share\file.py",
            "folder/file:stream",
            "folder/CON.txt",
            "folder/trailing.",
            "folder/trailing ",
            "folder//file.py",
            "folder/./file.py",
        ]
        for value in invalid_paths:
            with self.subTest(value=value):
                with self.assertRaises(ValueError):
                    validate_relative_workspace_path(value)

    def test_rejects_non_string_paths(self) -> None:
        for value in (None, 3, [], {}):
            with self.subTest(value=value):
                with self.assertRaises(ValueError):
                    validate_relative_workspace_path(value)  # type: ignore[arg-type]


class WorkerMessageTests(unittest.TestCase):
    def make_message(self, **overrides):
        message = {
            "protocol_version": 1,
            "message_id": str(uuid.uuid4()),
            "kind": "request",
            "operation": "workspace.read",
            "project_id": str(uuid.uuid4()),
            "session_id": str(uuid.uuid4()),
            "payload": {"path": "src/main.py"},
        }
        message.update(overrides)
        return message

    def test_accepts_a_valid_workspace_read_request(self) -> None:
        message = self.make_message()
        self.assertEqual(validate_worker_message(message), message)

    def test_rejects_unknown_or_untrusted_operations(self) -> None:
        for operation in ("shell.exec", "process.spawn", "host.file.read"):
            with self.subTest(operation=operation):
                with self.assertRaises(ValueError):
                    validate_worker_message(self.make_message(operation=operation))

    def test_rejects_workspace_path_traversal(self) -> None:
        with self.assertRaises(ValueError):
            validate_worker_message(
                self.make_message(payload={"path": "../../outside.txt"})
            )

    def test_rejects_raw_shell_launch_parameters(self) -> None:
        message = self.make_message(
            operation="terminal.open",
            payload={
                "terminal_profile_id": "python-project-terminal",
                "command": "cmd.exe",
            },
        )
        with self.assertRaises(ValueError):
            validate_worker_message(message)

    def test_rejects_invalid_identity_and_protocol_version(self) -> None:
        with self.assertRaises(ValueError):
            validate_worker_message(self.make_message(project_id="not-a-uuid"))
        with self.assertRaises(ValueError):
            validate_worker_message(self.make_message(protocol_version=2))

    def test_rejects_oversized_messages(self) -> None:
        message = self.make_message(payload={"data": "x" * MAX_MESSAGE_BYTES})
        with self.assertRaises(ValueError):
            validate_worker_message(message)


class SchemaFileTests(unittest.TestCase):
    def test_all_contract_schemas_are_valid_json_and_versioned(self) -> None:
        schema_files = sorted(SCHEMA_DIR.glob("*.schema.json"))
        self.assertGreaterEqual(len(schema_files), 4)
        for path in schema_files:
            with self.subTest(schema=path.name):
                schema = json.loads(path.read_text(encoding="utf-8"))
                self.assertEqual(
                    schema.get("$schema"),
                    "https://json-schema.org/draft/2020-12/schema",
                )
                self.assertEqual(schema.get("type"), "object")
                self.assertTrue(schema.get("required"))


if __name__ == "__main__":
    unittest.main()
