#!/usr/bin/env bash
set -euo pipefail
root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
for command in node npm docker; do command -v "$command" >/dev/null || { echo "ERROR: $command is required" >&2; exit 1; }; done
[[ -f "$root_dir/.env" ]] || cp "$root_dir/.env.example" "$root_dir/.env"
npm --prefix "$root_dir/frontend" ci
npm --prefix "$root_dir/backend" ci
echo "Setup complete. Run: docker compose up -d --build"
