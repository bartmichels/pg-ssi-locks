import unittest

from lint.tools.markdown_document_check import find_banned_document_paths


class MarkdownPathDetection(unittest.TestCase):
    def test_markdown_extension_is_banned(self):
        self.assertEqual(find_banned_document_paths(["notes.md"]), ["notes.md"])

    def test_long_markdown_extension_is_banned(self):
        self.assertEqual(find_banned_document_paths(["notes.markdown"]), ["notes.markdown"])

    def test_extension_comparison_ignores_case(self):
        self.assertEqual(find_banned_document_paths(["README.MD"]), ["README.MD"])

    def test_source_and_configuration_files_are_allowed(self):
        allowed_paths = ["Main.lean", "justfile", "sgconfig.yml", "tools/markdown_document_check.py", "LICENSE"]
        self.assertEqual(find_banned_document_paths(allowed_paths), [])

    def test_banned_paths_are_returned_sorted(self):
        self.assertEqual(find_banned_document_paths(["b.md", "a.md"]), ["a.md", "b.md"])

    def test_only_banned_paths_are_returned(self):
        self.assertEqual(find_banned_document_paths(["Main.lean", "notes.md"]), ["notes.md"])


class SpecificationDocumentExemption(unittest.TestCase):
    def test_root_specification_document_is_allowed(self):
        self.assertEqual(find_banned_document_paths(["spec.md"]), [])

    def test_root_specification_document_is_allowed_when_prefixed_with_dot_slash(self):
        self.assertEqual(find_banned_document_paths(["./spec.md"]), [])

    def test_specification_document_in_a_subdirectory_is_banned(self):
        self.assertEqual(find_banned_document_paths(["docs/spec.md"]), ["docs/spec.md"])

    def test_exemption_is_case_sensitive(self):
        self.assertEqual(find_banned_document_paths(["Spec.md"]), ["Spec.md"])

    def test_exemption_does_not_extend_to_the_long_extension(self):
        self.assertEqual(find_banned_document_paths(["spec.markdown"]), ["spec.markdown"])

    def test_other_markdown_documents_are_still_banned_alongside_the_specification(self):
        self.assertEqual(find_banned_document_paths(["spec.md", "notes.md"]), ["notes.md"])


if __name__ == "__main__":
    unittest.main()
