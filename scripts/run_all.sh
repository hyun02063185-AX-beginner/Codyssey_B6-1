#!/usr/bin/env bash
# 새 DB를 만들어 sql/01 -> 02 -> 03 을 실행하고 results/query_results.md 를 생성한다.
set -euo pipefail
cd "$(dirname "$0")/.."
python3 scripts/run_queries.py
