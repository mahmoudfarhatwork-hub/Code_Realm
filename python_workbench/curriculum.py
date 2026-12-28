"""Schema validation for the bilingual, execution-oriented Python curriculum."""
from __future__ import annotations

import json
from pathlib import Path
from typing import Any


REQUIRED_LANGUAGES = ("ar", "en")
REQUIRED_LESSON_FIELDS = (
    "id", "order", "level", "title", "objective", "concepts",
    "example", "example_code", "exercise", "quiz",
)


class CurriculumError(ValueError):
    """Raised when curriculum content is incomplete or inconsistent."""


def load_course(path: str | Path) -> dict[str, Any]:
    course_path = Path(path)
    try:
        course = json.loads(course_path.read_text(encoding="utf-8"))
    except (OSError, UnicodeError, json.JSONDecodeError) as error:
        raise CurriculumError(f"cannot load curriculum {course_path}: {error}") from error
    validate_course(course)
    return course


def _translated(value: Any, where: str) -> None:
    if not isinstance(value, dict):
        raise CurriculumError(f"{where} must be an Arabic/English object")
    for language in REQUIRED_LANGUAGES:
        text = value.get(language)
        if not isinstance(text, str) or not text.strip():
            raise CurriculumError(f"{where}.{language} is missing or empty")


def validate_course(course: Any) -> None:
    if not isinstance(course, dict):
        raise CurriculumError("course must be a JSON object")
    if course.get("schema_version") != 1:
        raise CurriculumError("unsupported curriculum schema_version")
    if not isinstance(course.get("course_id"), str) or not course["course_id"].strip():
        raise CurriculumError("course_id is required")
    _translated(course.get("title"), "course.title")
    _translated(course.get("description"), "course.description")
    if course.get("languages") != list(REQUIRED_LANGUAGES):
        raise CurriculumError("languages must be exactly ['ar', 'en'] in canonical order")

    lessons = course.get("lessons")
    if not isinstance(lessons, list) or not lessons:
        raise CurriculumError("lessons must be a non-empty array")

    identifiers: set[str] = set()
    previous_order = 0
    for index, lesson in enumerate(lessons):
        location = f"lessons[{index}]"
        if not isinstance(lesson, dict):
            raise CurriculumError(f"{location} must be an object")
        missing = [field for field in REQUIRED_LESSON_FIELDS if field not in lesson]
        if missing:
            raise CurriculumError(f"{location} missing fields: {', '.join(missing)}")

        lesson_id = lesson["id"]
        if not isinstance(lesson_id, str) or not lesson_id.strip() or lesson_id in identifiers:
            raise CurriculumError(f"{location}.id must be unique non-empty text")
        identifiers.add(lesson_id)
        order = lesson["order"]
        if isinstance(order, bool) or not isinstance(order, int) or order != previous_order + 1:
            raise CurriculumError(f"{location}.order must be a contiguous integer sequence")
        previous_order = order
        if lesson.get("level") not in {"beginner", "intermediate", "advanced"}:
            raise CurriculumError(f"{location}.level is invalid")

        for field in ("title", "objective", "example"):
            _translated(lesson[field], f"{location}.{field}")
        if not isinstance(lesson["example_code"], str) or not lesson["example_code"].strip():
            raise CurriculumError(f"{location}.example_code is required")

        concepts = lesson["concepts"]
        if not isinstance(concepts, list) or not concepts:
            raise CurriculumError(f"{location}.concepts must contain at least one concept")
        for concept_index, concept in enumerate(concepts):
            if not isinstance(concept, dict):
                raise CurriculumError(f"{location}.concepts[{concept_index}] must be an object")
            _translated(concept.get("name"), f"{location}.concepts[{concept_index}].name")
            _translated(concept.get("explanation"), f"{location}.concepts[{concept_index}].explanation")

        exercise = lesson["exercise"]
        if not isinstance(exercise, dict):
            raise CurriculumError(f"{location}.exercise must be an object")
        _translated(exercise.get("instruction"), f"{location}.exercise.instruction")
        _translated(exercise.get("hint"), f"{location}.exercise.hint")
        if not isinstance(exercise.get("starter_code"), str):
            raise CurriculumError(f"{location}.exercise.starter_code must be text")
        if not isinstance(exercise.get("solution_code"), str) or not exercise["solution_code"].strip():
            raise CurriculumError(f"{location}.exercise.solution_code must contain executable Python")
        tests = exercise.get("tests")
        if not isinstance(tests, list) or not tests:
            raise CurriculumError(f"{location}.exercise.tests must be a non-empty array")
        for test_index, test in enumerate(tests):
            test_location = f"{location}.exercise.tests[{test_index}]"
            if not isinstance(test, dict) or not isinstance(test.get("name"), str) or not test["name"].strip():
                raise CurriculumError(f"{test_location}.name is required")
            if not isinstance(test.get("stdin"), str) or not isinstance(test.get("stdout"), str):
                raise CurriculumError(f"{test_location} must define text stdin and stdout")

        quizzes = lesson["quiz"]
        if not isinstance(quizzes, list) or not quizzes:
            raise CurriculumError(f"{location}.quiz must contain at least one question")
        for quiz_index, quiz in enumerate(quizzes):
            quiz_location = f"{location}.quiz[{quiz_index}]"
            if not isinstance(quiz, dict):
                raise CurriculumError(f"{quiz_location} must be an object")
            _translated(quiz.get("question"), f"{quiz_location}.question")
            options = quiz.get("options")
            if not isinstance(options, list) or len(options) < 2:
                raise CurriculumError(f"{quiz_location}.options must contain at least two options")
            for option_index, option in enumerate(options):
                _translated(option, f"{quiz_location}.options[{option_index}]")
            answer = quiz.get("answer")
            if isinstance(answer, bool) or not isinstance(answer, int) or not 0 <= answer < len(options):
                raise CurriculumError(f"{quiz_location}.answer is outside the options range")
            _translated(quiz.get("explanation"), f"{quiz_location}.explanation")
