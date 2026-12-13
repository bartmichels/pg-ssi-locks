import os
import subprocess
import sys
import tempfile
import unittest

REPOSITORY_ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))


def run_check_script(script_relative_path, checked_file_paths):
    script_path = os.path.join(REPOSITORY_ROOT, script_relative_path)
    return subprocess.run(
        [sys.executable, script_path] + checked_file_paths,
        cwd=REPOSITORY_ROOT,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        universal_newlines=True,
    )


def write_temporary_file(directory_path, file_name, file_contents):
    written_path = os.path.join(directory_path, file_name)
    with open(written_path, "w") as open_file:
        open_file.write(file_contents)
    return written_path


class LeanCommentCheckCommandLine(unittest.TestCase):
    def test_commented_lean_file_fails_the_check(self):
        with tempfile.TemporaryDirectory() as directory_path:
            violating_path = write_temporary_file(directory_path, "Violating.lean", "def answer := 42 -- why\n")
            completed_process = run_check_script("lint/tools/lean_comment_check.py", [violating_path])
            self.assertEqual(completed_process.returncode, 1)
            self.assertIn("Lean comments are banned", completed_process.stdout)
            self.assertIn("line comment", completed_process.stdout)

    def test_clean_lean_file_passes_the_check(self):
        with tempfile.TemporaryDirectory() as directory_path:
            clean_path = write_temporary_file(directory_path, "Clean.lean", "def answer := 42\n")
            completed_process = run_check_script("lint/tools/lean_comment_check.py", [clean_path])
            self.assertEqual(completed_process.returncode, 0)
            self.assertEqual(completed_process.stdout, "")

    def test_missing_path_fails_the_check(self):
        completed_process = run_check_script("lint/tools/lean_comment_check.py", ["does/not/exist.lean"])
        self.assertEqual(completed_process.returncode, 1)


class MarkdownCheckCommandLine(unittest.TestCase):
    def test_markdown_path_fails_the_check(self):
        completed_process = run_check_script("lint/tools/markdown_document_check.py", ["documentation/notes.md"])
        self.assertEqual(completed_process.returncode, 1)
        self.assertIn("Markdown documents are banned", completed_process.stdout)

    def test_lean_path_passes_the_check(self):
        completed_process = run_check_script("lint/tools/markdown_document_check.py", ["QueryKeyCompression.lean"])
        self.assertEqual(completed_process.returncode, 0)
        self.assertEqual(completed_process.stdout, "")


class HashCommentCheckCommandLine(unittest.TestCase):
    def test_commented_justfile_fails_the_check(self):
        with tempfile.TemporaryDirectory() as directory_path:
            violating_path = write_temporary_file(directory_path, "justfile", "check:\n# explanation\n")
            completed_process = run_check_script("lint/tools/hash_comment_check.py", [violating_path])
            self.assertEqual(completed_process.returncode, 1)
            self.assertIn("Comments are banned", completed_process.stdout)

    def test_clean_justfile_passes_the_check(self):
        with tempfile.TemporaryDirectory() as directory_path:
            clean_path = write_temporary_file(directory_path, "justfile", "check:\n    just test\n")
            completed_process = run_check_script("lint/tools/hash_comment_check.py", [clean_path])
            self.assertEqual(completed_process.returncode, 0)
            self.assertEqual(completed_process.stdout, "")

    def test_missing_path_fails_the_check(self):
        completed_process = run_check_script("lint/tools/hash_comment_check.py", ["does/not/exist"])
        self.assertEqual(completed_process.returncode, 1)


class RepositoryItselfObeysTheRules(unittest.TestCase):
    def test_repository_has_no_markdown_documents(self):
        completed_process = run_check_script("lint/tools/markdown_document_check.py", [])
        self.assertEqual(completed_process.returncode, 0, completed_process.stdout)

    def test_repository_has_no_lean_comments(self):
        completed_process = run_check_script("lint/tools/lean_comment_check.py", [])
        self.assertEqual(completed_process.returncode, 0, completed_process.stdout)

    def test_repository_has_no_hash_comments(self):
        completed_process = run_check_script("lint/tools/hash_comment_check.py", [])
        self.assertEqual(completed_process.returncode, 0, completed_process.stdout)


if __name__ == "__main__":
    unittest.main()
