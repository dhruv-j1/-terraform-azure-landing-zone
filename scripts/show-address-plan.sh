#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENVIRONMENT="${1:-dev}"
terraform -chdir="$ROOT_DIR/environments/$ENVIRONMENT" plan -out=tfplan
terraform -chdir="$ROOT_DIR/environments/$ENVIRONMENT" show tfplan
