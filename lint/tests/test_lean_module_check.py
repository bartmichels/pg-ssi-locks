import os
import tempfile
import unittest

from lint.tools.lean_module_check import find_files_missing_module_header


def write_lean(directory, name, contents):
    path = os.path.join(directory, name)
    with open(path, "w") as opened:
        opened.write(contents)
    return path


class ModuleHeaderDetection(unittest.TestCase):
    def test_a_file_beginning_with_module_passes(self):
        with tempfile.TemporaryDirectory() as directory:
            path = write_lean(directory, "Good.lean", "module\n\ndef value := 1\n")
            self.assertEqual(find_files_missing_module_header([path]), [])

    def test_a_file_without_the_header_is_reported(self):
        with tempfile.TemporaryDirectory() as directory:
            path = write_lean(directory, "Bad.lean", "def value := 1\n")
            self.assertEqual(find_files_missing_module_header([path]), [path])

    def test_blank_lines_before_the_header_are_allowed(self):
        with tempfile.TemporaryDirectory() as directory:
            path = write_lean(directory, "Padded.lean", "\n\nmodule\n")
            self.assertEqual(find_files_missing_module_header([path]), [])

    def test_an_import_before_the_header_is_reported(self):
        with tempfile.TemporaryDirectory() as directory:
            path = write_lean(directory, "Early.lean", "import Thing\nmodule\n")
            self.assertEqual(find_files_missing_module_header([path]), [path])

    def test_an_empty_file_is_reported(self):
        with tempfile.TemporaryDirectory() as directory:
            path = write_lean(directory, "Empty.lean", "")
            self.assertEqual(find_files_missing_module_header([path]), [path])

    def test_a_header_with_trailing_whitespace_is_accepted(self):
        with tempfile.TemporaryDirectory() as directory:
            path = write_lean(directory, "Spaced.lean", "module   \n")
            self.assertEqual(find_files_missing_module_header([path]), [])

    def test_offending_paths_come_back_sorted(self):
        with tempfile.TemporaryDirectory() as directory:
            second = write_lean(directory, "B.lean", "def value := 1\n")
            first = write_lean(directory, "A.lean", "def value := 1\n")
            self.assertEqual(find_files_missing_module_header([second, first]), [first, second])


if __name__ == "__main__":
    unittest.main()
