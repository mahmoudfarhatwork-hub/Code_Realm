import json
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class ProjectStructureTests(unittest.TestCase):
    def test_project_entry_and_autoload_resolve(self):
        project = (ROOT / "project.godot").read_text(encoding="utf-8")
        self.assertIn('run/main_scene="res://scenes/main_menu.tscn"', project)
        self.assertIn('GameManager="*res://scripts/game_manager.gd"', project)
        self.assertIn("pause={", project)
        for resource_path in re.findall(r'res://([^"\s]+)', project):
            self.assertTrue((ROOT / resource_path).is_file(), resource_path)

    def test_all_scene_resource_paths_resolve(self):
        for scene in (ROOT / "scenes").glob("*.tscn"):
            source = scene.read_text(encoding="utf-8")
            for path in re.findall(r'path="res://([^"]+)"', source):
                self.assertTrue((ROOT / path).is_file(), f"Missing {path} in {scene.name}")

    def test_script_preloads_and_literal_resources_resolve(self):
        for script in (ROOT / "scripts").glob("*.gd"):
            source = script.read_text(encoding="utf-8")
            for path in re.findall(r'res://([^"\s)]+)', source):
                self.assertTrue((ROOT / path).is_file(), f"Missing {path} in {script.name}")

    def test_lesson_schema_reward_and_bilingual_copy(self):
        lesson = json.loads((ROOT / "data/lessons/lesson_01.json").read_text(encoding="utf-8"))
        required = {"id", "schema_version", "title", "content", "initial_code", "expected_output", "hint", "xp_reward"}
        self.assertTrue(required.issubset(lesson))
        self.assertEqual(lesson["id"], "lesson_01")
        self.assertEqual(lesson["schema_version"], 1)
        self.assertGreaterEqual(lesson["xp_reward"], 0)
        self.assertEqual(lesson["expected_output"], "مرحباً بالعالم!")
        self.assertIn("لا يتم تشغيل Python فعلياً", lesson["content"])
        self.assertIn("en", lesson["translations"])
        self.assertIn("Hello, World", lesson["translations"]["en"]["title"])

    def test_gameplay_services_are_separated(self):
        required = [
            "scripts/progression_rules.gd", "scripts/lesson_validator.gd",
            "scripts/save_manager.gd", "scripts/lesson_catalog.gd",
            "scripts/localization.gd", "scripts/ui_theme.gd",
            "scripts/game_manager.gd", "scripts/main.gd",
        ]
        for relative_path in required:
            self.assertTrue((ROOT / relative_path).is_file(), relative_path)

    def test_v1_art_assets_exist_and_are_used(self):
        self.assertTrue((ROOT / "assets/branding/code_realm_logo.svg").is_file())
        self.assertTrue((ROOT / "assets/backgrounds/academy_home.svg").is_file())
        menu = (ROOT / "scripts/main_menu.gd").read_text(encoding="utf-8")
        self.assertIn("code_realm_logo.svg", menu)
        self.assertIn("academy_home.svg", menu)

    def test_world_uses_spawn_marker_and_procedural_starter_area(self):
        scene = (ROOT / "scenes/main.tscn").read_text(encoding="utf-8")
        self.assertIn('path="res://scripts/world_builder.gd"', scene)
        self.assertIn('path="res://scripts/main.gd"', scene)
        world = (ROOT / "scripts/world_builder.gd").read_text(encoding="utf-8")
        self.assertIn('marker.name = "SpawnPoint"', world)
        self.assertIn("_add_portal()", world)

    def test_bilingual_dark_light_preferences_are_supported(self):
        locale = (ROOT / "scripts/localization.gd").read_text(encoding="utf-8")
        theme = (ROOT / "scripts/ui_theme.gd").read_text(encoding="utf-8")
        manager = (ROOT / "scripts/game_manager.gd").read_text(encoding="utf-8")
        self.assertIn('"ar"', locale)
        self.assertIn('"en"', locale)
        self.assertIn('if mode == "light"', theme)
        self.assertIn('"mouse_sensitivity"', manager)
        self.assertIn('"language"', manager)
        self.assertIn('"theme"', manager)

    def test_lesson_checker_never_executes_source(self):
        validator = (ROOT / "scripts/lesson_validator.gd").read_text(encoding="utf-8")
        self.assertIn("evaluate_single_print", validator)
        self.assertNotIn("OS.execute", validator)
        self.assertNotIn("OS.create_process", validator)
        self.assertNotIn("eval(", validator)

    def test_godot_test_runner_and_ci_exist(self):
        self.assertTrue((ROOT / "tests/run_godot_tests.gd").is_file())
        self.assertTrue((ROOT / ".github/workflows/godot-ci.yml").is_file())

    def test_all_subresource_references_are_declared(self):
        for scene in (ROOT / "scenes").glob("*.tscn"):
            source = scene.read_text(encoding="utf-8")
            declared = set(re.findall(r'^\[sub_resource [^\]]+ id="([^"]+)"\]$', source, re.MULTILINE))
            referenced = set(re.findall(r'SubResource\("([^"]+)"\)', source))
            self.assertLessEqual(referenced, declared, f"Undefined subresources in {scene.name}")

    def test_npc_scene_callbacks_exist(self):
        scene = (ROOT / "scenes/npc.tscn").read_text(encoding="utf-8")
        script = (ROOT / "scripts/npc.gd").read_text(encoding="utf-8")
        methods = re.findall(r'\[connection signal="[^"]+" from="[^"]+" to="\." method="([^"]+)"\]', scene)
        declared = set(re.findall(r'^func ([A-Za-z_][A-Za-z0-9_]*)\(', script, re.MULTILINE))
        self.assertTrue(methods)
        for method in methods:
            self.assertIn(method, declared, f"Missing NPC callback: {method}")


if __name__ == "__main__":
    unittest.main()
