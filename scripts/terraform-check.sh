#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENVIRONMENT="${1:-dev}"

terraform -chdir="$ROOT_DIR" fmt -check -recursive
terraform -chdir="$ROOT_DIR/environments/$ENVIRONMENT" init -backend=false
terraform -chdir="$ROOT_DIR/environments/$ENVIRONMENT" validate
