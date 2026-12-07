#!/bin/sh
set -eu
umask 077

: "${CAREER_OPS_ROOT:=/data/workspace}"
: "${CAREER_OPS_CODE_ROOT:=/app}"
export CAREER_OPS_ROOT CAREER_OPS_CODE_ROOT

# Keep user-owned career data outside the immutable application image.
mkdir -p \
  "$CAREER_OPS_ROOT/config" \
  "$CAREER_OPS_ROOT/data" \
  "$CAREER_OPS_ROOT/reports" \
  "$CAREER_OPS_ROOT/output" \
  "$CAREER_OPS_ROOT/jds" \
  "$CAREER_OPS_ROOT/documents" \
  "$CAREER_OPS_ROOT/templates" \
  "$CAREER_OPS_ROOT/interview-prep"

# Build the OpenCode provider config at container start. The API key is never
# written into the config or image; OpenCode resolves it from the environment.
if [ -n "${NINE_ROUTER_BASE_URL:-}" ] && [ -n "${NINE_ROUTER_MODEL:-}" ] && [ -n "${NINE_ROUTER_API_KEY:-}" ]; then
  export OPENCODE_CONFIG_DIR="${OPENCODE_CONFIG_DIR:-/home/pwuser/.config/opencode}"
  mkdir -p "$OPENCODE_CONFIG_DIR"
  node --input-type=module <<'NODE'
import fs from "node:fs";
const baseURL = process.env.NINE_ROUTER_BASE_URL.replace(/\/+$/, "");
const modelId = process.env.NINE_ROUTER_MODEL;
const config = {
  "$schema": "https://opencode.ai/config.json",
  provider: {
    "nine-router": {
      npm: "@ai-sdk/openai-compatible",
      name: "9Router",
      options: {
        baseURL,
        apiKey: "{env:NINE_ROUTER_API_KEY}"
      },
      models: {
        [modelId]: { name: modelId }
      }
    }
  },
  model: `nine-router/${modelId}`
};
fs.writeFileSync(
  `${process.env.OPENCODE_CONFIG_DIR}/opencode.json`,
  JSON.stringify(config, null, 2) + "\n",
  { mode: 0o600 }
);
NODE
  echo "[career-ops] OpenCode configured for 9Router model: $NINE_ROUTER_MODEL"
else
  echo "[career-ops] OpenCode installed; 9Router is not configured (set NINE_ROUTER_BASE_URL, NINE_ROUTER_MODEL and NINE_ROUTER_API_KEY)."
fi

exec node /app/web/server.mjs start "$@"
