#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CODEX_HOME_DIR="${CODEX_HOME:-$HOME/.codex}"
PROFILE_FILE="${CODEX_HOME_DIR}/moonbridge.config.toml"
BASE_URL="${MOONBRIDGE_CODEX_BASE_URL:-http://127.0.0.1:38440/v1}"
PROVIDER_INSTRUCTIONS="${MOONBRIDGE_PROVIDER_INSTRUCTIONS_FILE:-/root/projects/agent-rules/provider-deepseek.md}"
export PATH="/usr/local/go/bin:${PATH}"
LOG_FILE="/dev/null"

source "${ROOT_DIR}/scripts/lib/common.sh"

CONFIG_FILE="$(MOONBRIDGE_ALLOW_PLACEHOLDER=1 "${ROOT_DIR}/scripts/render_deepseek_config.sh")"
mkdir -p "${CODEX_HOME_DIR}"
cd "${ROOT_DIR}"

if [[ -f "${PROFILE_FILE}" ]]; then
  cp "${PROFILE_FILE}" "${PROFILE_FILE}.bak.$(date +%Y%m%d%H%M%S)"
fi

MODEL="$(go run ./cmd/moonbridge -config "${CONFIG_FILE}" -print-codex-model)"
go run ./cmd/moonbridge \
  -config "${CONFIG_FILE}" \
  -print-codex-config "${MODEL}" \
  -codex-base-url "${BASE_URL}" \
  -codex-home "${CODEX_HOME_DIR}" \
  > "${PROFILE_FILE}"

perl -0pi -e 's/\n\[mcp_servers\.deepwiki\]\n(?:[^\n]*\n)*\z/\n/s' "${PROFILE_FILE}"
perl -0pi -e 's/\n\[mcp_servers\.[^\]]+\.tools\.[^\]]+\]\n(?:[^\n]*\n)*?(?=\n\[|\z)/\n/s' "${PROFILE_FILE}"
perl -0pi -e 's/^model_max_output_tokens\s*=.*\n//mg' "${PROFILE_FILE}"
if ! grep -q '^model_reasoning_effort[[:space:]]*=' "${PROFILE_FILE}"; then
  perl -0pi -e 's/^(model_catalog_json\s*=.*\n)/${1}model_reasoning_effort = "high"\n/m' "${PROFILE_FILE}"
fi

append_codex_developer_instructions \
  "${PROFILE_FILE}" \
  "${PROVIDER_INSTRUCTIONS}" >&2

echo "${PROFILE_FILE}"
