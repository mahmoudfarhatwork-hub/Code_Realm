"""Development-only CPython worker prototype for Code Realm.

This process speaks newline-delimited JSON over stdin/stdout. It is intentionally
fail-closed unless CODE_REALM_ENABLE_UNSANDBOXED_DEV_RUNNER=1 is set. It is NOT a
security sandbox and must not be exposed to the shipped game until the Windows
AppContainer + Job Object gate in the workbench roadmap is implemented.
"""
from __future__ import annotations

import json
import math
import os
import pathlib
import subprocess
import sys
import tempfile
import threading
import time
from typing import Any

PROTOCOL_VERSION = 1
MAX_REQUEST_BYTES = 256 * 1024
MAX_FILES = 32
MAX_FILE_BYTES = 64 * 1024
MAX_TOTAL_FILE_BYTES = 256 * 1024
MAX_STDIN_BYTES = 16 * 1024
MAX_OUTPUT_BYTES = 64 * 1024
MAX_RUNTIME_SECONDS = 5.0

_BOOTSTRAP = r'''
import os, runpy, sys
entry = os.path.abspath(sys.argv[1])
project = os.path.dirname(entry)
sys.path.insert(0, project)
sys.argv = [entry]
runpy.run_path(entry, run_name="__main__")
'''.strip()


class RequestError(ValueError):
    """Raised when a protocol request is invalid."""


def _response(request_id: Any, **payload: Any) -> dict[str, Any]:
    return {"protocol": PROTOCOL_VERSION, "id": request_id, **payload}


def _runtime_environment(python_executable: str) -> dict[str, str]:
    """Return a small environment without inheriting user secrets or PYTHONPATH."""
    runtime_dir = str(pathlib.Path(python_executable).resolve().parent)
    env = {
        "PATH": runtime_dir,
        "PYTHONIOENCODING": "utf-8",
        "PYTHONUTF8": "1",
    }
    if os.name == "nt":
        for key in ("SYSTEMROOT", "WINDIR", "TEMP", "TMP"):
            value = os.environ.get(key)
            if value:
                env[key] = value
        system_root = env.get("SYSTEMROOT") or env.get("WINDIR")
        if system_root:
            env["PATH"] = runtime_dir + os.pathsep + str(pathlib.Path(system_root) / "System32")
    return env


def _validate_files(files: Any, entrypoint: Any) -> tuple[dict[str, str], str]:
    if not isinstance(files, dict) or not files:
        raise RequestError("files must be a non-empty object mapping relative paths to UTF-8 text")
    if len(files) > MAX_FILES:
        raise RequestError(f"files exceeds the limit of {MAX_FILES}")
    total = 0
    clean: dict[str, str] = {}
    for raw_path, content in files.items():
        if not isinstance(raw_path, str) or not raw_path or "\\" in raw_path or ":" in raw_path:
            raise RequestError("file paths must be non-empty relative POSIX paths")
        path = pathlib.PurePosixPath(raw_path)
        if path.is_absolute() or any(part in ("", ".", "..") for part in path.parts):
            raise RequestError(f"unsafe relative path: {raw_path!r}")
        if not isinstance(content, str):
            raise RequestError(f"file content must be text: {raw_path}")
        encoded_size = len(content.encode("utf-8"))
        if encoded_size > MAX_FILE_BYTES:
            raise RequestError(f"file exceeds {MAX_FILE_BYTES} bytes: {raw_path}")
        total += encoded_size
        if total > MAX_TOTAL_FILE_BYTES:
            raise RequestError(f"project files exceed {MAX_TOTAL_FILE_BYTES} bytes")
        clean[path.as_posix()] = content

    if not isinstance(entrypoint, str) or not entrypoint:
        raise RequestError("entrypoint must be a relative path")
    entry = pathlib.PurePosixPath(entrypoint)
    if entry.is_absolute() or "\\" in entrypoint or ":" in entrypoint or any(part in ("", ".", "..") for part in entry.parts):
        raise RequestError("entrypoint must be a safe relative POSIX path")
    entry_name = entry.as_posix()
    if entry_name not in clean:
        raise RequestError("entrypoint is not present in files")
    if not entry_name.endswith(".py"):
        raise RequestError("entrypoint must be a .py file")
    return clean, entry_name


def _terminate(process: subprocess.Popen[bytes]) -> None:
    if process.poll() is not None:
        return
    try:
        if os.name == "nt":
            process.kill()
        else:
            import signal
            os.killpg(process.pid, signal.SIGKILL)
    except (OSError, ProcessLookupError):
        try:
            process.kill()
        except OSError:
            pass


def _read_limited(file_obj: Any, limit: int) -> bytes:
    file_obj.flush()
    file_obj.seek(0)
    return file_obj.read(limit)


def run_project(request: dict[str, Any]) -> dict[str, Any]:
    if os.environ.get("CODE_REALM_ENABLE_UNSANDBOXED_DEV_RUNNER") != "1":
        raise RequestError("execution is disabled: the development-only runner is not a production sandbox")

    files, entrypoint = _validate_files(request.get("files"), request.get("entrypoint", "main.py"))
    stdin_text = request.get("stdin", "")
    if not isinstance(stdin_text, str) or len(stdin_text.encode("utf-8")) > MAX_STDIN_BYTES:
        raise RequestError(f"stdin must be text no larger than {MAX_STDIN_BYTES} bytes")

    requested_timeout = request.get("timeout_seconds", 2.0)
    if isinstance(requested_timeout, bool) or not isinstance(requested_timeout, (int, float)):
        raise RequestError("timeout_seconds must be a number")
    timeout_value = float(requested_timeout)
    if not math.isfinite(timeout_value):
        raise RequestError("timeout_seconds must be finite")
    timeout_seconds = min(max(timeout_value, 0.1), MAX_RUNTIME_SECONDS)

    python_executable = os.environ.get("CODE_REALM_PYTHON", sys.executable)
    if not pathlib.Path(python_executable).is_file():
        raise RequestError("configured CPython executable does not exist")

    with tempfile.TemporaryDirectory(prefix="coderealm-python-") as temporary_dir:
        workspace = pathlib.Path(temporary_dir).resolve()
        for relative_name, content in files.items():
            destination = (workspace / pathlib.PurePosixPath(relative_name)).resolve()
            if workspace not in destination.parents:
                raise RequestError("project file escapes the temporary workspace")
            destination.parent.mkdir(parents=True, exist_ok=True)
            destination.write_text(content, encoding="utf-8", newline="")

        script_path = workspace / pathlib.PurePosixPath(entrypoint)
        command = [python_executable, "-I", "-S", "-c", _BOOTSTRAP, str(script_path)]
        creationflags = subprocess.CREATE_NEW_PROCESS_GROUP if os.name == "nt" else 0
        started = time.monotonic()
        with tempfile.TemporaryFile(mode="w+b") as stdout_file, tempfile.TemporaryFile(mode="w+b") as stderr_file:
            process = subprocess.Popen(
                command,
                cwd=str(workspace),
                env=_runtime_environment(python_executable),
                stdin=subprocess.PIPE,
                stdout=stdout_file,
                stderr=stderr_file,
                creationflags=creationflags,
                start_new_session=(os.name != "nt"),
            )

            input_error: list[str] = []

            def write_stdin() -> None:
                try:
                    assert process.stdin is not None
                    process.stdin.write(stdin_text.encode("utf-8"))
                    process.stdin.close()
                except (BrokenPipeError, OSError) as error:
                    input_error.append(str(error))

            input_thread = threading.Thread(target=write_stdin, name="python-worker-stdin", daemon=True)
            input_thread.start()
            timed_out = False
            output_limited = False
            while process.poll() is None:
                elapsed = time.monotonic() - started
                output_size = os.fstat(stdout_file.fileno()).st_size + os.fstat(stderr_file.fileno()).st_size
                if output_size > MAX_OUTPUT_BYTES:
                    output_limited = True
                    _terminate(process)
                    break
                if elapsed >= timeout_seconds:
                    timed_out = True
                    _terminate(process)
                    break
                time.sleep(0.02)

            total_output_size = os.fstat(stdout_file.fileno()).st_size + os.fstat(stderr_file.fileno()).st_size
            if total_output_size > MAX_OUTPUT_BYTES:
                output_limited = True
                _terminate(process)
            try:
                process.wait(timeout=1.0)
            except subprocess.TimeoutExpired:
                _terminate(process)
                process.wait(timeout=1.0)
            input_thread.join(timeout=0.5)
            duration_ms = round((time.monotonic() - started) * 1000)
            stdout_bytes = _read_limited(stdout_file, MAX_OUTPUT_BYTES).replace(b"\r\n", b"\n")
            stderr_budget = max(0, MAX_OUTPUT_BYTES - len(stdout_bytes))
            stderr_bytes = _read_limited(stderr_file, stderr_budget).replace(b"\r\n", b"\n")

        return {
            "success": process.returncode == 0 and not timed_out and not output_limited,
            "stdout": stdout_bytes.decode("utf-8", errors="replace"),
            "stderr": stderr_bytes.decode("utf-8", errors="replace"),
            "exit_code": process.returncode,
            "timed_out": timed_out,
            "output_limited": output_limited,
            "runtime_version": sys.version.split()[0],
            "duration_ms": duration_ms,
        }


def handle_request(request: Any) -> dict[str, Any]:
    if not isinstance(request, dict):
        return _response(None, success=False, error="each request must be a JSON object")
    request_id = request.get("id")
    action = request.get("action")
    try:
        if action == "handshake":
            return _response(
                request_id,
                success=True,
                action="handshake",
                runtime_version=sys.version.split()[0],
                implementation=sys.implementation.name,
                protocol=PROTOCOL_VERSION,
                runner_enabled=os.environ.get("CODE_REALM_ENABLE_UNSANDBOXED_DEV_RUNNER") == "1",
            )
        if action == "run_project":
            return _response(request_id, action=action, **run_project(request))
        if action == "shutdown":
            return _response(request_id, success=True, action=action, shutdown=True)
        raise RequestError("unsupported action")
    except RequestError as error:
        return _response(request_id, success=False, error=str(error))
    except Exception as error:
        return _response(request_id, success=False, error=f"worker error: {type(error).__name__}: {error}")


def main() -> int:
    for raw_line in sys.stdin.buffer:
        if len(raw_line) > MAX_REQUEST_BYTES:
            print(json.dumps(_response(None, success=False, error="request exceeds protocol size limit")), flush=True)
            continue
        try:
            request = json.loads(raw_line.decode("utf-8"))
        except (UnicodeDecodeError, json.JSONDecodeError):
            print(json.dumps(_response(None, success=False, error="invalid UTF-8 JSON request")), flush=True)
            continue
        result = handle_request(request)
        print(json.dumps(result, ensure_ascii=False, separators=(",", ":")), flush=True)
        if isinstance(request, dict) and request.get("action") == "shutdown":
            break
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
