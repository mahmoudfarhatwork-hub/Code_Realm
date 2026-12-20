from __future__ import annotations

import argparse
import json
import re
import unittest
from pathlib import Path


class SingleProjectContractTests(unittest.TestCase):
    repo_root: Path

    @classmethod
    def setUpClass(cls) -> None:
        cls.project_root = cls.repo_root

    @staticmethod
    def main_scene(project_text: str) -> str:
        match = re.search(r'(?m)^run/main_scene="(res://[^"]+)"$', project_text)
        if not match:
            raise AssertionError("project.godot has no valid run/main_scene entry")
        return match.group(1).removeprefix("res://")

    def test_repository_contains_exactly_one_godot_project(self) -> None:
        projects = [
            path for path in self.repo_root.rglob("project.godot")
            if ".godot" not in path.parts
        ]
        self.assertEqual(projects, [self.repo_root / "project.godot"])
        self.assertFalse((self.repo_root / "GAME_DELIVERY" / "Game_Project").exists())

    def test_single_project_entry_scene_autoload_and_renderer_resolve(self) -> None:
        project_path = self.repo_root / "project.godot"
        self.assertTrue(project_path.is_file())
        content = project_path.read_text(encoding="utf-8")
        self.assertIn('"4.8"', content)
        self.assertIn('renderer/rendering_method="gl_compatibility"', content)
        self.assertIn('renderer/rendering_method.mobile="gl_compatibility"', content)
        scene = self.main_scene(content)
        self.assertTrue((self.repo_root / scene).is_file(), scene)
        autoloads = re.findall(r'(?m)^[A-Za-z_][A-Za-z0-9_]*="\*res://([^"]+)"$', content)
        self.assertIn("systems/progress_store.gd", autoloads)
        for relative in autoloads:
            self.assertTrue((self.repo_root / relative).is_file(), relative)

    def test_full_game_runtime_systems_and_limboaI_are_in_the_single_project(self) -> None:
        required = [
            "scenes/main.tscn",
            "scripts/main_game.gd",
            "scripts/game_ui.gd",
            "scripts/player_controller.gd",
            "scripts/npc_navigation.gd",
            "scripts/enemy_ai.gd",
            "systems/game_catalog.gd",
            "systems/lesson_engine.gd",
            "systems/progress_store.gd",
            "systems/limbo_ai_factory.gd",
            "addons/limboai/bin/limboai.gdextension",
            "addons/limboai/version.txt",
            "export_presets.cfg",
        ]
        for relative in required:
            with self.subTest(relative=relative):
                self.assertTrue((self.repo_root / relative).is_file(), relative)
        version = (self.repo_root / "addons/limboai/version.txt").read_text(encoding="utf-8").strip()
        self.assertEqual(version, "v1.9.0")

    def test_python_foundation_path_is_bilingual_and_connected(self) -> None:
        lessons = {}
        for lesson_id in ("lesson_01", "lesson_02", "lesson_03"):
            path = self.repo_root / "data" / "lessons" / f"{lesson_id}.json"
            item = json.loads(path.read_text(encoding="utf-8"))
            self.assertEqual(item["id"], lesson_id)
            self.assertEqual(set(item["translations"]), {"ar", "en"})
            lessons[lesson_id] = item
        self.assertEqual(lessons["lesson_01"]["requires"], [])
        self.assertEqual(lessons["lesson_02"]["requires"], ["lesson_01"])
        self.assertEqual(lessons["lesson_03"]["requires"], ["lesson_02"])
        self.assertTrue((self.repo_root / "scripts/python_lab.gd").is_file())
        self.assertTrue((self.repo_root / "scripts/lesson_validator.gd").is_file())
        self.assertTrue((self.repo_root / "scripts/lesson_catalog.gd").is_file())
        ui = (self.repo_root / "scripts/game_ui.gd").read_text(encoding="utf-8")
        main = (self.repo_root / "scripts/main_game.gd").read_text(encoding="utf-8")
        progress = (self.repo_root / "systems/progress_store.gd").read_text(encoding="utf-8")
        self.assertIn("python_lab_requested", ui)
        self.assertIn("PythonLabScript", main)
        self.assertIn("complete_python_lesson", progress)
        self.assertIn("completed_python_lessons", progress)

    def test_both_ui_languages_and_realm_asset_inventory_are_present(self) -> None:
        ar = json.loads((self.repo_root / "localization/ui_ar.json").read_text(encoding="utf-8"))
        en = json.loads((self.repo_root / "localization/ui_en.json").read_text(encoding="utf-8"))
        self.assertEqual(set(ar), set(en), "Arabic and English UI keys must match")
        inventory_path = self.repo_root / "GAME_DELIVERY/Build_Reports/asset_inventory.json"
        inventory = json.loads(inventory_path.read_text(encoding="utf-8"))
        self.assertTrue(inventory["archives"])
        self.assertTrue(all(row.get("crc_test") == "PASS" for row in inventory["archives"]))
        glbs = [row for row in inventory["models"] if row.get("format") == ".glb"]
        unique_hashes = {
            row["sha256"] for row in glbs
            if not row.get("preview_duplicate") and not row.get("duplicate_of")
        }
        self.assertEqual(len(unique_hashes), 91)

    def test_windows_pipeline_and_unified_test_entry_are_root_project_aware(self) -> None:
        for relative in [
            "tests/test_runner.gd",
            "tests/test_project_structure.py",
            ".github/workflows/repository-integration.yml",
            "GAME_DELIVERY/Development_Tools/build_windows_v1.ps1",
            "GAME_DELIVERY/Development_Tools/run_v1_windows_checks.ps1",
            "GAME_DELIVERY/Development_Tools/prepare_limboai_windows.ps1",
            "GAME_DELIVERY/Packaging/CodeRealm.nsi",
        ]:
            self.assertTrue((self.repo_root / relative).is_file(), relative)
        build = (self.repo_root / "GAME_DELIVERY/Development_Tools/build_windows_v1.ps1").read_text(encoding="utf-8")
        checks = (self.repo_root / "GAME_DELIVERY/Development_Tools/run_v1_windows_checks.ps1").read_text(encoding="utf-8")
        self.assertIn("$ProjectRoot = $WorkspaceRoot", build)
        self.assertIn('Join-Path $DeliveryRoot ".."', checks)

    def test_windows_test_summary_separates_exit_code_from_test_counts(self) -> None:
        checks = (
            self.repo_root / "GAME_DELIVERY/Development_Tools/run_v1_windows_checks.ps1"
        ).read_text(encoding="utf-8")
        self.assertIn("test_exit=$TestExit", checks)
        self.assertIn("passed=$Passed", checks)
        self.assertIn("failed=$Failed", checks)
        self.assertNotRegex(checks, r"V1_WINDOWS_RESULT[^\\n]*\\| tests=\\$TestExit")

    def test_release_scope_documents_remain_clear(self) -> None:
        plan = (self.repo_root / "GAME_DELIVERY/Documentation/PLATFORM_RELEASE_PLAN.md").read_text(encoding="utf-8")
        status = (self.repo_root / "GAME_DELIVERY/Documentation/STATUS.md").read_text(encoding="utf-8")
        self.assertIn("V1", plan)
        self.assertIn("Windows", plan)
        self.assertIn("V2", plan)
        self.assertIn("Android", plan)
        self.assertRegex(status, r"(?m)^- \*\*V1:\*\*.*Windows")
        self.assertRegex(status, r"(?m)^- \*\*V2:\*\*.*Android")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--main-root", type=Path, required=True)
    parser.add_argument("--delivery-root", type=Path, required=True)
    args = parser.parse_args()
    SingleProjectContractTests.repo_root = args.main_root.resolve()
    if args.delivery_root.resolve() != args.main_root.resolve():
        raise SystemExit("The single-project integration requires both contract roots to be identical.")
    unittest.main(argv=["repository_contracts.py"], verbosity=2)
