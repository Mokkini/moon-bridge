#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORKSPACE_ROOT="${MOONBRIDGE_WORKSPACE_ROOT:-/root/projects}"
SECRET_FILE="${DEEPSEEK_API_KEY_FILE:-${WORKSPACE_ROOT}/secrets/deepseek/api_key}"
PROVIDER_INSTRUCTIONS="${MOONBRIDGE_PROVIDER_INSTRUCTIONS_FILE:-${WORKSPACE_ROOT}/agent-rules/provider-deepseek.md}"
MODEL="${DEEPSEEK_CLAUDE_MODEL:-deepseek-v4-pro[1m]}"
SUBAGENT_MODEL="${DEEPSEEK_CLAUDE_SUBAGENT_MODEL:-deepseek-v4-flash}"
PROMPT=""
DRY_RUN=0

usage() {
  cat <<EOF
Usage: $(basename "$0") [--project-directory <dir>] [--dry-run] [prompt]

Starts Claude Code with DeepSeek as provider while loading the normal project
CLAUDE.md plus the workspace DeepSeek provider layer.

Options:
  --project-directory <dir>  Workspace to launch in (default: ${WORKSPACE_ROOT})
  --dry-run                  Validate configuration without an API call
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --project-directory)
      WORKSPACE_ROOT="$2"
      shift 2
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      if [[ -n "$PROMPT" ]]; then
        echo "Only one prompt argument is supported." >&2
        exit 2
      fi
      PROMPT="$1"
      shift
      ;;
  esac
done

if [[ ! -d "$WORKSPACE_ROOT" ]]; then
  echo "Workspace not found: ${WORKSPACE_ROOT}" >&2
  exit 2
fi
if [[ ! -f "${WORKSPACE_ROOT}/CLAUDE.md" ]]; then
  echo "Active CLAUDE.md not found: ${WORKSPACE_ROOT}/CLAUDE.md" >&2
  exit 2
fi
if [[ ! -f "$PROVIDER_INSTRUCTIONS" ]]; then
  echo "Provider instructions not found: ${PROVIDER_INSTRUCTIONS}" >&2
  exit 2
fi
if [[ ! -f "$SECRET_FILE" ]]; then
  echo "DeepSeek API key file not found: ${SECRET_FILE}" >&2
  exit 2
fi
if [[ -z "$(tr -d '\r\n' < "$SECRET_FILE")" ]]; then
  echo "DeepSeek API key file is empty: ${SECRET_FILE}" >&2
  exit 2
fi

if [[ "$DRY_RUN" -eq 1 ]]; then
  echo "OK: DeepSeek Claude Code configuration"
  echo "- workspace: ${WORKSPACE_ROOT}"
  echo "- active client rules: ${WORKSPACE_ROOT}/CLAUDE.md"
  echo "- provider rules: ${PROVIDER_INSTRUCTIONS}"
  echo "- model: ${MODEL}"
  echo "- subagent model: ${SUBAGENT_MODEL}"
  echo "- API call: disabled"
  exit 0
fi

command -v claude >/dev/null 2>&1 || {
  echo "claude executable not found" >&2
  exit 2
}

export ANTHROPIC_BASE_URL="https://api.deepseek.com/anthropic"
export ANTHROPIC_AUTH_TOKEN
ANTHROPIC_AUTH_TOKEN="$(tr -d '\r\n' < "$SECRET_FILE")"
export ANTHROPIC_MODEL="$MODEL"
export ANTHROPIC_DEFAULT_OPUS_MODEL="$MODEL"
export ANTHROPIC_DEFAULT_SONNET_MODEL="$MODEL"
export ANTHROPIC_DEFAULT_HAIKU_MODEL="$SUBAGENT_MODEL"
export CLAUDE_CODE_SUBAGENT_MODEL="$SUBAGENT_MODEL"
export CLAUDE_CODE_EFFORT_LEVEL="max"

provider_prompt="$(<"$PROVIDER_INSTRUCTIONS")"
cd "$WORKSPACE_ROOT"

claude_args=(
  --append-system-prompt "$provider_prompt"
)
if [[ -n "$PROMPT" ]]; then
  claude_args+=("$PROMPT")
fi

exec claude "${claude_args[@]}"
