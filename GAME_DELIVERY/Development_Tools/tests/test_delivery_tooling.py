from __future__ import annotations

import hashlib
import json
import shutil
import subprocess
import sys
import tempfile
import unittest
import wave
import zipfile
from pathlib import Path

TOOLS_ROOT = Path(__file__).resolve().parents[1]
DELIVERY_ROOT = TOOLS_ROOT.parent
REPO_ROOT = DELIVERY_ROOT.parent
ORIGINAL_ASSETS = DELIVERY_ROOT / "Original_Assets"


def run_command(command: list[str], *, cwd: Path | None = None) -> subprocess.CompletedProcess[str]:
    return subprocess.run(
        command,
        cwd=cwd,
        text=True,
        capture_output=True,
        check=False,
    )


class AssetAuditTests(unittest.TestCase):
    def setUp(self) -> None:
        self.temp = tempfile.TemporaryDirectory(prefix="code-realm-asset-audit-")
        self.temp_root = Path(self.temp.name)
        self.source = self.temp_root / "source"
        self.delivery = self.temp_root / "delivery"
        self.source.mkdir()
        (self.delivery / "Development_Tools").mkdir(parents=True)
        (self.delivery.parent / "assets").mkdir()
        shutil.copy2(TOOLS_ROOT / "audit_assets.py", self.delivery / "Development_Tools" / "audit_assets.py")
        for archive_name in (
            "player_character_v1_package.zip",
            "mentors.zip",
            "npcs_3d_v1.zip",
            "worlds_3d_v1.zip",
            "enemies_obstacles_3d_v1.zip",
        ):
            shutil.copy2(ORIGINAL_ASSETS / archive_name, self.source / archive_name)
        shutil.copy2(ORIGINAL_ASSETS / "player_character_v1.glb", self.source / "player_character_v1.glb")

    def tearDown(self) -> None:
        self.temp.cleanup()

    def run_audit(self) -> subprocess.CompletedProcess[str]:
        return run_command(
            [
                sys.executable,
                str(self.delivery / "Development_Tools" / "audit_assets.py"),
                "--source",
                str(self.source),
                "--delivery",
                str(self.delivery),
            ]
        )

    def test_all_committed_asset_archives_and_glb_models_are_valid(self) -> None:
        result = self.run_audit()
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)

        inventory_path = self.delivery / "Build_Reports" / "asset_inventory.json"
        inventory = json.loads(inventory_path.read_text(encoding="utf-8"))
        self.assertTrue(inventory["archives"])
        self.assertTrue(all(row["crc_test"] == "PASS" for row in inventory["archives"]))

        glbs = [row for row in inventory["models"] if row.get("format") == ".glb"]
        self.assertGreaterEqual(len(glbs), 90)
        self.assertTrue(all(row.get("glb_version") == 2 for row in glbs))
        self.assertFalse([row for row in glbs if row.get("parse_error")])

        unique_sources = {
            row["sha256"]
            for row in glbs
            if not row.get("preview_duplicate") and not row.get("duplicate_of")
        }
        self.assertEqual(len(unique_sources), 91, "the checked-in source set should contain 91 unique GLB models")

    def test_corrupt_optional_zip_is_a_hard_failure(self) -> None:
        corrupt_zip = self.source / "corrupt-extra.zip"
        payload = b"CRC integrity must be enforced"
        with zipfile.ZipFile(corrupt_zip, "w", compression=zipfile.ZIP_STORED) as archive:
            archive.writestr("payload.bin", payload)

        raw = bytearray(corrupt_zip.read_bytes())
        offset = raw.find(payload)
        self.assertGreaterEqual(offset, 0)
        raw[offset + 3] ^= 0x01
        corrupt_zip.write_bytes(raw)

        result = self.run_audit()
        self.assertNotEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertIn("Archive CRC check failed", result.stdout + result.stderr)


class DeliveryGitIndexTests(unittest.TestCase):
    def setUp(self) -> None:
        self.temp = tempfile.TemporaryDirectory(prefix="code-realm-delivery-fixture-")
        self.root = Path(self.temp.name) / "fixture"
        self.delivery = self.root / "GAME_DELIVERY"
        self.tools = self.delivery / "Development_Tools"
        self.limbo = self.root / "addons" / "limboai" / "bin"
        self.tools.mkdir(parents=True)
        self.limbo.mkdir(parents=True)

        for name in ("build_manifest.py", "verify_delivery.py", "package_delivery.py"):
            shutil.copy2(TOOLS_ROOT / name, self.tools / name)

        (self.delivery / "Documentation").mkdir()
        (self.delivery / "Documentation" / "fixture.md").write_text("fixture documentation\n", encoding="utf-8")
        (self.root / "scenes").mkdir()
        (self.root / "project.godot").write_text('[application]\nrun/main_scene="res://scenes/main.tscn"\n', encoding="utf-8")
        (self.root / "scenes" / "main.tscn").write_text('[gd_scene format=3]\n', encoding="utf-8")
        (self.limbo.parent / "version.txt").write_text("v1.9.0\n", encoding="utf-8")
        (self.limbo / "limboai.gdextension").write_text(
            '[configuration]\n'
            'entry_symbol = "limboai_init"\n'
            'compatibility_minimum = "4.8"\n\n'
            '[libraries]\n'
            'windows.debug.x86_64 = "res://addons/limboai/bin/liblimboai.windows.editor.x86_64.dll"\n'
            'windows.release.x86_64 = "res://addons/limboai/bin/liblimboai.windows.template_release.x86_64.dll"\n',
            encoding="utf-8",
        )
        (self.limbo / "liblimboai.windows.editor.x86_64.dll").write_bytes(b"editor-placeholder-for-index-fixture")
        (self.limbo / "liblimboai.windows.template_release.x86_64.dll").write_bytes(b"release-placeholder-for-index-fixture")

        self.git("init", "--object-format=sha1")
        self.git("config", "user.name", "Code Realm CI")
        self.git("config", "user.email", "code-realm-ci@example.invalid")
        self.git("add", "--all")

    def tearDown(self) -> None:
        self.temp.cleanup()

    def git(self, *args: str) -> subprocess.CompletedProcess[str]:
        result = run_command(["git", *args], cwd=self.root)
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        return result

    def python_script(self, name: str, *args: str) -> subprocess.CompletedProcess[str]:
        return run_command([sys.executable, str(self.tools / name), *args], cwd=self.root)

    def build_and_stage_manifest(self) -> None:
        result = self.python_script("build_manifest.py")
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.git("add", "GAME_DELIVERY/Build_Reports/delivery_manifest.csv")

    def test_manifest_verification_and_deterministic_package(self) -> None:
        self.build_and_stage_manifest()
        verification = self.python_script("verify_delivery.py")
        self.assertEqual(verification.returncode, 0, verification.stdout + verification.stderr)
        self.assertIn("DELIVERY_VERIFY=PASS", verification.stdout)

        first = self.root.parent / "first-delivery.zip"
        second = self.root.parent / "second-delivery.zip"
        package_one = self.python_script("package_delivery.py", "--output", str(first))
        package_two = self.python_script("package_delivery.py", "--output", str(second))
        self.assertEqual(package_one.returncode, 0, package_one.stdout + package_one.stderr)
        self.assertEqual(package_two.returncode, 0, package_two.stdout + package_two.stderr)
        self.assertEqual(hashlib.sha256(first.read_bytes()).digest(), hashlib.sha256(second.read_bytes()).digest())

        with zipfile.ZipFile(first) as archive:
            names = archive.namelist()
            self.assertIn("GAME_DELIVERY/Build_Reports/delivery_manifest.csv", names)
            self.assertIn("addons/limboai/bin/liblimboai.windows.template_release.x86_64.dll", names)
            self.assertIn("project.godot", names)
            self.assertIn("scenes/main.tscn", names)
            self.assertTrue(all(item.date_time == (1980, 1, 1, 0, 0, 0) for item in archive.infolist()))

    def test_verifier_rejects_worktree_drift_and_missing_native_runtime(self) -> None:
        self.build_and_stage_manifest()
        tracked_doc = self.delivery / "Documentation" / "fixture.md"
        original = tracked_doc.read_bytes()
        tracked_doc.write_bytes(b"working tree was changed after staging\n")
        drift = self.python_script("verify_delivery.py")
        self.assertNotEqual(drift.returncode, 0)
        self.assertIn("Working-tree file differs from staged Git content", drift.stdout + drift.stderr)
        tracked_doc.write_bytes(original)

        release_dll = self.limbo / "liblimboai.windows.template_release.x86_64.dll"
        relative_release_dll = "addons/limboai/bin/liblimboai.windows.template_release.x86_64.dll"
        self.git("rm", "--cached", relative_release_dll)
        self.build_and_stage_manifest()
        missing = self.python_script("verify_delivery.py")
        self.assertNotEqual(missing.returncode, 0)
        self.assertIn("Required Windows V1 runtime library is not staged in Git", missing.stdout + missing.stderr)

    def test_verifier_rejects_path_traversal_in_manifest(self) -> None:
        self.build_and_stage_manifest()
        manifest = self.delivery / "Build_Reports" / "delivery_manifest.csv"
        with manifest.open("a", encoding="utf-8", newline="") as destination:
            destination.write("../outside.txt,1," + ("0" * 64) + "\n")
        self.git("add", "GAME_DELIVERY/Build_Reports/delivery_manifest.csv")
        result = self.python_script("verify_delivery.py")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("Invalid manifest path", result.stdout + result.stderr)


class GeneratedAudioTests(unittest.TestCase):
    def test_audio_generator_produces_valid_deterministic_wav_layouts(self) -> None:
        with tempfile.TemporaryDirectory(prefix="code-realm-audio-") as temporary:
            root = Path(temporary)
            tools = root / "GAME_DELIVERY" / "Development_Tools"
            audio = root / "audio"
            tools.mkdir(parents=True)
            audio.mkdir(parents=True)
            script = tools / "generate_audio.py"
            shutil.copy2(TOOLS_ROOT / "generate_audio.py", script)

            result = run_command([sys.executable, str(script)])
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)

            expected = ("collect.wav", "success.wav", "error.wav", "travel.wav", "jump.wav", "world_theme.wav")
            self.assertEqual({path.name for path in audio.glob("*.wav")}, set(expected))
            for name in expected:
                with wave.open(str(audio / name), "rb") as source:
                    self.assertEqual(source.getnchannels(), 1, name)
                    self.assertEqual(source.getsampwidth(), 2, name)
                    self.assertEqual(source.getframerate(), 22050, name)
                    self.assertGreater(source.getnframes(), 0, name)
                    if name == "world_theme.wav":
                        self.assertEqual(source.getnframes(), 22050 * 12)


if __name__ == "__main__":
    unittest.main()
