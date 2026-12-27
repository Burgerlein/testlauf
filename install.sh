#!/usr/bin/env bash
# Legt testlauf und testlauf-wait per Symlink in ein Verzeichnis im PATH (Standard: ~/.local/bin).
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
target="${1:-$HOME/.local/bin}"
mkdir -p "$target"
for tool in testlauf testlauf-wait testlauf-buendel testlauf-betroffen testlauf-waechter testlauf-platz; do ln -sf "$here/bin/$tool" "$target/$tool"; echo "→ $target/$tool"; done
case ":$PATH:" in *":$target:"*) ;; *) echo "Hinweis: $target ist nicht im PATH. Füge in ~/.zshrc hinzu: export PATH=\"$target:\$PATH\"" ;; esac
