#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export PATH="/usr/local/go/bin:${PATH}"

if curl -fsS http://127.0.0.1:38440/v1/models >/dev/null 2>&1; then
  echo "Moon Bridge already listening on http://127.0.0.1:38440/v1"
  exit 0
fi

CONFIG_FILE="$("${ROOT_DIR}/scripts/render_deepseek_config.sh")"
mkdir -p "${ROOT_DIR}/data"
cd "${ROOT_DIR}"
exec go run ./cmd/moonbridge -config "${CONFIG_FILE}"
