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

exec node /app/web/server.mjs start "$@"
