check: check-no-markdown check-no-lean-comments check-lean-modules check-no-tooling-comments check-no-hash-comments test build

check-no-markdown:
    python3 tools/markdown_document_check.py

check-no-lean-comments:
    python3 tools/lean_comment_check.py

check-lean-modules:
    python3 tools/lean_module_check.py

check-no-tooling-comments:
    ast-grep scan --config sgconfig.yml --no-ignore hidden --error

check-no-hash-comments:
    python3 tools/hash_comment_check.py

test:
    ast-grep test --config sgconfig.yml
    python3 -m unittest discover --start-directory tests --top-level-directory .

build:
    lake build

clean:
    lake clean

install-git-hooks:
    git config core.hooksPath .githooks

