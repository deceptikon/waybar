#!/usr/bin/env bash
# ollama-status.sh — LM Studio server status for waybar
# (was an ollama widget; repointed at LM Studio's local API on :1234)
set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/../lib/common.sh"

LMSTUDIO_HOST="${LMSTUDIO_HOST:-localhost:1234}"
LOG_FILE="$LOG_DIR/lmstudio.log"

if ! curl -sS -m 5 "http://${LMSTUDIO_HOST}/api/v0/models" >"$LOG_FILE" 2>&1; then
    emit_json "󱚣 DOWN" "off" "LM Studio is not running"
    exit 0
fi

# Active model(s) = entries LM Studio reports as loaded.
models=$(jq -r '.data[] | select(.state == "loaded") | .id' <"$LOG_FILE" 2>/dev/null \
    | paste -sd ' ' - \
    || true)

if [[ -n "$models" ]]; then
    emit_json "󱚣 $models" "on" "Running: $models"
else
    emit_json "󱚣 LMStudio UP" "on" "LM Studio is running (no models loaded)"
fi