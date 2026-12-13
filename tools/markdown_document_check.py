import os
import subprocess
import sys

BANNED_DOCUMENT_EXTENSIONS = frozenset({".md", ".markdown"})
ALLOWED_MARKDOWN_DOCUMENT_PATHS = frozenset({"spec.md"})

def find_banned_document_paths(candidate_paths):
    banned_paths = []
    for path in candidate_paths:
        _, extension = os.path.splitext(path)
        if extension.lower() in BANNED_DOCUMENT_EXTENSIONS:
            normalized_path = os.path.normpath(path).replace(os.sep, "/")
            if normalized_path not in ALLOWED_MARKDOWN_DOCUMENT_PATHS:
                banned_paths.append(path)
    return sorted(banned_paths)

def list_repository_paths():
    result = subprocess.run(
        ["git", "ls-files", "--cached", "--others", "--exclude-standard", "-z"],
        capture_output=True,
        text=True,
        check=True
    )
    paths = result.stdout.split("\0")
    return [path for path in paths if path]

def main(argv):
    if argv:
        candidate_paths = argv
    else:
        candidate_paths = list_repository_paths()

    banned_paths = find_banned_document_paths(candidate_paths)

    for path in banned_paths:
        print(f"{path}: Markdown documents are banned in this project")

    return 1 if banned_paths else 0

if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
