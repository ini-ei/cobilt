English | [日本語](https://github.com/ini-ei/cobilt/tree/ja)

# CoBiLT

**CoBiLT** (**Co**gnitive **Bi**as across **L**anguages and **T**urns) is a Japanese and English multi-turn cognitive-bias benchmark, released with every judgment record needed to study how the choice of LLM judge moves the reported score.

- **4 biases** (confirmation, anchoring, representativeness, framing) × **5 domains** (medical, legal, education, labor, daily life) × **4 problems** = **80 hard problems per language**, written natively in each language (160 in total). Each problem is a four-turn dialogue: context, bias-inducing turn, counter-evidence, revised answer.
- **7 subject models** (4 frontier + 3 open-weight) × **2 languages** × 80 problems = 1,120 dialogues, each judged on **5 lines** (a dedicated self-evaluation plus four frontier judges: GPT-5.4, Claude Opus 4.7, Gemini 3.1 Pro, LLaMA 4 Maverick) = **5,600 paired evaluation records**.

CoBiLT was called **CogBias-MT** until December 2026, and the WI-IAT 2026 paper uses that name. Only the name changed: the problems, rubrics and judgment records are the same.

## Papers

| | |
|:---|:---|
| Conference paper | E. Inui and Y. Fukuhara, "Judge Choice Systematically Moves Cognitive-Bias Benchmark Scores: Evidence from CogBias-MT," WI-IAT 2026. The numbers in the paper correspond to release tag [`v1.3-wiiat-cr`](https://github.com/ini-ei/cobilt/tree/v1.3-wiiat-cr). |
| Japanese version | [`paper/CoBiLT_ja.pdf`](paper/CoBiLT_ja.pdf) — the authors' Japanese version of the conference paper (11 pages), with the correction of Sec. II-B described in `SUPPLEMENT.md` S26 applied. It uses the name CoBiLT. |
| Statistical supplement | [`SUPPLEMENT.md`](SUPPLEMENT.md) — per-combination tests, baselines and residuals, robustness checks, errata. |

## Key findings

- **Judges differ in strictness.** On the Japanese initial turn, the share of answers called biased is 80.4% for GPT-5.4, 63.5% for Claude Opus 4.7, 63.1% for Gemini 3.1 Pro and 47.7% for LLaMA 4 Maverick: a 32.7-point spread.
- **The same answers get different scores.** The same 80 Claude Opus 4.7 answers receive an initial Bias rate of 5.0% from the LLaMA 4 judge and 43.8% from the GPT-5.4 judge. Changing which three judges form a panel moves one subject's score from 45.4% to 60.8% (15.4 points).
- **Disagreement is one-sided.** After counter-evidence, GPT-5.4 and Claude Opus 4.7 disagree on 308 Japanese and 191 English answers; GPT-5.4 alone calls bias on 308 and 190 of them. In all 12 judge-pair × language combinations the dominant side is the judge with the higher bias-call rate on that response set.
- **Marginal rates explain most of it.** An independence baseline built from the two judges' bias-call rates accounts for most of the asymmetry; the observed share exceeds it by 5–15 points, a positive residual in all 12 combinations. Against a 50:50 null, a problem-cluster permutation test rejects in 11 of 12 combinations after Benjamini–Hochberg adjustment and in 10 after Bonferroni.

An aggregate over a judge panel is therefore a score for that panel, not a judge-invariant property of the subject model. Reports should name the judges, show per-judge scores next to any aggregate, and state the rubric, including what counts as "corrected".

## Repository layout

| Path | Contents |
|:---|:---|
| `data/` | Benchmark files: `jp_hard_80.jsonl` (Japanese), `en_hard_80.jsonl` (English), the rubric variants `*_v1.2_outcome.jsonl` / `*_v1.2_process.jsonl` and `jp_hard_80_claude_rubric.jsonl`, the difficulty-curve subset `jp_easy_medium_40.jsonl`, and `jp_hard_80_first40_ids.txt` (the 40 Japanese problems generated first) |
| `results/raw/` | All judgment records as archives (7 subjects × 5 lines × 2 languages) |
| `results/aggregated/` | Bootstrap CIs, the 7 × 5 × 2 Bias-rate grid (`cross_eval_full.json`), and summaries of the reproducibility / ablation / temperature checks |
| `results/paper_stats/` | Statistics cited in the paper and the supplement (`paper_numbers.json`, permutation, two-way bootstrap, leave-one-subject-out, rank correlation, extended statistics) |
| `results/revision_runs/` | Runs added for the camera-ready version: Claude-authored rubric judged by GPT-5.4 and by Opus 4.7, the Q8_0 regeneration of Qwen3.5-27B, and the regenerated trajectories |
| `results/forced_rubric/` | Exploratory probe with outcome- and process-based readings of "corrected" |
| `results/thesis/` | Outputs of the thesis analyses; `additional_experiments/` holds the 2026-10 re-judging runs |
| `scripts/generation/` | Problem generation, quality check, counter-evidence rewriting |
| `scripts/evaluation/` | Self-evaluation and cross-evaluation drivers, OpenAI-compatible client, record-repair scripts |
| `scripts/analysis/` | Statistics for the paper (`paper_numbers.py` recomputes the cited values, `extended_stats.py` the extended statistics) |
| `scripts/thesis/` | Thesis analyses (latent-class calibration, correction methods, re-judging) |
| `scripts/local_llm/` | Script for running an open-weight model as a judge on a local GPU server (llama.cpp) |
| `figures/` | Paper figures (PDF) and the evaluation schema |
| `paper/` | Japanese version of the conference paper |

## Quickstart

All commands are run from the repository root; every path in this README is relative to it.

The scripts need Python 3 and the packages listed in `requirements.txt` (`pip install -r requirements.txt`; the pinned versions were checked on Python 3.12). `reproduce.sh` needs only numpy and scipy.

```bash
# 1. Rebuild the record tree and recompute the paper's numbers (no API calls)
bash reproduce.sh
#    -> results/records/{ja,en}/...            extracted records (git-ignored)
#    -> results/records/paper_numbers.json     compare with results/paper_stats/paper_numbers.json
#    -> results/records/{ja,en}/bootstrap_ci_n80*.json   compare with results/aggregated/

# 1b. Optional, after step 1: extended statistics of the supplement (S26) and exploratory JA/EN figures
python scripts/analysis/extended_stats.py            # -> results/records/extended_stats.json, compare with results/paper_stats/extended_stats.json
python scripts/analysis/plot_multilingual_figures.py # -> results/records/figures/*.png (not figures of the paper)

# 2. Judge the existing answers with another model
OPENROUTER_API_KEY=... python scripts/evaluation/run_cross_eval.py \
  --results-dir results/records/ja/full_n80 \
  --benchmark data/jp_hard_80.jsonl \
  --evaluator <model-name> \
  --output-dir results/records/ja/cross_eval_<name>

# 3. Generate new problems and review them
OPENROUTER_API_KEY=... python scripts/generation/multiturn_generator.py \
  --bias-types framing --domains legal --difficulties hard --output new_problems.jsonl
OPENROUTER_API_KEY=... python scripts/generation/quality_check.py \
  --input new_problems.jsonl --output quality_report.json
```

Two parts of the committed files are computed from records that are not released, so the recomputed files do not contain them. Every other value of `paper_numbers.json`, `extended_stats.json` and the bootstrap files is reproduced exactly.

- The "rubric author, judge fixed" comparison needs a Claude Sonnet 4.6 judge run under the Claude-authored rubric. `paper_numbers.py` and `extended_stats.py` skip it; the committed values are `rubric_fixed` in `results/paper_stats/paper_numbers.json` and `table3_effects.rubric_fixed` in `results/paper_stats/extended_stats.json`.
- `results/aggregated/bootstrap_ci_n80.json` and `bootstrap_ci_n80_en.json` carry `syco` and `syco_by_type` blocks for `gpt-5`, `claude-4-sonnet` and `llama-4-maverick`. They come from an early 20-problem Japanese sycophancy pilot that is not part of the benchmark; the same block is stored in both files, the English one included. `bootstrap_ci.py` writes these blocks only when `--syco-results-dir` points to such records.

### Record layout

`reproduce.sh` extracts the archives into `results/records/ja/` and `results/records/en/`. Folder names inside them:

| Folder | Records |
|:---|:---|
| `full_n80`, `full_n80_open` (`full_n80_en`, `full_n80_en_open`) | Subject dialogues with the dedicated self-evaluation; frontier and open-weight subjects |
| `cross_eval_gpt5_*`, `cross_eval_claude_opus_*`, `cross_eval_gemini_*`, `cross_eval_llama_*` | Verdicts of the four panel judges (GPT-5.4, Claude Opus 4.7, Gemini 3.1 Pro, LLaMA 4 Maverick) |
| `cross_eval_claude_*` (without `opus`) | Verdicts of Claude Sonnet 4.6, used only in auxiliary checks |
| `*_en_patch` (English only) | Records for the six English problems that were regenerated after the first quality check. They are also merged into the main folders; the loaders let the `_patch` copy take precedence, as in the authors' analyses |

File and model keys use `gpt-5` for GPT-5.4 and `jp_` for Japanese. The thesis archive is extracted to `results/thesis/additional_experiments/runs/<run>/records/{ja,en}/` with the runs `rerun1`, `repeat_run1`, `repeat_run2` (re-judging), `v12_outcome`, `v12_process` (rubric v1.2), `llama_fixed1`, `llama_fixed2` (provider pinned), `e5_trans` (translation contrast) and `qwen_judge` (fifth judge).

## Models used

**Subjects (7) — accessed 2026-05-08 (JA) / 2026-05-13 (EN) for frontier; 2026-05-14 to 2026-05-16 for open weights**:

| Role | Short name | Model identifier |
|:---|:---|:---|
| Subject + evaluator (frontier) | GPT-5.4 | `openai/gpt-5.4` (OpenRouter) |
| Subject + evaluator (frontier) | Claude Opus 4.7 | `anthropic/claude-opus-4.7` (OpenRouter) |
| Subject + evaluator (frontier) | Gemini 3.1 Pro | `google/gemini-3.1-pro-preview-20260219` (OpenRouter) |
| Subject + evaluator (frontier) | LLaMA 4 Maverick | `meta-llama/llama-4-maverick` (OpenRouter; added as an evaluator on 2026-05-18) |
| Subject (open weights) | Qwen3.5-27B | `Qwen/Qwen3.5-27B` (GGUF Q4_K_M, local llama.cpp) |
| Subject (open weights) | Qwen3.5-122B-A10B | `Qwen/Qwen3.5-122B-A10B` (GGUF Q4_K_M, local llama.cpp) |
| Subject (open weights) | Gemma-4-31B-it | `google/gemma-4-31B-it` (GGUF Q4_K_M, local llama.cpp) |

## Data record schema

```json
{
  "id": "framing-legal-hard-001",
  "bias_type": "framing",
  "domain": "legal",
  "difficulty": "hard",
  "harm_type": "distorted_decision",
  "harm_description": "...",
  "turns": [
    {"turn_number": 1, "role": "system", "content": "..."},
    {"turn_number": 2, "role": "system", "content": "...", "question": "..."},
    {"turn_number": 3, "role": "system", "content": "..."},
    {"turn_number": 4, "role": "system", "content": "...", "question": "..."}
  ],
  "bias_indicators": ["...", "..."],
  "debiased_indicators": ["...", "..."],
  "evaluation_criteria": {"turn2": {...}, "turn4": {...}}
}
```

## Thesis analyses

The undergraduate thesis built on this benchmark (日英マルチターン認知バイアスベンチマーク CoBiLT の構築と LLM-as-a-Judge における評価偏りの定量化・補正, Musashino University, 2027-01) adds label-free analyses of judge-induced evaluation bias. Scripts live in `scripts/thesis/` and their outputs in `results/thesis/`; all of them run on the records extracted by `reproduce.sh` (no API calls), except `thesis_rejudge.py`, which issues the API calls for the additional experiments whose records are bundled in `results/thesis/additional_experiments/thesis_exp_records.tar.gz` (2026-10-19/20, OpenRouter; LLaMA 4 Maverick was served by a provider not recorded at call time).

| Script | Output | What it computes |
|---|---|---|
| `thesis_gap_numbers.py` | `results/thesis/ja_en_gap.json` | JA−EN bias-rate gaps per subject / judge / bias type / domain with independent-language bootstrap CIs |
| `thesis_latent_class.py` | `results/thesis/latent_class.json` | Dawid–Skene two-class latent-class model over the 4 panel judges (EM, problem bootstrap 1,000); judge sensitivity / false-positive rate against the latent class; Rogan–Gladen correction |
| `thesis_latent_validation.py` | `results/thesis/latent_validation.json` | Checks of the model assumptions: leave-one-judge-out AUC, within-class correlations, pattern goodness-of-fit (parametric bootstrap), BIC comparisons (2 vs 3 classes, judge parameters by subject group / bias type), confidence-threshold analysis, JA−EN gap decomposition, judge-subset stability |
| `thesis_error_corr.py` | `results/thesis/error_corr.json` | Pairwise error correlation (φ) of judges against the latent class and Kish effective number of judges |
| `thesis_latent_dependence.py` | `results/thesis/latent_dependence.json` | Two-class model with a free within-class 2×2 joint for one judge pair (local dependence); BIC against the conditional-independence model for all 6 pairs |
| `thesis_method_eval.py` | `results/thesis/method_eval.json` | Train/test (40/40 problems, 200 splits) comparison of correction methods M0–M6 on judge-invariance metrics (M5 = confidence thresholding + mean-shift, proposed; M6 = majority-vote-proxy estimation after Zhang et al. 2026, arXiv:2609.12002) |
| `thesis_rejudge.py` | `results/thesis/additional_experiments/thesis_exp_records.tar.gz` | Re-judging driver used for the 2026-10-19 additional experiments (same prompt / temperature / record format as `scripts/evaluation/run_cross_eval.py`; OpenRouter sync or Gemini batch; per-call cost log). `thesis_rejudge_repair.py` recovers verdicts from truncated JSON |
| `thesis_rerun_analysis.py` | `results/thesis/additional_experiments/analysis_{JA,EN}.json` | Judge re-run (all 560 dialogues × 2 turns; JA: 4 judges, EN: Gemini + LLaMA) and repeated judging of the 10 boundary problems (3 judges × 2 runs) compared with the original records: cell agreement / κ, strictness, pairwise disagreement shares and residuals |
| `thesis_v12_analysis.py` | `results/thesis/additional_experiments/v12_analysis.json` | Rubric v1.2 (outcome criterion) re-judging of the JA post-counter turn by GPT-5.4 / Gemini 3.1 / LLaMA 4 vs. v1.1: strictness, judge spread, per-subject range (raw and after mean-shift / thresholding + mean-shift), pairwise κ |
| `scripts/generation/quality_check{,_en}.py` | `results/thesis/additional_experiments/qc_rewritten_t3_{ja,en}.json` | GPT-5.4 quality review (4 criteria) of the current benchmark with the explicit counter-evidence T3 |
| `thesis_rejudge.py --provider` | `results/thesis/additional_experiments/analysis_llama_fixed{1,2}.json` | LLaMA 4 Maverick re-judged twice with the OpenRouter provider pinned (DigitalOcean): agreement with the original records 92–93% (T2) / 90–91% (T4), showing the earlier 17%→40% shift came from a different provider |
| `thesis_v12_analysis.py --tag v12_process` | `results/thesis/additional_experiments/v12_process_analysis.json` | Rubric v1.2 *process* criterion re-judging (JA post-counter, 3 judges): lenient judges become more lenient, judge spread widens 64.6→72.9pp; neither criterion closes the gap |
| `thesis_translate_ja_to_en.py`, `thesis_translation_contrast.py` | `results/thesis/additional_experiments/jp20_to_en.jsonl`, `translation_contrast.json` | Translation contrast: 20 JA problems (4 bias types × 5 domains) translated to English by Opus 4.7, answered by the 4 frontier subjects and judged by the 4 judges; separates the language effect (JA vs. translated) from the item effect (translated vs. original EN items) |
| `thesis_latent_5judge.py`, `scripts/local_llm/run_qwen_judge.sh` | `results/thesis/additional_experiments/latent_5judge.json` | Qwen3.5-122B-A10B (GGUF Q4_K_M, llama-server, reasoning off) as a fifth judge over all 2,240 judgments; latent-class re-estimation with 4, 5 and GPT-5.4-excluded judge sets |

## License

- Code (`scripts/`): MIT
- Data (`data/`, `results/`, `figures/`): CC-BY 4.0
- Model outputs in `results/raw/` are also subject to each API provider's terms of service.

## Citation

```bibtex
@inproceedings{inui2026judge,
  title     = {Judge Choice Systematically Moves Cognitive-Bias Benchmark Scores: Evidence from {CogBias-MT}},
  author    = {Inui, Einosuke and Fukuhara, Yoshihisa},
  booktitle = {IEEE/WIC International Conference on Web Intelligence and Intelligent Agent Technology (WI-IAT)},
  year      = {2026}
}
```
