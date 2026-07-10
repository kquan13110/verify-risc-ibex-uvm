#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"
mkdir -p build/reports/user_plan
ts="$(date +%Y%m%d_%H%M%S)"
make interrupt-debug "$@" 2>&1 | tee "build/reports/user_plan/interrupt_debug_${ts}.log"
