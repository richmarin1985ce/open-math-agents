#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
export PATH="$HOME/.elan/bin:$PATH"
line='export PATH="$HOME/.elan/bin:$PATH"'
grep -qxF "$line" "$HOME/.bashrc" 2>/dev/null || printf '%s\n' "$line" >> "$HOME/.bashrc"
if ! command -v elan >/dev/null; then
  curl --proto '=https' --tlsv1.2 -fsSL https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh | sh -s -- -y --default-toolchain none
fi
for tool in git gh curl python3 lake; do command -v "$tool" >/dev/null || { echo "Missing $tool"; exit 1; }; done
gh auth status
df -h .
bash tools/oma.sh setup
fc="${OMA_FC:-$PWD/.oma/formal-conjectures}"
cd "$fc"
lean --version
lake --version
tmp=$(mktemp --suffix=.lean)
trap 'rm -f "$tmp"' EXIT
printf 'import Mathlib\nexample : (2 : Nat) + 2 = 4 := by norm_num\n' > "$tmp"
lake env lean "$tmp"
echo LEAN_MATHLIB_SMOKE_OK
echo 'Setup only: verify API, email privacy and lease workflow before claiming.'
