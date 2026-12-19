from __future__ import annotations

import json
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class UnifiedGameStructureTests(unittest.TestCase):
    def test_repository_has_exactly_one_godot_project(self):
        projects = [
            path for path in ROOT.rglob("project.godot")
            if ".godot" not in path.parts
        ]
        self.assertEqual(projects, [ROOT / "project.godot"])
        self.assertFalse((ROOT / "GAME_DELIVERY" / "Game_Project").exists())

    def test_root_project_uses_the_3d_game_entry_scene_and_shared_save(self):
        project = (ROOT / "project.godot").read_text(encoding="utf-8")
        self.assertIn('run/main_scene="res://scenes/main.tscn"', project)
        self.assertIn('ProgressStore="*res://systems/progress_store.gd"', project)
        self.assertIn('"4.8"', project)
        self.assertIn('renderer/rendering_method="gl_compatibility"', project)
        self.assertTrue((ROOT / "scenes/main.tscn").is_file())
        self.assertTrue((ROOT / "scripts/main_game.gd").is_file())
        self.assertTrue((ROOT / "systems/progress_store.gd").is_file())

    def test_all_runtime_resource_paths_resolve(self):
        project = (ROOT / "project.godot").read_text(encoding="utf-8")
        paths = re.findall(r'res://([^"\s]+)', project)
        for relative in paths:
            self.assertTrue((ROOT / relative).is_file(), relative)
        for directory in ("scenes", "scripts", "systems", "localization", "assets/models"):
            self.assertTrue((ROOT / directory).is_dir(), directory)

    def test_python_foundations_lessons_are_bilingual_and_ordered(self):
        lessons = {}
        for lesson_id in ("lesson_01", "lesson_02", "lesson_03"):
            path = ROOT / "data" / "lessons" / f"{lesson_id}.json"
            lesson = json.loads(path.read_text(encoding="utf-8"))
            self.assertEqual(lesson["id"], lesson_id)
            self.assertEqual(set(lesson["translations"]), {"ar", "en"})
            self.assertIn("exercise_type", lesson)
            self.assertIn("initial_code", lesson)
            self.assertIn("expected_output", lesson)
            lessons[lesson_id] = lesson
        self.assertEqual(lessons["lesson_01"]["requires"], [])
        self.assertEqual(lessons["lesson_02"]["requires"], ["lesson_01"])
        self.assertEqual(lessons["lesson_03"]["requires"], ["lesson_02"])
        self.assertTrue((ROOT / "scripts/python_lab.gd").is_file())
        self.assertTrue((ROOT / "scripts/lesson_validator.gd").is_file())
        self.assertTrue((ROOT / "scripts/lesson_catalog.gd").is_file())

    def test_shared_python_lesson_progress_is_in_the_game_save(self):
        store = (ROOT / "systems/progress_store.gd").read_text(encoding="utf-8")
        self.assertIn("completed_python_lessons", store)
        self.assertIn("func complete_python_lesson", store)
        lab = (ROOT / "scripts/python_lab.gd").read_text(encoding="utf-8")
        self.assertIn("LessonValidator.evaluate", lab)
        self.assertIn("ProgressStore.complete_python_lesson", lab)
        self.assertIn("restricted checker", lab)

    def test_brand_assets_and_gameplay_assets_are_preserved(self):
        self.assertTrue((ROOT / "assets/branding/code_realm_logo.svg").is_file())
        self.assertTrue((ROOT / "assets/backgrounds/academy_home.svg").is_file())
        self.assertTrue((ROOT / "addons/limboai/bin/limboai.gdextension").is_file())
        self.assertTrue((ROOT / "export_presets.cfg").is_file())
        inventory = json.loads((ROOT / "GAME_DELIVERY/Build_Reports/asset_inventory.json").read_text(encoding="utf-8"))
        glbs = [row for row in inventory["models"] if row.get("format") == ".glb"]
        unique = {row["sha256"] for row in glbs if not row.get("preview_duplicate") and not row.get("duplicate_of")}
        self.assertEqual(len(unique), 91)

    def test_unified_tests_and_windows_delivery_pipeline_exist(self):
        self.assertTrue((ROOT / "tests/test_runner.gd").is_file())
        self.assertTrue((ROOT / "tests/test_project_structure.py").is_file())
        self.assertTrue((ROOT / ".github/workflows/repository-integration.yml").is_file())
        self.assertTrue((ROOT / "GAME_DELIVERY/Development_Tools/build_windows_v1.ps1").is_file())
        self.assertTrue((ROOT / "GAME_DELIVERY/Development_Tools/prepare_limboai_windows.ps1").is_file())


if __name__ == "__main__":
    unittest.main()
