# Code Realm Python Workbench prototype

This package contains a development-only CPython worker proof and a bilingual, execution-oriented Python fundamentals course.

## Local tests

From the repository root:

```bash
python -m unittest tests.test_python_workbench_worker tests.test_python_curriculum -v
```

The execution tests use the current `sys.executable`; they do not download or install Python.

## Protocol

Start the worker with `python python_workbench/worker.py`. Send one JSON object per line. The `handshake` action works without enabling execution. For local prototype tests only, set `CODE_REALM_ENABLE_UNSANDBOXED_DEV_RUNNER=1` and send a `run_project` request.

## Security warning

The worker is **not a sandbox** and executes with the permissions of the account running it. Never enable its development flag for untrusted code. It is not connected to the game UI and must not be packaged for players. Production use is blocked on Windows AppContainer and Job Object acceptance gates documented in `docs/technical/PYTHON_WORKBENCH_P0.md`.
