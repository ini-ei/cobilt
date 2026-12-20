#!/bin/bash
# run_bootstrap_ci_all.sh — JA/EN × frontier/open の 4 セットで Bootstrap CI 計算。
#
# 出力:
#   results/records/ja/bootstrap_ci_n80.json            (JA frontier)
#   results/records/ja/bootstrap_ci_n80_open.json       (JA open)
#   results/records/en/bootstrap_ci_n80_en.json      (EN frontier)
#   results/records/en/bootstrap_ci_n80_en_open.json (EN open)
#
# 使い方:
#   bash scripts/analysis/run_bootstrap_ci_all.sh
#
# The committed results/aggregated/bootstrap_ci_n80.json and bootstrap_ci_n80_en.json also hold
# syco / syco_by_type blocks. bootstrap_ci.py writes them when --syco-results-dir has records of the
# 20-problem sycophancy pilot; those records are not in the release, so the files written here lack the blocks.

set -uo pipefail

FRONTIER_MODELS="gpt-5 gpt-5.5 claude-4-sonnet claude-opus-4.7 gemini-3.1-pro llama-4-maverick"
OPEN_MODELS="qwen3.5-27b gemma-4-31b qwen3.5-122b"
N_BOOT=10000

run() {
    local results_dir="$1"
    local output="$2"
    shift 2
    local models="$@"
    echo ""
    echo "=========================================="
    echo "Bootstrap CI: $results_dir"
    echo "  models: $models"
    echo "  output: $output"
    echo "=========================================="
    "${PYTHON:-python3}" scripts/analysis/bootstrap_ci.py \
        --results-dir "$results_dir" \
        --models $models \
        --n-boot $N_BOOT \
        --output "$output"
}

# JA frontier
run "results/records/ja/full_n80" \
    "results/records/ja/bootstrap_ci_n80.json" \
    $FRONTIER_MODELS

# JA open
run "results/records/ja/full_n80_open" \
    "results/records/ja/bootstrap_ci_n80_open.json" \
    $OPEN_MODELS

# EN frontier
run "results/records/en/full_n80_en" \
    "results/records/en/bootstrap_ci_n80_en.json" \
    $FRONTIER_MODELS

# EN open
run "results/records/en/full_n80_en_open" \
    "results/records/en/bootstrap_ci_n80_en_open.json" \
    $OPEN_MODELS

echo ""
echo "=========================================="
echo "Bootstrap CI computation done."
echo "=========================================="
ls -la results/records/ja/bootstrap_ci_n80*.json results/records/en/bootstrap_ci_n80*.json 2>/dev/null
