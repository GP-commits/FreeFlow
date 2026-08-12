from importlib.machinery import SourceFileLoader
from types import ModuleType
import unittest
from pathlib import Path


SCRIPT = Path(__file__).parents[1] / "bin" / "freeflow-cleanup"
module = ModuleType("freeflow_cleanup")
SourceFileLoader("freeflow_cleanup", str(SCRIPT)).exec_module(module)


class CleanupTests(unittest.TestCase):
    def test_fillers_and_capitalization(self):
        self.assertEqual(module.clean(" um, hello uh world"), "Hello world")

    def test_spoken_punctuation(self):
        self.assertEqual(module.clean("hello comma world question mark"), "Hello, world?")

    def test_paragraphs(self):
        self.assertEqual(module.clean("first new paragraph second"), "First\n\nsecond")

    def test_non_speech_annotations(self):
        self.assertEqual(module.clean("[Music] hello (laughter)"), "Hello")


if __name__ == "__main__":
    unittest.main()
