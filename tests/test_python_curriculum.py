from __future__ import annotations

import json
import os
import pathlib
import subprocess
import sys
import unittest

from python_workbench.curriculum import CurriculumError, load_course, validate_course

PROJECT_ROOT = pathlib.Path(__file__).resolve().parents[1]
COURSE_PATH = PROJECT_ROOT / "data" / "curriculum" / "python_fundamentals.json"
WORKER_PATH = PROJECT_ROOT / "python_workbench" / "worker.py"


class PythonCurriculumTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.course = load_course(COURSE_PATH)

    def test_course_contains_bilingual_ordered_lessons(self) -> None:
        lessons = self.course["lessons"]
        self.assertEqual(len(lessons), 12)
        self.assertEqual([lesson["order"] for lesson in lessons], list(range(1, 13)))
        self.assertEqual(len({lesson["id"] for lesson in lessons}), 12)
        for lesson in lessons:
            self.assertIn("ar", lesson["title"])
            self.assertIn("en", lesson["title"])
            self.assertGreaterEqual(len(lesson["concepts"]), 2)
            self.assertGreaterEqual(len(lesson["exercise"]["tests"]), 1)
            self.assertTrue(lesson["example_code"].strip())

    def test_each_exercise_has_real_io_fixtures_and_quiz(self) -> None:
        for lesson in self.course["lessons"]:
            exercise = lesson["exercise"]
            self.assertIsInstance(exercise["starter_code"], str)
            self.assertTrue(exercise["solution_code"].strip())
            for fixture in exercise["tests"]:
                self.assertIsInstance(fixture["stdin"], str)
                self.assertIsInstance(fixture["stdout"], str)
            self.assertGreaterEqual(len(lesson["quiz"]), 1)

    def test_every_lesson_solution_passes_every_real_cpython_fixture(self) -> None:
        env = os.environ.copy()
        env["CODE_REALM_ENABLE_UNSANDBOXED_DEV_RUNNER"] = "1"
        env.pop("CODE_REALM_PYTHON", None)
        for lesson in self.course["lessons"]:
            for fixture in lesson["exercise"]["tests"]:
                with self.subTest(lesson=lesson["id"], fixture=fixture["name"]):
                    request = {
                        "id": f"{lesson['id']}:{fixture['name']}",
                        "action": "run_project",
                        "files": {"main.py": lesson["exercise"]["solution_code"]},
                        "stdin": fixture["stdin"],
                        "timeout_seconds": 2,
                    }
                    completed = subprocess.run(
                        [sys.executable, str(WORKER_PATH)],
                        input=json.dumps(request, ensure_ascii=False) + "\n",
                        text=True,
                        capture_output=True,
                        cwd=PROJECT_ROOT,
                        env=env,
                        timeout=8,
                        check=False,
                    )
                    self.assertEqual(completed.returncode, 0, completed.stderr)
                    result = json.loads(completed.stdout.strip())
                    self.assertTrue(result["success"], result)
                    self.assertEqual(result["stdout"], fixture["stdout"])
                    self.assertEqual(result["stderr"], "")

    def test_duplicate_lesson_ids_are_rejected(self) -> None:
        broken = dict(self.course)
        broken["lessons"] = list(self.course["lessons"])
        broken["lessons"][1] = dict(broken["lessons"][1])
        broken["lessons"][1]["id"] = broken["lessons"][0]["id"]
        with self.assertRaisesRegex(CurriculumError, "unique"):
            validate_course(broken)

    def test_missing_translation_is_rejected(self) -> None:
        broken = dict(self.course)
        broken["lessons"] = list(self.course["lessons"])
        broken["lessons"][0] = dict(broken["lessons"][0])
        broken["lessons"][0]["title"] = {"ar": "عنوان فقط"}
        with self.assertRaisesRegex(CurriculumError, "title.en"):
            validate_course(broken)

    def test_invalid_quiz_answer_is_rejected(self) -> None:
        broken = dict(self.course)
        broken["lessons"] = list(self.course["lessons"])
        broken["lessons"][0] = dict(broken["lessons"][0])
        broken["lessons"][0]["quiz"] = [dict(broken["lessons"][0]["quiz"][0])]
        broken["lessons"][0]["quiz"][0]["answer"] = 99
        with self.assertRaisesRegex(CurriculumError, "outside"):
            validate_course(broken)


if __name__ == "__main__":
    unittest.main(verbosity=2)
