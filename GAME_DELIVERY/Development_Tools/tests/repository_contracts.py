from __future__ import annotations

import argparse
import json
import re
import unittest
from pathlib import Path


class RepositoryContractTests(unittest.TestCase):
    main_root: Path
    delivery_root: Path

    @classmethod
    def setUpClass(cls) -> None:
        cls.game_root = cls.delivery_root / "GAME_DELIVERY" / "Game_Project"

    @staticmethod
    def project_main_scene(project_text: str) -> str:
        match = re.search(r'(?m)^run/main_scene="(res://[^"]+)"$', project_text)
        if not match:
            raise AssertionError("project.godot has no valid run/main_scene entry")
        return match.group(1).removeprefix("res://")

    def test_two_project_roots_are_explicit_and_not_mixed(self) -> None:
        self.assertTrue((self.main_root / "project.godot").is_file())
        self.assertFalse((self.main_root / "GAME_DELIVERY" / "Game_Project" / "project.godot").exists())
        self.assertFalse((self.delivery_root / "project.godot").exists())
        self.assertTrue((self.game_root / "project.godot").is_file())

    def test_both_projects_target_the_same_godot_major_minor_and_renderer(self) -> None:
        for project in (self.main_root / "project.godot", self.game_root / "project.godot"):
            with self.subTest(project=str(project)):
                content = project.read_text(encoding="utf-8")
                self.assertIn('"4.8"', content)
                self.assertIn('renderer/rendering_method="gl_compatibility"', content)
                self.assertIn('renderer/rendering_method.mobile="gl_compatibility"', content)

    def test_each_project_entry_scene_and_autoload_resolve(self) -> None:
        main_project = (self.main_root / "project.godot").read_text(encoding="utf-8")
        delivery_project = (self.game_root / "project.godot").read_text(encoding="utf-8")
        main_scene = self.project_main_scene(main_project)
        delivery_scene = self.project_main_scene(delivery_project)
        self.assertTrue((self.main_root / main_scene).is_file(), main_scene)
        self.assertTrue((self.game_root / delivery_scene).is_file(), delivery_scene)

        main_autoloads = re.findall(r'(?m)^[A-Za-z_][A-Za-z0-9_]*="\*res://([^"]+)"$', main_project)
        delivery_autoloads = re.findall(r'(?m)^[A-Za-z_][A-Za-z0-9_]*="\*res://([^"]+)"$', delivery_project)
        self.assertTrue(main_autoloads)
        self.assertTrue(delivery_autoloads)
        for relative in main_autoloads:
            self.assertTrue((self.main_root / relative).is_file(), relative)
        for relative in delivery_autoloads:
            self.assertTrue((self.game_root / relative).is_file(), relative)

    def test_both_projects_have_arabic_and_english_paths(self) -> None:
        main_localization = (self.main_root / "scripts" / "localization.gd").read_text(encoding="utf-8")
        self.assertIn('"ar"', main_localization)
        self.assertIn('"en"', main_localization)

        locale_dir = self.game_root / "localization"
        ar_path = locale_dir / "ui_ar.json"
        en_path = locale_dir / "ui_en.json"
        self.assertTrue(ar_path.is_file())
        self.assertTrue(en_path.is_file())
        ar = json.loads(ar_path.read_text(encoding="utf-8"))
        en = json.loads(en_path.read_text(encoding="utf-8"))
        self.assertEqual(set(ar), set(en), "Arabic and English UI key sets must match")

    def test_release_scope_documents_do_not_conflict(self) -> None:
        plan = (self.delivery_root / "GAME_DELIVERY" / "Documentation" / "PLATFORM_RELEASE_PLAN.md").read_text(encoding="utf-8")
        status = (self.delivery_root / "GAME_DELIVERY" / "Documentation" / "STATUS.md").read_text(encoding="utf-8")
        self.assertIn("V1", plan)
        self.assertIn("Windows", plan)
        self.assertIn("V2", plan)
        self.assertIn("Android", plan)
        self.assertRegex(status, r"(?m)^- \\*\\*V1:\\*\\*.*Windows")
        self.assertRegex(status, r"(?m)^- \\*\\*V2:\\*\\*.*Android")

    def test_asset_inventory_is_crc_clean_and_has_91_unique_glb_sources(self) -> None:
        inventory_path = self.delivery_root / "GAME_DELIVERY" / "Build_Reports" / "asset_inventory.json"
        self.assertTrue(inventory_path.is_file())
        inventory = json.loads(inventory_path.read_text(encoding="utf-8"))
        self.assertTrue(inventory["archives"])
        self.assertTrue(all(row.get("crc_test") == "PASS" for row in inventory["archives"]))
        glbs = [row for row in inventory["models"] if row.get("format") == ".glb"]
        unique_hashes = {
            row["sha256"]
            for row in glbs
            if not row.get("preview_duplicate") and not row.get("duplicate_of")
        }
        self.assertEqual(len(unique_hashes), 91)

    def test_each_project_has_its_own_engine_tests_and_ci_entry(self) -> None:
        self.assertTrue((self.main_root / "tests" / "test_project_structure.py").is_file())
        self.assertTrue((self.main_root / "tests" / "run_godot_tests.gd").is_file())
        self.assertTrue((self.main_root / ".github" / "workflows" / "godot-ci.yml").is_file())
        self.assertTrue((self.game_root / "tests" / "test_runner.gd").is_file())
        self.assertTrue((self.delivery_root / ".github" / "workflows" / "v1-windows-pipeline.yml").is_file())
        self.assertTrue((self.delivery_root / ".github" / "workflows" / "repository-integration.yml").is_file())


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--main-root", type=Path, required=True)
    parser.add_argument("--delivery-root", type=Path, required=True)
    args = parser.parse_args()
    RepositoryContractTests.main_root = args.main_root.resolve()
    RepositoryContractTests.delivery_root = args.delivery_root.resolve()
    unittest.main(argv=["repository_contracts.py"], verbosity=2)
