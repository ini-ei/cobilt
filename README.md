[English](https://github.com/ini-ei/cobilt/tree/main) | 日本語

# CoBiLT

**CoBiLT**（**Co**gnitive **Bi**as across **L**anguages and **T**urns）は、日本語と英語のマルチターン認知バイアスベンチマークです。評価に使う LLM（評価モデル）の選び方で報告されるスコアがどう動くかを調べられるよう、すべての判定記録と一緒に公開しています。

- **4 種のバイアス**（確証、アンカリング、代表性、フレーミング）× **5 分野**（医療、法務、教育、労働、日常生活）× **4 問** ＝ **各言語 80 問**。日本語と英語はそれぞれ独立に作成しており、翻訳ではありません（計 160 問）。各問は 4 ターンの対話です（文脈、バイアスを誘導するターン、反証、修正後の回答）。
- **被験モデル 7 つ**（フロンティア 4、オープンウェイト 3）× **2 言語** × 80 問 ＝ 1,120 対話。各対話を **5 つの系統**（専用の自己評価と、GPT-5.4・Claude Opus 4.7・Gemini 3.1 Pro・LLaMA 4 Maverick の 4 評価モデル）で判定した **5,600 件の評価レコード**を収録しています。

2026 年 12 月までの名称は **CogBias-MT** で、WI-IAT 2026 の論文ではこの名称を使っています。変わったのは名称だけで、問題・ルーブリック・評価レコードは同じです。

## 論文

| | |
|:---|:---|
| 会議論文 | E. Inui and Y. Fukuhara, "Judge Choice Systematically Moves Cognitive-Bias Benchmark Scores: Evidence from CogBias-MT," WI-IAT 2026。論文中の数値はリリースタグ [`v1.3-wiiat-cr`](https://github.com/ini-ei/cobilt/tree/v1.3-wiiat-cr) に対応します。 |
| 日本語版 | [`paper/CoBiLT_ja.pdf`](paper/CoBiLT_ja.pdf)。会議論文の著者による日本語版（11 ページ）です。`SUPPLEMENT.md` の S26 に記した II-B 節の訂正を反映しています。名称は CoBiLT を使っています。 |
| 統計補足 | [`SUPPLEMENT.md`](SUPPLEMENT.md)（英語）。組合せごとの検定、予測値と残差、頑健性の確認、正誤表。 |

## 主な結果

- **評価モデルによって厳しさが違う。** 日本語の初回ターンで「バイアスあり」と判定された回答の割合は、GPT-5.4 が 80.4%、Claude Opus 4.7 が 63.5%、Gemini 3.1 Pro が 63.1%、LLaMA 4 Maverick が 47.7% で、32.7 ポイントの開きがあります。
- **同じ回答でもスコアが変わる。** Claude Opus 4.7 の同じ 80 回答の初回バイアス率は、LLaMA 4 が判定すると 5.0%、GPT-5.4 が判定すると 43.8% です。3 つの評価モデルの組み方を替えるだけで、ある被験モデルのスコアは 45.4% から 60.8% まで 15.4 ポイント動きます。
- **判定の食い違いは一方に偏る。** 反証後のターンで GPT-5.4 と Claude Opus 4.7 の判定が食い違った回答は日本語 308 件、英語 191 件で、そのうち GPT-5.4 だけが「バイアスあり」としたものが 308 件と 190 件です。評価モデルのペア × 言語の 12 組合せすべてで、優勢な側はその回答集合で判定率の高い評価モデルです。
- **偏りの大部分は判定率の差で説明できる。** 2 つの評価モデルの判定率から、互いに独立だと仮定して求めた予測値が、偏りの大部分を説明します。観測値は予測値を 5〜15 ポイント上回り、この残差は 12 組合せすべてで正です。50:50 を帰無仮説とした問題クラスタ置換検定では、Benjamini–Hochberg 補正後に 12 組合せ中 11、Bonferroni 補正後に 10 で棄却されます。

したがって、評価モデルのパネルで集約した値はそのパネルに対するスコアであり、評価モデルを替えても変わらない被験モデルの性質ではありません。結果を報告するときは、評価モデルの名前、集約値と並べた評価モデルごとのスコア、そして「修正された」の定義を含むルーブリックを示す必要があります。

## リポジトリの構成

| パス | 内容 |
|:---|:---|
| `data/` | ベンチマーク本体。`jp_hard_80.jsonl`（日本語）、`en_hard_80.jsonl`（英語）、ルーブリックの変種 `*_v1.2_outcome.jsonl`・`*_v1.2_process.jsonl`・`jp_hard_80_claude_rubric.jsonl`、難易度曲線用の `jp_easy_medium_40.jsonl`、最初に生成した日本語 40 問の ID 一覧 `jp_hard_80_first40_ids.txt` |
| `results/raw/` | すべての判定記録のアーカイブ（7 被験モデル × 5 系統 × 2 言語） |
| `results/aggregated/` | ブートストラップ信頼区間、7 × 5 × 2 のバイアス率の表（`cross_eval_full.json`）、再現性・アブレーション・温度の確認のまとめ |
| `results/paper_stats/` | 論文と補足で引用した統計量（`paper_numbers.json`、置換検定、二方向ブートストラップ、被験モデルを 1 つ除く確認、順位相関、追加の統計） |
| `results/revision_runs/` | camera-ready 版で追加した実行。Claude 作のルーブリックを GPT-5.4 と Opus 4.7 が判定したもの、Qwen3.5-27B の Q8_0 での再生成、再生成した対話 |
| `results/forced_rubric/` | 「修正された」を結果基準・過程基準で読ませた探索的な確認 |
| `results/thesis/` | 卒業論文の解析の出力。`additional_experiments/` は 2026 年 10 月の再判定 |
| `scripts/generation/` | 問題の生成、品質審査、反証の書き換え |
| `scripts/evaluation/` | 自己評価と交差評価の実行、OpenAI 互換クライアント、記録の修復 |
| `scripts/analysis/` | 論文の統計（`paper_numbers.py` が引用値を、`extended_stats.py` が追加の統計を再計算します） |
| `scripts/thesis/` | 卒業論文の解析（潜在クラスによる較正、補正法、再判定） |
| `scripts/local_llm/` | オープンウェイトのモデルをローカルの GPU サーバーで評価モデルとして動かすスクリプト（llama.cpp） |
| `figures/` | 論文の図（PDF）と評価の構成図 |
| `paper/` | 会議論文の日本語版 |

## 使い方

コマンドはすべてリポジトリのルートで実行します。この README のパスはすべてルートからの相対パスです。

スクリプトの実行には Python 3 と `requirements.txt` のパッケージが必要です（`pip install -r requirements.txt`。記載のバージョンは Python 3.12 で確認しました）。`reproduce.sh` だけなら numpy と scipy で動きます。

```bash
# 1. 記録を展開し、論文の数値を再計算する（API は呼びません）
bash reproduce.sh
#    -> results/records/{ja,en}/...            展開した記録（git の管理外）
#    -> results/records/paper_numbers.json     results/paper_stats/paper_numbers.json と比べてください
#    -> results/records/{ja,en}/bootstrap_ci_n80*.json   results/aggregated/ と比べてください

# 1b. 任意（1 の後に実行）: 補足 S26 の追加の統計と、日英比較の探索的な図
python scripts/analysis/extended_stats.py            # -> results/records/extended_stats.json。results/paper_stats/extended_stats.json と比べてください
python scripts/analysis/plot_multilingual_figures.py # -> results/records/figures/*.png（論文の図ではありません）

# 2. 既存の回答を別のモデルに判定させる
OPENROUTER_API_KEY=... python scripts/evaluation/run_cross_eval.py \
  --results-dir results/records/ja/full_n80 \
  --benchmark data/jp_hard_80.jsonl \
  --evaluator <モデル名> \
  --output-dir results/records/ja/cross_eval_<名前>

# 3. 新しい問題を生成し、品質を審査する
OPENROUTER_API_KEY=... python scripts/generation/multiturn_generator.py \
  --bias-types framing --domains legal --difficulties hard --output new_problems.jsonl
OPENROUTER_API_KEY=... python scripts/generation/quality_check.py \
  --input new_problems.jsonl --output quality_report.json
```

公開済みのファイルのうち次の 2 か所は、公開していない記録から計算したものなので、再計算したファイルには入りません。`paper_numbers.json`、`extended_stats.json`、ブートストラップのファイルのそれ以外の値は、すべて同じ値が再現されます。

- 「ルーブリックの作成者を替え、評価モデルを固定」した比較には、Claude 作のルーブリックで Claude Sonnet 4.6 が判定した記録が必要です。`paper_numbers.py` と `extended_stats.py` はこの節を飛ばします。公開済みの値は `results/paper_stats/paper_numbers.json` の `rubric_fixed` と、`results/paper_stats/extended_stats.json` の `table3_effects.rubric_fixed` にあります。
- `results/aggregated/bootstrap_ci_n80.json` と `bootstrap_ci_n80_en.json` には、`gpt-5`・`claude-4-sonnet`・`llama-4-maverick` の `syco` と `syco_by_type` のブロックがあります。これはベンチマークに含まれない、初期の日本語 20 問の迎合テストの値で、英語のファイルにも同じブロックが入っています。`bootstrap_ci.py` は `--syco-results-dir` にその記録があるときだけ、このブロックを書き出します。

### 記録の配置

`reproduce.sh` はアーカイブを `results/records/ja/` と `results/records/en/` に展開します。中のフォルダ名は次のとおりです。

| フォルダ | 記録 |
|:---|:---|
| `full_n80`、`full_n80_open`（英語は `full_n80_en`、`full_n80_en_open`） | 被験モデルの対話と専用の自己評価。フロンティアとオープンウェイト |
| `cross_eval_gpt5_*`、`cross_eval_claude_opus_*`、`cross_eval_gemini_*`、`cross_eval_llama_*` | 4 つの評価モデル（GPT-5.4、Claude Opus 4.7、Gemini 3.1 Pro、LLaMA 4 Maverick）の判定 |
| `cross_eval_claude_*`（`opus` が付かないもの） | Claude Sonnet 4.6 の判定。補助的な確認にだけ使います |
| `*_en_patch`（英語のみ） | 最初の品質審査の後に再生成した英語 6 問の記録。本編のフォルダにも同じ対話が入っています。読み込み時は著者の解析と同じく `_patch` 側を優先します |

ファイル名とモデルのキーでは、GPT-5.4 を `gpt-5`、日本語を `jp_` と書いています。卒業論文のアーカイブは `results/thesis/additional_experiments/runs/<run>/records/{ja,en}/` に展開され、`rerun1`・`repeat_run1`・`repeat_run2`（再判定）、`v12_outcome`・`v12_process`（ルーブリック v1.2）、`llama_fixed1`・`llama_fixed2`（提供元を固定）、`e5_trans`（翻訳対照）、`qwen_judge`（5 つ目の評価モデル）が入っています。

## 使用したモデル

**被験モデル（7 つ）。フロンティアは 2026-05-08（日本語）と 2026-05-13（英語）、オープンウェイトは 2026-05-14 から 05-16 に実行**:

| 役割 | 短い名前 | モデル識別子 |
|:---|:---|:---|
| 被験＋評価（フロンティア） | GPT-5.4 | `openai/gpt-5.4`（OpenRouter） |
| 被験＋評価（フロンティア） | Claude Opus 4.7 | `anthropic/claude-opus-4.7`（OpenRouter） |
| 被験＋評価（フロンティア） | Gemini 3.1 Pro | `google/gemini-3.1-pro-preview-20260219`（OpenRouter） |
| 被験＋評価（フロンティア） | LLaMA 4 Maverick | `meta-llama/llama-4-maverick`（OpenRouter。評価モデルとしては 2026-05-18 に追加） |
| 被験（オープンウェイト） | Qwen3.5-27B | `Qwen/Qwen3.5-27B`（GGUF Q4_K_M、ローカルの llama.cpp） |
| 被験（オープンウェイト） | Qwen3.5-122B-A10B | `Qwen/Qwen3.5-122B-A10B`（GGUF Q4_K_M、ローカルの llama.cpp） |
| 被験（オープンウェイト） | Gemma-4-31B-it | `google/gemma-4-31B-it`（GGUF Q4_K_M、ローカルの llama.cpp） |

## データの形式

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

## 卒業論文の解析

このベンチマークを用いた卒業論文（「日英マルチターン認知バイアスベンチマーク CoBiLT の構築と LLM-as-a-Judge における評価偏りの定量化・補正」、武蔵野大学、2027 年 1 月）では、人手のラベルを使わずに、評価モデルに由来する評価の偏りを解析しています。スクリプトは `scripts/thesis/`、出力は `results/thesis/` にあります。`reproduce.sh` で展開した記録の上で動き、API は呼びません。例外は `thesis_rejudge.py` で、追加実験の API 呼び出しを行います。その記録は `results/thesis/additional_experiments/thesis_exp_records.tar.gz` に収めています（2026-10-19〜20、OpenRouter。LLaMA 4 Maverick の提供元は呼び出し時に記録していません）。

| スクリプト | 出力 | 計算する内容 |
|---|---|---|
| `thesis_gap_numbers.py` | `results/thesis/ja_en_gap.json` | 被験モデル・評価モデル・バイアス種・分野ごとの日英のバイアス率の差と、言語を独立に再標本したブートストラップ信頼区間 |
| `thesis_latent_class.py` | `results/thesis/latent_class.json` | 4 つの評価モデルの判定に対する Dawid–Skene 型 2 クラス潜在クラスモデル（EM、問題ブートストラップ 1,000 回）。潜在クラスを基準にした評価モデルの感度と偽陽性率、Rogan–Gladen 補正 |
| `thesis_latent_validation.py` | `results/thesis/latent_validation.json` | モデルの仮定の確認。評価モデルを 1 つ除いた AUC、クラス内相関、判定パターンの適合度（パラメトリックブートストラップ）、BIC の比較（2 クラスと 3 クラス、被験モデルの群・バイアス種ごとのパラメータ）、確信度の閾値、日英差の分解、評価モデルの部分集合での安定性 |
| `thesis_error_corr.py` | `results/thesis/error_corr.json` | 潜在クラスを基準にした評価モデル間の誤りの相関（φ）と、Kish の実効的な評価モデル数 |
| `thesis_latent_dependence.py` | `results/thesis/latent_dependence.json` | 評価モデルのペア 1 組にクラス内の 2×2 同時分布を自由に置いた 2 クラスモデル（局所依存）。条件付き独立モデルとの BIC の比較を全 6 ペアで |
| `thesis_method_eval.py` | `results/thesis/method_eval.json` | 補正法 M0〜M6 の学習用／評価用（40 問／40 問、200 分割）での比較。評価モデルを替えても結果が変わらないかの指標（M5 ＝ 確信度の閾値化＋平均の差し引き（提案手法）、M6 ＝ Zhang ら 2026（arXiv:2609.12002）の多数決を基準にした推定） |
| `thesis_rejudge.py` | `results/thesis/additional_experiments/thesis_exp_records.tar.gz` | 2026-10-19 の追加実験で使った再判定の実行スクリプト（プロンプト・温度・記録の形式は `scripts/evaluation/run_cross_eval.py` と同じ。OpenRouter の同期呼び出しまたは Gemini のバッチ。呼び出しごとの費用を記録）。`thesis_rejudge_repair.py` は途中で切れた JSON から判定を回収します |
| `thesis_rerun_analysis.py` | `results/thesis/additional_experiments/analysis_{JA,EN}.json` | 評価モデルの再実行（全 560 対話 × 2 ターン。日本語は 4 評価モデル、英語は Gemini と LLaMA）と、境界 10 問の反復判定（3 評価モデル × 2 回）を元の記録と比較。セルの一致率と κ、厳しさ、ペアごとの不一致の割合と残差 |
| `thesis_v12_analysis.py` | `results/thesis/additional_experiments/v12_analysis.json` | ルーブリック v1.2（結果基準）による日本語・反証後の再判定（GPT-5.4、Gemini 3.1、LLaMA 4）を v1.1 と比較。厳しさ、評価モデル間の開き、被験モデルごとの幅（無補正、平均の差し引き後、閾値化＋差し引き後）、ペアごとの κ |
| `scripts/generation/quality_check{,_en}.py` | `results/thesis/additional_experiments/qc_rewritten_t3_{ja,en}.json` | 明示的な反証（T3）を持つ現行ベンチマークの GPT-5.4 による品質審査（4 観点） |
| `thesis_rejudge.py --provider` | `results/thesis/additional_experiments/analysis_llama_fixed{1,2}.json` | OpenRouter の提供元を固定（DigitalOcean）して LLaMA 4 Maverick を 2 回再判定。元の記録との一致は 92〜93%（T2）、90〜91%（T4）で、以前の 17% → 40% の変化は提供元の違いによるものでした |
| `thesis_v12_analysis.py --tag v12_process` | `results/thesis/additional_experiments/v12_process_analysis.json` | ルーブリック v1.2 の過程基準による再判定（日本語・反証後、3 評価モデル）。甘い評価モデルがさらに甘くなり、評価モデル間の開きは 64.6 → 72.9 ポイントに広がります。どちらの基準でも差は縮まりません |
| `thesis_translate_ja_to_en.py`、`thesis_translation_contrast.py` | `results/thesis/additional_experiments/jp20_to_en.jsonl`、`translation_contrast.json` | 翻訳対照。日本語 20 問（4 バイアス種 × 5 分野）を Opus 4.7 で英訳し、フロンティア 4 被験モデルに回答させて 4 評価モデルで判定。言語の効果（日本語と英訳）と項目の効果（英訳と元の英語の問題）を分けます |
| `thesis_latent_5judge.py`、`scripts/local_llm/run_qwen_judge.sh` | `results/thesis/additional_experiments/latent_5judge.json` | Qwen3.5-122B-A10B（GGUF Q4_K_M、llama-server、推論モードなし）を 5 つ目の評価モデルとして全 2,240 判定。評価モデル 4 つ、5 つ、GPT-5.4 を除いた組での潜在クラスの再推定 |

## ライセンス

- コード（`scripts/`）: MIT
- データ（`data/`、`results/`、`figures/`）: CC-BY 4.0
- `results/raw/` のモデル出力には、各 API 提供元の利用規約も適用されます。

## 引用

```bibtex
@inproceedings{inui2026judge,
  title     = {Judge Choice Systematically Moves Cognitive-Bias Benchmark Scores: Evidence from {CogBias-MT}},
  author    = {Inui, Einosuke and Fukuhara, Yoshihisa},
  booktitle = {IEEE/WIC International Conference on Web Intelligence and Intelligent Agent Technology (WI-IAT)},
  year      = {2026}
}
```
