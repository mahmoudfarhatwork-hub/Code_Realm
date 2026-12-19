from __future__ import annotations

import json
import re
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
SPIKE_ROOT = ROOT / "spikes" / "ide_host"


class IdeHostSpikeTests(unittest.TestCase):
    def test_spike_is_outside_the_production_godot_resource_tree(self) -> None:
        self.assertTrue((ROOT / "spikes" / ".gdignore").is_file())
        self.assertFalse((SPIKE_ROOT / "project.godot").exists())
        self.assertTrue((SPIKE_ROOT / "template" / "project.godot.template").is_file())

    def test_launcher_pins_and_verifies_the_wry_release(self) -> None:
        launcher = (SPIKE_ROOT / "launch_spike.ps1").read_text(encoding="utf-8")
        self.assertIn('$WryVersion = "v1.0.2"', launcher)
        self.assertIn(
            "706b407aca47df0626df26997a3e825a49c91985a199cead3d0b75d35fca783c",
            launcher,
        )
        self.assertIn("Get-FileHash", launcher)
        self.assertIn(r"$GodotVersionPattern = '^4\.8\.stable(?:\.|$)'", launcher)
        self.assertIn("godot_wry.dll", launcher)
        self.assertIn("Invoke-WebRequest", launcher)

    def test_bridge_is_bidirectional_and_uses_an_allowlist(self) -> None:
        host = (SPIKE_ROOT / "template" / "main.gd").read_text(encoding="utf-8")
        page = (SPIKE_ROOT / "template" / "ui" / "index.html").read_text(encoding="utf-8")
        self.assertIn('"ipc_message"', host)
        self.assertIn('"page_load_finished"', host)
        self.assertIn('"post_message"', host)
        self.assertIn('"spike.ping"', host)
        self.assertIn('"spike.request_info"', host)
        self.assertIn("window.ipc.postMessage", page)
        self.assertIn('document.addEventListener("message"', page)

    def test_local_page_does_not_load_remote_code_or_assets(self) -> None:
        page = (SPIKE_ROOT / "template" / "ui" / "index.html").read_text(encoding="utf-8")
        self.assertIsNone(re.search(r"<script[^>]+src\s*=", page, re.IGNORECASE))
        self.assertIsNone(re.search(r"<link[^>]+href\s*=\s*['\"]https?://", page, re.IGNORECASE))
        self.assertNotIn("fetch(", page)
        self.assertIn('id="ping"', page)
        self.assertIn('id="info"', page)

    def test_spike_documentation_disclaims_runtime_and_theia_completeness(self) -> None:
        readme = (SPIKE_ROOT / "README.md").read_text(encoding="utf-8")
        self.assertIn("not yet the IDE", readme)
        self.assertIn("static local HTML", readme)
        self.assertIn("does not run learner code", readme)

    def test_theia_manifest_is_pinned_minimal_and_disables_untrusted_tools(self) -> None:
        manifest = json.loads(
            (SPIKE_ROOT / "theia" / "package.json").read_text(encoding="utf-8")
        )
        self.assertEqual(manifest["theia"]["target"], "browser")
        self.assertEqual(manifest["engines"]["node"], ">=24")
        dependencies = manifest["dependencies"]
        self.assertTrue(dependencies)
        self.assertTrue(all(version == "1.78.0" for version in dependencies.values()))
        self.assertEqual(manifest["devDependencies"]["@theia/cli"], "1.78.0")
        npmrc = (SPIKE_ROOT / "theia" / ".npmrc").read_text(encoding="utf-8")
        self.assertIn("engine-strict=true", npmrc)
        self.assertIn("save-exact=true", npmrc)
        self.assertTrue(
            manifest["theia"]["frontend"]["config"]["preferences"][
                "security.workspace.trust.enabled"
            ]
        )
        excluded = {
            "@theia/terminal",
            "@theia/task",
            "@theia/debug",
            "@theia/plugin-ext-vscode",
            "@theia/vsx-registry",
        }
        self.assertFalse(excluded & (set(dependencies) | set(manifest["devDependencies"])))

    def test_theia_spike_is_loopback_only_and_not_claimed_as_built(self) -> None:
        readme = (SPIKE_ROOT / "theia" / "README.md").read_text(encoding="utf-8")
        self.assertIn("--hostname 127.0.0.1", readme)
        self.assertIn("No lockfile has been generated yet", readme)
        self.assertIn("not installed, built, or integrated yet", readme)


if __name__ == "__main__":
    unittest.main()
