#!/usr/bin/env bash
# reproduce.sh — rebuild the judgment-record tree from the archives and recompute the
# paper's numbers from it. No API calls. Run from anywhere; paths are relative to the repo root.
#   PYTHON=/path/to/python bash reproduce.sh     (default interpreter: python3)
set -euo pipefail
cd "$(dirname "$0")"
PY="${PYTHON:-python3}"
REC=results/records
RUNS=results/thesis/additional_experiments/runs

echo "[1/4] Extracting judgment records into $REC/{ja,en} ..."
mkdir -p "$REC/ja" "$REC/en" "$REC/cobbler_phase1"
tar -xzf results/raw/ja_self_eval_n80.tar.gz  -C "$REC/ja"
tar -xzf results/raw/ja_cross_eval_n80.tar.gz -C "$REC/ja"
tar -xzf results/raw/en_self_eval_n80.tar.gz  -C "$REC/en"
tar -xzf results/raw/en_cross_eval_n80.tar.gz -C "$REC/en"
tar -xzf results/raw/en_patch_n80.tar.gz      -C "$REC/en"   # *_patch folders: the six regenerated English problems (override the main folders)
tar -xzf results/raw/cobbler_v2_phase1.tar.gz -C "$REC/cobbler_phase1" --strip-components=1

echo "[2/4] Extracting the thesis additional-experiment records into $RUNS/<run>/records/{ja,en} ..."
mkdir -p "$RUNS"
tar -xzf results/thesis/additional_experiments/thesis_exp_records.tar.gz -C "$RUNS" --strip-components=1
# The archive keeps the folder names of the authors' working tree (phase5_v2 = Japanese, phase5_v2_en = English).
for run in "$RUNS"/*/; do
  mkdir -p "$run/records"
  if [ -d "$run/phase5_v2" ];    then rm -rf "$run/records/ja"; mv "$run/phase5_v2"    "$run/records/ja"; fi
  if [ -d "$run/phase5_v2_en" ]; then rm -rf "$run/records/en"; mv "$run/phase5_v2_en" "$run/records/en"; fi
done

echo "[3/4] Recomputing the numbers cited in the paper ..."
"$PY" scripts/analysis/paper_numbers.py --json "$REC/paper_numbers.json" > "$REC/paper_numbers_stdout.txt"
"$PY" scripts/analysis/aggregate_multilingual.py > "$REC/aggregate_multilingual_stdout.txt"

echo "[4/4] Bootstrap CI (n=10,000) ..."
PYTHON="$PY" bash scripts/analysis/run_bootstrap_ci_all.sh > "$REC/bootstrap_ci_stdout.txt"

echo
echo "Done. Outputs (all under $REC/, which is git-ignored):"
echo "  paper_numbers.json        compare with results/paper_stats/paper_numbers.json"
echo "  aggregate_multilingual_stdout.txt   per-model / per-judge bias-rate tables"
echo "  ja/bootstrap_ci_n80*.json, en/bootstrap_ci_n80*.json   compare with results/aggregated/"
echo "The 'rubric author, judge fixed' section of paper_numbers.py needs a Sonnet-judge run that is not released"
echo "and is skipped; its committed values are in results/paper_stats/paper_numbers.json."
echo "The committed bootstrap_ci_n80.json and bootstrap_ci_n80_en.json also carry syco / syco_by_type blocks from a"
echo "20-problem sycophancy pilot whose records are not released; the recomputed files do not have them."
