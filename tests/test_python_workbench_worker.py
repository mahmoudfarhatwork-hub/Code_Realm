from __future__ import annotations

import json
import os
import pathlib
import subprocess
import sys
import unittest

PROJECT_ROOT = pathlib.Path(__file__).resolve().parents[1]
WORKER_PATH = PROJECT_ROOT / "python_workbench" / "worker.py"


class PythonWorkbenchWorkerTests(unittest.TestCase):
    def setUp(self) -> None:
        self.env = os.environ.copy()
        self.env.pop("CODE_REALM_ENABLE_UNSANDBOXED_DEV_RUNNER", None)
        self.env.pop("CODE_REALM_PYTHON", None)

    def invoke(self, request: dict, *, enabled: bool = True) -> dict:
        env = self.env.copy()
        if enabled:
            env["CODE_REALM_ENABLE_UNSANDBOXED_DEV_RUNNER"] = "1"
        completed = subprocess.run(
            [sys.executable, str(WORKER_PATH)],
            input=json.dumps(request, ensure_ascii=False) + "\n",
            text=True,
            capture_output=True,
            cwd=PROJECT_ROOT,
            env=env,
            timeout=12,
            check=False,
        )
        self.assertEqual(completed.returncode, 0, completed.stderr)
        lines = [line for line in completed.stdout.splitlines() if line.strip()]
        self.assertEqual(len(lines), 1, completed.stdout)
        return json.loads(lines[0])

    def test_handshake_reports_real_cpython_and_protocol(self) -> None:
        result = self.invoke({"id": "hello", "action": "handshake"}, enabled=False)
        self.assertTrue(result["success"])
        self.assertEqual(result["id"], "hello")
        self.assertEqual(result["implementation"], "cpython")
        self.assertEqual(result["protocol"], 1)
        self.assertFalse(result["runner_enabled"])

    def test_execution_is_fail_closed_without_explicit_dev_flag(self) -> None:
        result = self.invoke(
            {"id": 1, "action": "run_project", "files": {"main.py": "print('unsafe')"}},
            enabled=False,
        )
        self.assertFalse(result["success"])
        self.assertIn("not a production sandbox", result["error"])

    def test_executes_real_python_and_returns_stdout(self) -> None:
        result = self.invoke({
            "id": "print",
            "action": "run_project",
            "files": {"main.py": "print(6 * 7)\n"},
        })
        self.assertTrue(result["success"], result)
        self.assertEqual(result["stdout"], "42\n")
        self.assertEqual(result["stderr"], "")
        self.assertEqual(result["exit_code"], 0)

    def test_stdin_and_multiple_project_modules_work(self) -> None:
        result = self.invoke({
            "id": "project",
            "action": "run_project",
            "files": {
                "main.py": "from helpers.maths import add\nname = input('Name: ')\nprint(f'Hello {name}; result={add(2, 3)}')\n",
                "helpers/__init__.py": "",
                "helpers/maths.py": "def add(a, b):\n    return a + b\n",
            },
            "stdin": "Ada\n",
        })
        self.assertTrue(result["success"], result)
        self.assertEqual(result["stdout"], "Name: Hello Ada; result=5\n")

    def test_syntax_errors_are_returned_as_stderr(self) -> None:
        result = self.invoke({
            "id": "syntax",
            "action": "run_project",
            "files": {"main.py": "if True print('bad')\n"},
        })
        self.assertFalse(result["success"])
        self.assertNotEqual(result["exit_code"], 0)
        self.assertIn("SyntaxError", result["stderr"])
        self.assertIn("main.py", result["stderr"])

    def test_runtime_timeout_terminates_script(self) -> None:
        result = self.invoke({
            "id": "timeout",
            "action": "run_project",
            "files": {"main.py": "while True:\n    pass\n"},
            "timeout_seconds": 0.2,
        })
        self.assertTrue(result["timed_out"])
        self.assertFalse(result["success"])

    def test_output_limit_terminates_script(self) -> None:
        result = self.invoke({
            "id": "output-limit",
            "action": "run_project",
            "files": {"main.py": "while True:\n    print('0123456789' * 1000)\n"},
            "timeout_seconds": 4,
        })
        self.assertTrue(result["output_limited"])
        self.assertFalse(result["success"])
        self.assertLessEqual(
            len(result["stdout"].encode("utf-8")) + len(result["stderr"].encode("utf-8")),
            64 * 1024,
        )

    def test_path_traversal_is_rejected_before_execution(self) -> None:
        result = self.invoke({
            "id": "traversal",
            "action": "run_project",
            "files": {"../escape.py": "print('bad')", "main.py": "print('ok')"},
        })
        self.assertFalse(result["success"])
        self.assertIn("unsafe relative path", result["error"])

    def test_missing_entrypoint_and_unsupported_actions_are_rejected(self) -> None:
        missing = self.invoke({"action": "run_project", "files": {"other.py": "pass"}})
        unsupported = self.invoke({"action": "eval"})
        self.assertFalse(missing["success"])
        self.assertIn("entrypoint is not present", missing["error"])
        self.assertFalse(unsupported["success"])
        self.assertEqual(unsupported["error"], "unsupported action")

    def test_request_and_file_size_limits_are_enforced(self) -> None:
        too_big = self.invoke({
            "action": "run_project",
            "files": {"main.py": "#" + "x" * (64 * 1024 + 1)},
        })
        self.assertFalse(too_big["success"])
        self.assertIn("exceeds 65536 bytes", too_big["error"])


if __name__ == "__main__":
    unittest.main(verbosity=2)
