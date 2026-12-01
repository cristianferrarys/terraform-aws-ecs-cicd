#!/usr/bin/env bash
# Runs Terraform against the Floci emulator without touching the real backend.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OVERRIDE="$ROOT/floci_override.tf"

cp "$ROOT/local/floci_override.tf.tpl" "$OVERRIDE"
trap 'rm -f "$OVERRIDE"' EXIT

export TF_DATA_DIR="$ROOT/local/.terraform"
export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
unset AWS_PROFILE

cd "$ROOT"
terraform "$@"
