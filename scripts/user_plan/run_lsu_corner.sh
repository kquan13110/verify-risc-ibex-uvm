#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"
mkdir -p build/reports/user_plan
ts="$(date +%Y%m%d_%H%M%S)"
make lsu-corner "$@" 2>&1 | tee "build/reports/user_plan/lsu_corner_${ts}.log"
