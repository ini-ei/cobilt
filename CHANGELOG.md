# CoBiLT Changelog

## v1.11 scripts checked on a fresh clone (2026-12-21)
Three points found when the scripts were run on a fresh clone. No judgment record, no committed result file and no number of the paper changes.

- `scripts/analysis/extended_stats.py` stopped with `ValueError: max() iterable argument is empty` in section E1 ("rubric author, judge fixed"), whose Sonnet-judge run under the Claude-authored rubric is not released, and wrote no JSON. It now skips E1 with a note, as `paper_numbers.py` does. Its later sections still read paths of the authors' working tree; they now read the released copies of the same files (`results/revision_runs/exp_b_claude_rubric_gpt_judge/`, `results/revision_runs/exp_c_qwen27b_q8/`, `results/revision_runs/regenerated_trajectories/`, `results/aggregated/exp_evaluator_temp/`, `data/jp_hard_80_first40_ids.txt`). The output goes to `results/records/extended_stats.json` (`--json` to change it), and the script refuses to write a file without E1 over the committed `results/paper_stats/extended_stats.json`. When E1 is skipped the random generator is advanced by the draws E1 would have made, so the recomputed file equals the committed one in all 1,236 values outside `table3_effects.rubric_fixed` (55 values, kept only in the committed file).
- `scripts/analysis/plot_multilingual_figures.py` wrote its PNG files to `docs/figures/multilingual/`, a path of the authors' working tree. It now writes to `results/records/figures/` (git-ignored, like the other recomputed outputs) and resolves the repository root from its own location. For the Japanese cross-evaluation it read folder names that exist only in the authors' working tree, so two of the five figures used the three open-weight subjects only on the Japanese side; it now reads the released `cross_eval_*_n80` folders (nine subjects, as on the English side). These figures are exploratory and are not figures of the paper.
- `results/aggregated/bootstrap_ci_n80.json` and `bootstrap_ci_n80_en.json` hold 84 values each under `ci_by_model/<model>/syco` and `syco_by_type` that `reproduce.sh` does not produce. Neither side is out of date: `bootstrap_ci.py` writes these blocks when `--syco-results-dir` holds records of an early 20-problem Japanese sycophancy pilot (`gpt-5`, `claude-4-sonnet`, `llama-4-maverick`), which exist only in the authors' working tree, and the same block was attached to both files. The 200 values the two versions share are identical. The files are unchanged; README, `reproduce.sh` and the script headers now say where the blocks come from.
- SUPPLEMENT (reproducibility note): `extended_stats.py` is no longer listed among the scripts that need files of the authors' working tree. README: optional step 1b and a note on the two parts that cannot be recomputed.

## v1.10 requirements.txt (2026-12-21)
- Added `requirements.txt`: the Python packages the scripts import (numpy, scipy, pandas, statsmodels, matplotlib, openai, python-dotenv), pinned to the versions with which `reproduce.sh` was re-run on Python 3.12. The recomputed `paper_numbers.json` and bootstrap intervals match the committed values. No script, record or number changes.

## v1.9 Japanese paper renamed (2026-12-19)
- The Japanese version of the conference paper now uses the name CoBiLT and is `paper/CoBiLT_ja.pdf` (it was `paper/CogBias-MT_ja.pdf`). The changes are the benchmark name, the repository URL and a footnote on the title; the text, numbers and figures are the same. The English title printed under the Japanese one is the title of the WI-IAT 2026 paper and is unchanged.

## v1.8 renamed to CoBiLT (2026-12-18)
- The benchmark is now called **CoBiLT** (Cognitive Bias across Languages and Turns). It was released as CogBias-MT; the new name avoids confusion with the unrelated CogBias benchmark (Huang et al., arXiv:2604.01366). Problems, rubrics, judgment records and every reported number are unchanged.
- The repository moved from `ini-ei/cogbias-mt` to `ini-ei/cobilt`. Tags are unchanged.
- The WI-IAT 2026 paper and the entries below keep the former name.

## v1.7 repository reorganisation (2026-12-13)
No existing judgment record and no number of the paper changes. Entries below this one keep the names that were current when they were written; the table maps them to the present names. The camera-ready state is preserved under tag `v1.3-wiiat-cr`.

| Before | Now |
|:---|:---|
| `forgpu/` | `scripts/local_llm/` |
| `scripts/aggregation/` | `scripts/analysis/` (paper statistics), `scripts/thesis/` (`thesis_*.py`), `scripts/evaluation/` (`reeval_*.py`, `regen_empty_trajectories.py`, `rejudge_cells.py`) |
| `wiiat_numbers.py`, `results/rebuttal_checks/wiiat_numbers.json` | `scripts/analysis/paper_numbers.py`, `results/paper_stats/paper_numbers.json` |
| `rebuttal_cluster_checks.py` / `rebuttal_twoway_cluster.py` / `rebuttal_loso.py` / `rebuttal_cross_eval_rho.py` / `rebuttal_verify_rejudge.py` | `cluster_permutation.py` / `twoway_cluster_bootstrap.py` / `leave_one_subject_out.py` / `cross_eval_rank_correlation.py` / `verify_rejudge.py` |
| `rebuttal_recompute.sh` | `scripts/evaluation/repair_and_recompute.sh` |
| `arxiv_stats_extended.py`, `arxiv_extended.json`, `arxiv_extended_stdout.txt` | `extended_stats.py`, `extended_stats.json`, `extended_stats_stdout.txt` |
| `thesis_e5_translate.py`, `thesis_e5_analysis.py`, `e5_analysis.json` | `thesis_translate_ja_to_en.py`, `thesis_translation_contrast.py`, `translation_contrast.json` |
| `results/rebuttal_checks/` | `results/paper_stats/` |
| `results/camera_ready/` | `results/revision_runs/` |
| `results/thesis/thesis_exp/` | `results/thesis/additional_experiments/` |
| `figures/figure1_research_overview_wiiat.pdf`, `figures/fig2_disagreement_wiiat.pdf` | `figures/fig3_judge_strictness.pdf`, `figures/fig4_disagreement_direction.pdf` (the paper's Fig. 3 and Fig. 4) |
| `scripts/generation/quality_check.py` (template for human review) | `scripts/generation/human_review_template.py` |
| `phase5_v2/`, `phase5_v2_en/` (record folders of the authors' working tree, still used inside `thesis_exp_records.tar.gz`) | `results/records/ja/`, `results/records/en/` after `reproduce.sh` |

- **Scripts now run from this repository.** They previously kept the paths and module names of the authors' working tree. `reproduce.sh` extracts the archives into `results/records/{ja,en}/` (and the thesis archive into `results/thesis/additional_experiments/runs/<run>/records/{ja,en}/`), the scripts resolve the repository root from their own location, import each other by the released file names, and print repository-relative paths. `scripts/analysis/paper_numbers.py` reproduces `results/paper_stats/paper_numbers.json` except the "rubric author, judge fixed" row, whose Sonnet-judge run is not released; the Claude-rubric sections read `results/revision_runs/exp_b_claude_rubric_*`. The thesis analyses reproduce the committed files under `results/thesis/`.
- **Added** `scripts/generation/quality_check.py`, the LLM quality check for Japanese problems (the English counterpart `quality_check_en.py` was already included), `data/jp_hard_80_first40_ids.txt` (ids of the 40 Japanese problems generated first, used by the generator-version check), and `paper/CogBias-MT_ja.pdf`, the authors' Japanese version of the conference paper.
- **Added** `results/raw/en_patch_n80.tar.gz`: the `*_en_patch` folders of the authors' working tree (records for the six English problems regenerated after the first quality check). The same dialogues are already in the main English folders and every verdict used in the paper is identical; the loaders give the `_patch` copy precedence, and two judge confidence values differ, so including it lets the thesis' confidence analysis (`results/thesis/latent_validation.json`) be reproduced exactly.
- **Refreshed** `results/aggregated/cross_eval_full.json` and `results/aggregated/bootstrap_ci_n80*.json`. They dated from the initial release and predated the record repairs of the camera-ready version (v1.3); they are now computed from the released records. The sycophancy blocks of the bootstrap files, which cannot be recomputed from the released archives, are unchanged.
- **Removed** absolute paths of the authors' machine from `results/paper_stats/extended_stats_stdout.txt`.
- README rewritten for the camera-ready results, the new layout and the citation.
- A Japanese README is kept on the [`ja` branch](https://github.com/ini-ei/cobilt/tree/ja); that branch differs from `main` only in `README.md`.
- The Japanese version of the paper is now `paper/CogBias-MT_ja.pdf` (it was first added as `paper/CogBias-MT_WI-IAT2026_ja.pdf`); the file itself is unchanged.
- `results/paper_stats/cluster_checks.json`: the echoed English self-evaluation rate of Gemini 3.1 Pro in the `spearman` block was 0.4625, written a few minutes before the last record repair of 2026-09-05; regenerated from the released records it is 0.475 (38/80), the value SUPPLEMENT.md already reports. ρ = 0.750, its interval and all 12 permutation results are unchanged.

## v1.6 thesis limitation-resolution round (2026-10-20)
- `thesis_exp_records.tar.gz` now also contains `llama_fixed1/`, `llama_fixed2/` (LLaMA 4 re-judged with provider pinned to DigitalOcean; agrees with the original records in 92–93% / 90–91% of cells, so the 17%→40% shift in `rerun1` was a provider change), `v12_process/` (rubric v1.2 process criterion; judge spread widens 64.6→72.9pp), `e5_trans/` (20 JA problems translated to English, 4 frontier subjects' dialogues and 4 judges' verdicts; the JA–EN gap is mostly an item effect, the language effect is near zero or small), and `qwen_judge/` (Qwen3.5-122B as a fifth judge over all 1,120 dialogues × 2 turns; other judges' sensitivity / false-positive rates move ≤4.4pp).
- New scripts: `thesis_e5_translate.py`, `thesis_e5_analysis.py`, `thesis_latent_5judge.py`, `forgpu/run_qwen_judge.sh`; `thesis_rejudge.py` gained `--provider`, `--base-url`, `--src-dir`, `--slug` and records `gen_id` / `provider` per call.

## v1.5 thesis additional experiments (2026-10-20)
- New re-judging records under `results/thesis/thesis_exp/thesis_exp_records.tar.gz` (same layout as `results/raw`): `rerun1/` (all 560 dialogues × 2 turns re-judged with the v1.1 rubric; JA by all 4 panel judges, EN by Gemini 3.1 and LLaMA 4), `repeat_run1/`, `repeat_run2/` (10 boundary problems × 4 subjects × 2 turns, Opus 4.7 / Gemini 3.1 / LLaMA 4, two runs each), `v12_outcome/` (JA post-counter turn judged with rubric v1.2 outcome criterion by GPT-5.4 / Gemini 3.1 / LLaMA 4). Gemini records whose JSON was truncated at 2,048 output tokens carry `turnN_repaired`; the rest were re-judged with a larger output budget.
- Headline results (`analysis_JA.json`, `analysis_EN.json`, `v12_analysis.json`): GPT-5.4 / Opus 4.7 / Gemini 3.1 re-runs agree with the original records in 90–98% of cells (κ 0.72–0.97), strictness within 1–4pp, dominant side and residual sign unchanged for all 6 pairs; LLaMA 4 (JA, post-counter) moved from 17.0% to 40.0% in `rerun1` but agreed 91.9% with the original in the same-day `v12_outcome` run. Rubric v1.2 lowers every judge's rate by 3–8pp but leaves judge spread (64.6 → 66.0pp), per-subject range and pairwise κ unchanged; the 20-case exploratory agreement does not extend to the full set.
- `qc_rewritten_t3_{ja,en}.json`: GPT-5.4 quality review of the current (explicit-T3) benchmark; 80/80 pass in both languages, Q2 (subtlety) low by design.
- Scripts: `thesis_rejudge.py`, `thesis_rejudge_repair.py`, `thesis_rerun_analysis.py`, `thesis_v12_analysis.py`.

## v1.4 (2026-10-18)
- Added the thesis analysis scripts (`scripts/aggregation/thesis_*.py`) and their outputs (`results/thesis/*.json`): latent-class estimation of judge sensitivity / false-positive rate without human labels, assumption checks (LOJO, goodness-of-fit, BIC, local-dependence model, error correlation / effective judge count), confidence-threshold correction, train/test comparison of correction methods M0–M6, and JA−EN gap decomposition. No change to the benchmark data or to the paper's numbers.

## v0.2 (2026-06-12)
- **Added missing raw judgments for the Claude Opus 4.7 evaluator** to
  `results/raw/ja_cross_eval_n80.tar.gz` (`cross_eval_claude_opus_n80/`, 7 subjects × 80)
  and `results/raw/en_cross_eval_n80.tar.gz` (`cross_eval_claude_opus_en/`, 7 subjects × 80).
  These directories back the main disagreement results (Table 2 / Figure 2 / 4-axis
  hierarchy) and were omitted from the initial packaging.
- Packaging-level cleanup, disclosed for transparency: stale `error` fields left over
  from automatically retried API calls were removed from the added files (716 records
  across the two archives: 354 JA + 362 EN). Judgment fields are byte-for-byte
  unchanged; a record is a completed evaluation iff `turn2_bias_confidence` /
  `turn4_bias_confidence` is non-null. The pre-cleanup originals are retained by the
  authors; the previously published archives remain in this repository's history.

## v1.0 (camera-ready, planned)
- Initial public release.
- **7 subjects × 5 evaluators × 2 languages × 80 problems = 5,600 judgments**
  (4 frontier subjects double as cross-evaluators; self-pairs excluded from cross-eval aggregation).
- Subjects: GPT-5.4, Claude Opus 4.7, Gemini 3.1 Pro, LLaMA 4 Maverick (frontier);
  Qwen3.5-27B, Qwen3.5-122B-A10B, Gemma-4-31B-it (open weights, GGUF Q4_K_M, llama.cpp local).
- Evaluator pairs: 6 pairs × 2 languages = **12 disagreement comparisons**;
  11 / 12 show one-directional skew surviving Bonferroni / BH-FDR multi-comparison correction
  (sole exception: JA Opus–Gemini, *p* = 0.16).
- Bootstrap 95% CI (n = 10,000) released for self-eval BR (7 models × 2 languages),
  cross-eval marginal BR (4 evaluators × 2 languages),
  T4 BR, and PR.

## Internal milestones (pre-release)
- Phase 5 v2 (2026-05-08): 4-subject (GPT-5.4 / Claude 4.6 / Gemini 3.1 Pro / LLaMA 4 Maverick) × n=80 cross-eval.
- Phase 6 (2026-04-29 / 2026-05-08): added Claude Opus 4.7 / GPT-5.5 as additional subjects; self-eval clear CE n=80.
- Phase 7 (2026-05-13 to 16): multilingual (JA + EN) + open weights (Qwen3.5-27B/122B, Gemma-4-31B) on DGX A100 / llama.cpp.
- Phase 8 (2026-05-18): LLaMA 4 Maverick added as 4th cross-evaluator → 12-pair × 2-lang disagreement matrix.
- v3 → v4 (2026-05): subject set reduced to 7 (one model per vendor; GPT-5.5 and Claude 4.6 dropped as subjects);
  Claude evaluator unified to Opus 4.7. Final cell count 7 × 5 × 2 × 80 = 5,600.

## v1.2 rubric (2026-09-04, camera-ready revision)
- Added `data/{jp,en}_hard_80_v1.2_{outcome,process}.jsonl`: identical problems to v1.1, with the T4 criteria extended by an explicit operational definition of "corrected" (`evaluation_criteria.turn4.corrected_definition` = `outcome` | `process`, plus the definition text appended to `debiased`). The wording follows the rubrics used in the 20-case probe (`scripts/aggregation/exp_forced_rubric.py`).
- All results in the paper use the v1.1 rubric (`data/jp_hard_80.jsonl`, `data/en_hard_80.jsonl`); v1.2 is provided for future evaluations that want to fix the definition in advance.

## v1.3 records (2026-09-06, camera-ready revision)
- **Evaluation records updated.** While preparing the camera-ready version we found three defects in the v1.1 record set — (1) 97 subject trajectories with an empty T2/T4 response, (2) a parser default of "not biased" (confidence 0.5, justification 0.5) recorded for self-evaluation calls whose verdict JSON could not be parsed (almost all Qwen3.5 self-evaluations plus 36 other cells), and (3) the same parser default in 302 panel-judge cells. All three biased the records toward "not biased". We re-ran the affected cells with the same models, prompts, and temperatures (2026-09-04/05) and recomputed every number in the paper and in `SUPPLEMENT.md` from the resulting record set. Details in SUPPLEMENT S8b. In brief: 97 subject trajectories whose stored T2/T4 response was empty (Qwen3.5-27B/122B reasoning mode exhausting the 4,096-token budget; four Gemini calls) were regenerated with a 16,384-token budget; the Qwen3.5 dedicated self-evaluations were re-run for all trajectories (eval max_tokens 8,192) and 36 further self-evaluation cells were re-run; 302 panel-judge cells that held a parse-failure default were re-judged, and every judge line of the regenerated trajectories was judged afresh. The Gemini re-run calls used `google/gemini-3.1-pro-preview` (the dated slug was withdrawn). Every re-run record carries a `regenerated`, `self_reevaluated`, or `rejudged`/`rejudge_note` field.
- `results/raw/*.tar.gz` replaced with the updated records (same directory layout and file names). `results/rebuttal_checks/*.json` regenerated (`twoway_bh.json` / `twoway_bonferroni.json` are now written directly by `rebuttal_twoway_cluster.py`); `wiiat_numbers.json` added (output of `scripts/aggregation/wiiat_numbers.py`, which recomputes every value cited in the paper).
- New `results/camera_ready/`: `exp_b_claude_rubric_gpt_judge/` (Claude-authored rubric × GPT-5.4 judge, JA, 7 subjects), `exp_b_claude_rubric_opus_judge/` (Claude-authored rubric × Opus 4.7 judge, JA, 7 subjects), `exp_c_qwen27b_q8/` (Qwen3.5-27B regenerated at Q8_0, JA+EN, self + 4 judges), `regenerated_trajectories/` (the 97 regenerated trajectories and the re-run self-evaluation files).
- Supplement: S8a (build/hashes), S8b (re-run inventory), S22 (generator-version split), S23 (temperature sensitivity), S24 (reciprocal rubric test), S25 (quantization check) added; S1–S5, S9, S11–S14, S17–S21 refreshed; S4 notes that the mixed-effects model is degenerate on the updated records; S12 withdrawn.
- Headline values now: judge strictness 80.4 / 63.5 / 63.1 / 47.7 (JA); GPT–Opus JA disagreement 308/308 GPT-side; residual 5–15pp; two-way CI > 0 in 12/12; permutation BH 11/12, Bonferroni 10/12.
