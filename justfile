check: check-lean-modules check-no-comments test build

fetch-tools:
    @mkdir -p "$HOME/.cache/lean-project-tools"
    @test -d "$HOME/.cache/lean-project-tools"/no-comment-v0.0.3 || git clone --quiet --depth 1 --branch v0.0.3 https://github.com/bartmichels/no-comment.git "$HOME/.cache/lean-project-tools"/no-comment-v0.0.3
    @test -d "$HOME/.cache/lean-project-tools"/file-whitelist-v0.0.2 || git clone --quiet --depth 1 --branch v0.0.2 https://github.com/bartmichels/file-whitelist.git "$HOME/.cache/lean-project-tools"/file-whitelist-v0.0.2

check-lean-modules:
    python3 lint/tools/lean_module_check.py

check-no-comments: fetch-tools
    "$HOME/.cache/lean-project-tools"/no-comment-v0.0.3/check.sh --allow .file-whitelist

check-file-structure: fetch-tools clean
    go build -C "$HOME/.cache/lean-project-tools"/file-whitelist-v0.0.2 -o "$HOME/.cache/lean-project-tools"/file-whitelist-binary .
    "$HOME/.cache/lean-project-tools"/file-whitelist-binary --root .

test:
    python3 -m unittest discover --start-directory lint/tests --top-level-directory .

build:
    lake build

clean:
    lake clean
