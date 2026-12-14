import json
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class ProjectStructureTests(unittest.TestCase):
    def test_main_scene_and_autoload_exist(self):
        project = (ROOT / "project.godot").read_text(encoding="utf-8")
        self.assertIn('run/main_scene="res://scenes/main_menu.tscn"', project)
        self.assertIn('GameManager="*res://scripts/game_manager.gd"', project)
        for resource_path in re.findall(r'res://([^"\\s]+)', project):
            self.assertTrue((ROOT / resource_path).is_file(), resource_path)
        self.assertTrue((ROOT / "scenes/main_menu.tscn").is_file())
        self.assertTrue((ROOT / "scripts/game_manager.gd").is_file())

    def test_all_scene_resource_paths_resolve(self):
        for scene in (ROOT / "scenes").glob("*.tscn"):
            source = scene.read_text(encoding="utf-8")
            for path in re.findall(r'path="res://([^"]+)"', source):
                self.assertTrue((ROOT / path).is_file(), f"Missing resource {path} referenced by {scene.name}")

    def test_lesson_schema_and_reward(self):
        lesson = json.loads((ROOT / "data/lessons/lesson_01.json").read_text(encoding="utf-8"))
        required = {"id", "schema_version", "title", "content", "initial_code", "expected_output", "hint", "xp_reward"}
        self.assertTrue(required.issubset(lesson))
        self.assertEqual(lesson["id"], "lesson_01")
        self.assertGreaterEqual(lesson["xp_reward"], 0)
        self.assertEqual(lesson["expected_output"], "مرحباً بالعالم!")
        self.assertIn("لا يتم تشغيل Python فعلياً", lesson["content"])

    def test_required_scenes_and_scripts_are_present(self):
        expected = [
            "scenes/main.tscn", "scenes/main_menu.tscn", "scenes/player.tscn",
            "scenes/npc.tscn", "scenes/hud.tscn", "scenes/lesson_ui.tscn",
            "scripts/game_manager.gd", "scripts/main_menu.gd", "scripts/player.gd",
            "scripts/npc.gd", "scripts/hud.gd", "scripts/lesson_manager.gd",
        ]
        for relative_path in expected:
            self.assertTrue((ROOT / relative_path).is_file(), relative_path)

    def test_all_subresource_references_are_declared(self):
        for scene in (ROOT / "scenes").glob("*.tscn"):
            source = scene.read_text(encoding="utf-8")
            declared = set(re.findall(r'^\\[sub_resource [^\\]]+ id="([^"]+)"\\]$', source, re.MULTILINE))
            referenced = set(re.findall(r'SubResource\\("([^"]+)"\\)', source))
            self.assertLessEqual(referenced, declared, f"Undefined subresources in {scene.name}")

    def test_npc_signal_connections_match_script_methods(self):
        scene = (ROOT / "scenes/npc.tscn").read_text(encoding="utf-8")
        script = (ROOT / "scripts/npc.gd").read_text(encoding="utf-8")
        connected_methods = re.findall(r'\\[connection signal="[^"]+" from="[^"]+" to="\\." method="([^"]+)"\\]', scene)
        declared_methods = set(re.findall(r'^func ([A-Za-z_][A-Za-z0-9_]*)\\(', script, re.MULTILINE))
        self.assertTrue(connected_methods, "NPC scene should connect its dialogue buttons")
        for method in connected_methods:
            self.assertIn(method, declared_methods, f"Missing NPC callback: {method}")


if __name__ == "__main__":
    unittest.main()
