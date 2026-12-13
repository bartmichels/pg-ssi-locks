#!/usr/bin/env python3
import sys
import subprocess
from pathlib import Path


def find_files_missing_module_header(candidate_paths):
    files_missing_module_header = []

    for path_string in candidate_paths:
        try:
            file_path = Path(path_string)
            file_contents = file_path.read_text(encoding='utf-8')
        except Exception:
            continue

        lines = file_contents.split('\n')

        first_non_blank_line = None
        for line in lines:
            stripped_line = line.rstrip()
            if stripped_line:
                first_non_blank_line = stripped_line
                break

        if first_non_blank_line != 'module':
            files_missing_module_header.append(path_string)

    return sorted(files_missing_module_header)


def list_lean_paths():
    try:
        process_output = subprocess.run(
            ['git', 'ls-files', '--cached', '--others', '--exclude-standard', '-z'],
            capture_output=True,
            text=False,
            check=True
        )
        all_files_separated_by_nul = process_output.stdout.split(b'\x00')

        lean_file_paths = []
        for file_bytes in all_files_separated_by_nul:
            file_path_string = file_bytes.decode('utf-8')
            if file_path_string and file_path_string.endswith('.lean'):
                lean_file_paths.append(file_path_string)

        return lean_file_paths
    except Exception:
        return []


def main(argv):
    if argv:
        paths_to_check = argv
        for explicitly_passed_path in argv:
            if not Path(explicitly_passed_path).exists():
                print(f'{explicitly_passed_path}: no such file', file=sys.stderr)
                return 1
    else:
        paths_to_check = list_lean_paths()

    offending_files = find_files_missing_module_header(paths_to_check)

    for offending_file_path in offending_files:
        print(f'{offending_file_path}: Lean files must begin with a module header')

    return 1 if offending_files else 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))

