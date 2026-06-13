#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SECRET_FILE="${DEEPSEEK_API_KEY_FILE:-/root/projects/secrets/deepseek/api_key}"
TEMPLATE_FILE="${ROOT_DIR}/config.deepseek.template.yml"
OUTPUT_FILE="${MOONBRIDGE_CONFIG:-${ROOT_DIR}/config.local.yml}"

if [[ ! -f "${SECRET_FILE}" ]]; then
  if [[ "${MOONBRIDGE_ALLOW_PLACEHOLDER:-}" == "1" ]]; then
    DEEPSEEK_API_KEY="sk-placeholder-for-local-config-generation"
  else
    cat >&2 <<EOF
Missing DeepSeek API key file:
  ${SECRET_FILE}

Create it with chmod 600, then rerun this script.
EOF
    exit 2
  fi
else
  DEEPSEEK_API_KEY="$(tr -d '\r\n' < "${SECRET_FILE}")"
fi

if [[ -z "${DEEPSEEK_API_KEY}" ]]; then
  echo "DeepSeek API key file is empty: ${SECRET_FILE}" >&2
  exit 2
fi

umask 077
DEEPSEEK_API_KEY="${DEEPSEEK_API_KEY}" perl -0pe \
  's/__DEEPSEEK_API_KEY__/$ENV{DEEPSEEK_API_KEY}/g' \
  "${TEMPLATE_FILE}" > "${OUTPUT_FILE}"

echo "${OUTPUT_FILE}"
