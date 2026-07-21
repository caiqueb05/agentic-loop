#!/usr/bin/env bash
# Valida cursor-wsl.sh a partir do Git Bash (mesmo path do failover).
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WRAPPER="$SCRIPT_DIR/cursor-wsl.sh"
WORKDIR="${HOME}/AppData/Local/Temp/cursor-wsl-e2e-$$"
mkdir -p "$WORKDIR"
cd "$WORKDIR"
git init -q
git config user.email "e2e@test.local"
git config user.name "e2e"
echo "# e2e" > README.md
git add README.md && git commit -q -m "init"

echo "=== cursor-wsl e2e ==="
set +e
"$WRAPPER" -p --force --model auto "Create a file named hello.txt containing exactly: cursor-wsl-works. Do nothing else."
EC=$?
set -e
echo "exit=$EC"
if [ -f hello.txt ] && [ "$(cat hello.txt)" = "cursor-wsl-works" ]; then
  echo "PASS: hello.txt ok"
  rm -rf "$WORKDIR"
  exit 0
fi
echo "FAIL: hello.txt missing or wrong content" >&2
ls -la
exit 1
