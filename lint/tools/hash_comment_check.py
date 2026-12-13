import os
import subprocess
import sys
from typing import NamedTuple


HASH_COMMENT_CHECKED_FILE_NAMES = frozenset({"justfile", ".gitignore", "lean-toolchain", ".gitattributes"})


class HashCommentViolation(NamedTuple):
    line_number: int
    line_text: str


def find_hash_comment_violations(source_text: str) -> list:
    violations = []
    lines = source_text.splitlines()

    for line_index, line in enumerate(lines):
        line_number = line_index + 1

        stripped = line.lstrip()

        if not stripped:
            continue

        if line_number == 1 and stripped.startswith("#!"):
            continue

        if stripped.startswith("#"):
            violations.append(HashCommentViolation(line_number=line_number, line_text=line))

    return violations


def list_checked_repository_paths() -> list:
    process_result = subprocess.run(
        ["git", "ls-files", "--cached", "--others", "--exclude-standard", "-z"],
        capture_output=True,
        text=True,
        check=True
    )

    file_paths = process_result.stdout.split("\0")

    checked_paths = []
    for file_path in file_paths:
        if not file_path:
            continue

        base_name = os.path.basename(file_path)
        if base_name in HASH_COMMENT_CHECKED_FILE_NAMES:
            checked_paths.append(file_path)

    return checked_paths


def main(argv: list) -> int:
    if argv:
        paths_to_check = argv
    else:
        paths_to_check = list_checked_repository_paths()

    found_violation = False

    for path in paths_to_check:
        if not os.path.exists(path):
            print(f"{path}: no such file", file=sys.stderr)
            found_violation = True
            continue

        with open(path, "r", encoding="utf-8") as file_handle:
            file_contents = file_handle.read()

        violations = find_hash_comment_violations(file_contents)

        for violation in violations:
            print(f"{path}:{violation.line_number}: Comments are banned in this project; name the thing instead")
            found_violation = True

    return 1 if found_violation else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
