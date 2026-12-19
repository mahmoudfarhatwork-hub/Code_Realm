from __future__ import annotations

import json
import re
import sys
import unittest
import uuid
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from scripts.platform_contracts import (  # noqa: E402
    MAX_MESSAGE_BYTES,
    validate_execution_policy,
    validate_language_adapter,
    validate_project_manifest,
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
            "folder/query?.txt",
            "folder/line\nbreak.txt",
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
            validate_worker_message(
                self.make_message(message_id="{" + str(uuid.uuid4()) + "}")
            )
        with self.assertRaises(ValueError):
            validate_worker_message(self.make_message(protocol_version=2))
        with self.assertRaises(ValueError):
            validate_worker_message(self.make_message(protocol_version=True))

    def test_rejects_oversized_messages(self) -> None:
        message = self.make_message(payload={"data": "x" * MAX_MESSAGE_BYTES})
        with self.assertRaises(ValueError):
            validate_worker_message(message)



class ProjectManifestTests(unittest.TestCase):
    def make_manifest(self, **overrides):
        manifest = {
            "schema_version": 1,
            "project_id": str(uuid.uuid4()),
            "name": "Python Starter",
            "language_id": "python",
            "runtime_profile_id": "python.cpython-3-14",
            "entry_point": "src/main.py",
            "files": ["src/main.py", "src/helpers.py"],
            "dependencies": {
                "manifest": "requirements.txt",
                "lockfile": "requirements.lock",
            },
            "curriculum_ref": {
                "path_id": "programming.python",
                "content_version": "1.0",
                "lesson_id": "lesson_01",
            },
            "created_by_app_version": "0.1.0",
        }
        manifest.update(overrides)
        return manifest

    def test_accepts_a_valid_project_manifest(self) -> None:
        manifest = self.make_manifest()
        self.assertEqual(validate_project_manifest(manifest), manifest)

    def test_rejects_unknown_fields_and_invalid_language_ids(self) -> None:
        with self.assertRaises(ValueError):
            validate_project_manifest(self.make_manifest(extra="not allowed"))
        with self.assertRaises(ValueError):
            validate_project_manifest(self.make_manifest(language_id="Python 3"))

    def test_entry_point_must_belong_to_the_project_file_set(self) -> None:
        with self.assertRaises(ValueError):
            validate_project_manifest(
                self.make_manifest(entry_point="src/missing.py")
            )

    def test_rejects_duplicate_files_and_path_traversal(self) -> None:
        with self.assertRaises(ValueError):
            validate_project_manifest(
                self.make_manifest(files=["src/main.py", "src/main.py"])
            )
        with self.assertRaises(ValueError):
            validate_project_manifest(
                self.make_manifest(files=["src/main.py", "../outside.py"])
            )

    def test_rejects_invalid_project_identity_and_dependency_paths(self) -> None:
        with self.assertRaises(ValueError):
            validate_project_manifest(self.make_manifest(project_id="bad-id"))
        with self.assertRaises(ValueError):
            validate_project_manifest(
                self.make_manifest(
                    dependencies={"manifest": r"C:\\Users\\student\\requirements.txt"}
                )
            )

    def test_rejects_noncanonical_uuid_forms(self) -> None:
        with self.assertRaises(ValueError):
            validate_project_manifest(
                self.make_manifest(
                    project_id="urn:uuid:" + str(uuid.uuid4())
                )
            )

    def test_rejects_null_optional_objects_and_boolean_schema_version(self) -> None:
        with self.assertRaises(ValueError):
            validate_project_manifest(self.make_manifest(dependencies=None))
        with self.assertRaises(ValueError):
            validate_project_manifest(self.make_manifest(curriculum_ref=None))
        with self.assertRaises(ValueError):
            validate_project_manifest(self.make_manifest(schema_version=True))



    def test_project_manifest_schema_path_pattern_blocks_traversal(self) -> None:
        schema = json.loads(
            (SCHEMA_DIR / "project-manifest.schema.json").read_text(encoding="utf-8")
        )
        patterns = [
            schema["properties"]["entry_point"]["pattern"],
            schema["properties"]["files"]["items"]["pattern"],
            schema["properties"]["dependencies"]["properties"]["manifest"]["pattern"],
            schema["properties"]["dependencies"]["properties"]["lockfile"]["pattern"],
        ]
        for pattern in patterns:
            with self.subTest(pattern=pattern):
                self.assertIsNotNone(re.fullmatch(pattern, "src/main.py"))
                for unsafe in ("../outside.py", r"..\\outside.py", "folder//file.py", "folder/file:stream"):
                    with self.subTest(unsafe=unsafe):
                        self.assertIsNone(re.fullmatch(pattern, unsafe))

class LanguageAdapterTests(unittest.TestCase):
    def make_adapter(self, **overrides):
        adapter = {
            "schema_version": 1,
            "adapter_id": "python.cpython",
            "language_id": "python",
            "display_name": "Python",
            "adapter_api_version": 1,
            "implementation_status": "mock",
            "toolchain": {
                "kind": "interpreter",
                "distribution_id": "CPython",
                "version": "3.14.0",
                "executable_id": "python",
                "pinned": False,
            },
            "capabilities": [
                "editor.syntax",
                "editor.language_server",
            ],
            "platforms": ["windows-x64"],
            "notes": "Protocol fixture only.",
        }
        adapter.update(overrides)
        return adapter

    def test_accepts_a_protocol_only_mock_adapter(self) -> None:
        adapter = self.make_adapter()
        self.assertEqual(validate_language_adapter(adapter), adapter)

    def test_rejects_mock_adapter_claiming_real_execution(self) -> None:
        adapter = self.make_adapter(
            capabilities=["editor.syntax", "execution.run"]
        )
        with self.assertRaises(ValueError):
            validate_language_adapter(adapter)

    def test_supported_adapter_requires_pinned_toolchain_digest(self) -> None:
        adapter = self.make_adapter(
            implementation_status="supported",
            capabilities=["editor.syntax", "execution.run"],
            toolchain={
                "kind": "interpreter",
                "distribution_id": "CPython",
                "version": "3.14.0",
                "executable_id": "python",
                "pinned": True,
            },
        )
        with self.assertRaises(ValueError):
            validate_language_adapter(adapter)

    def test_supported_adapter_requires_execution_capability(self) -> None:
        adapter = self.make_adapter(
            implementation_status="supported",
            capabilities=["editor.syntax"],
            toolchain={
                "kind": "interpreter",
                "distribution_id": "CPython",
                "version": "3.14.0",
                "executable_id": "python",
                "pinned": True,
                "sha256": "a" * 64,
            },
        )
        with self.assertRaises(ValueError):
            validate_language_adapter(adapter)

    def test_accepts_supported_adapter_shape_only_with_real_toolchain_metadata(self) -> None:
        adapter = self.make_adapter(
            implementation_status="supported",
            capabilities=["editor.syntax", "execution.run"],
            toolchain={
                "kind": "interpreter",
                "distribution_id": "CPython",
                "version": "3.14.0",
                "executable_id": "python",
                "pinned": True,
                "sha256": "a" * 64,
                "redistribution_license": "PSF-2.0",
            },
        )
        self.assertEqual(validate_language_adapter(adapter), adapter)

    def test_rejects_unknown_or_malformed_capabilities(self) -> None:
        for capabilities in (
            ["editor.syntax", "arbitrary.shell"],
            ["editor.syntax", 7],
            ["editor.syntax", "editor.syntax"],
        ):
            with self.subTest(capabilities=capabilities):
                with self.assertRaises(ValueError):
                    validate_language_adapter(
                        self.make_adapter(capabilities=capabilities)
                    )

    def test_rejects_null_platforms_and_boolean_api_versions(self) -> None:
        with self.assertRaises(ValueError):
            validate_language_adapter(self.make_adapter(platforms=None))
        with self.assertRaises(ValueError):
            validate_language_adapter(self.make_adapter(adapter_api_version=True))



class ExecutionPolicyTests(unittest.TestCase):
    def make_policy(self, **overrides):
        policy = {
            "policy_version": 1,
            "filesystem_scope": "workspace_only",
            "network_access": "deny",
            "resource_limits": {
                "wall_time_ms": 10000,
                "memory_mib": 256,
                "cpu_time_ms": 5000,
                "stdout_bytes": 65536,
                "disk_mib": 64,
                "process_count": 8,
            },
            "process_policy": {
                "restricted_identity": True,
                "kill_process_tree": True,
                "inherit_host_environment": False,
            },
        }
        policy.update(overrides)
        return policy

    def test_accepts_default_restricted_execution_policy(self) -> None:
        policy = self.make_policy()
        self.assertEqual(validate_execution_policy(policy), policy)

    def test_checked_in_default_policy_example_passes_validation(self) -> None:
        policy = json.loads(
            (ROOT / "docs" / "architecture" / "contracts" / "examples" / "default-execution-policy.json").read_text(encoding="utf-8")
        )
        self.assertEqual(validate_execution_policy(policy), policy)

    def test_rejects_broader_filesystem_scope_and_unknown_network(self) -> None:
        with self.assertRaises(ValueError):
            validate_execution_policy(self.make_policy(filesystem_scope="host"))
        with self.assertRaises(ValueError):
            validate_execution_policy(self.make_policy(network_access="unrestricted"))

    def test_rejects_boolean_or_out_of_range_resource_limits(self) -> None:
        limits = self.make_policy()["resource_limits"]
        for field, value in (("memory_mib", True), ("process_count", 0), ("stdout_bytes", 50_000_000)):
            with self.subTest(field=field, value=value):
                invalid_limits = dict(limits)
                invalid_limits[field] = value
                with self.assertRaises(ValueError):
                    validate_execution_policy(
                        self.make_policy(resource_limits=invalid_limits)
                    )

    def test_rejects_host_environment_inheritance_or_missing_tree_cleanup(self) -> None:
        with self.assertRaises(ValueError):
            validate_execution_policy(
                self.make_policy(
                    process_policy={
                        "restricted_identity": True,
                        "kill_process_tree": True,
                        "inherit_host_environment": True,
                    }
                )
            )


class SchemaFileTests(unittest.TestCase):
    def test_all_contract_schemas_are_valid_json_and_versioned(self) -> None:
        schema_files = sorted(SCHEMA_DIR.glob("*.schema.json"))
        self.assertGreaterEqual(len(schema_files), 10)
        for path in schema_files:
            with self.subTest(schema=path.name):
                schema = json.loads(path.read_text(encoding="utf-8"))
                self.assertEqual(
                    schema.get("$schema"),
                    "https://json-schema.org/draft/2020-12/schema",
                )
                self.assertEqual(schema.get("type"), "object")
                self.assertTrue(schema.get("required"))



class PlatformDataContractTests(unittest.TestCase):
    def load_schema(self, name: str):
        return json.loads((SCHEMA_DIR / name).read_text(encoding="utf-8"))

    def test_identity_link_contains_no_provider_tokens_or_client_secrets(self) -> None:
        schema = self.load_schema("identity-provider-link.schema.json")
        self.assertFalse(schema["additionalProperties"])
        properties = schema["properties"]
        self.assertIn("provider_subject_ref", properties)
        forbidden = {"access_token", "refresh_token", "client_secret", "service_role_key"}
        self.assertFalse(forbidden & set(properties))

    def test_profile_defaults_are_private_and_minimize_personal_data(self) -> None:
        schema = self.load_schema("learner-profile.schema.json")
        properties = schema["properties"]
        self.assertNotIn("date_of_birth", properties)
        self.assertNotIn("national_id", properties)
        privacy = properties["privacy"]["properties"]
        self.assertEqual(privacy["visibility"]["default"], "private")
        self.assertFalse(privacy["friend_requests_enabled"]["default"])
        self.assertFalse(privacy["direct_messages_enabled"]["default"])
        self.assertFalse(privacy["portfolio_sharing_enabled"]["default"])

    def test_progress_events_are_idempotent_and_not_client_authoritative(self) -> None:
        schema = self.load_schema("progress-event.schema.json")
        self.assertIn("idempotency_key", schema["required"])
        properties = schema["properties"]
        self.assertNotIn("profile_id", properties)
        self.assertNotIn("xp_awarded", properties)
        self.assertNotIn("score", properties)

    def test_ctf_attempt_records_store_verified_results_not_raw_flags(self) -> None:
        schema = self.load_schema("ctf-attempt-record.schema.json")
        self.assertIn("outcome", schema["required"])
        self.assertIn("points_awarded", schema["required"])
        properties = schema["properties"]
        self.assertIn("submission_fingerprint", properties)
        forbidden = {"flag", "answer", "submitted_value", "access_token"}
        self.assertFalse(forbidden & set(properties))

    def test_lab_sessions_do_not_store_connection_credentials(self) -> None:
        schema = self.load_schema("lab-session.schema.json")
        self.assertIn("resource_profile_id", schema["required"])
        self.assertIn("network_policy_id", schema["required"])
        properties = schema["properties"]
        forbidden = {"access_token", "connection_secret", "ssh_private_key", "endpoint_password"}
        self.assertFalse(forbidden & set(properties))

    def test_external_connector_requires_authorization_and_content_rights(self) -> None:
        schema = self.load_schema("external-provider-connector.schema.json")
        self.assertIn("authorization_basis", schema["required"])
        self.assertIn("content_rights", schema["required"])
        properties = schema["properties"]
        self.assertNotIn("access_token", properties)
        self.assertNotIn("refresh_token", properties)


if __name__ == "__main__":
    unittest.main()
