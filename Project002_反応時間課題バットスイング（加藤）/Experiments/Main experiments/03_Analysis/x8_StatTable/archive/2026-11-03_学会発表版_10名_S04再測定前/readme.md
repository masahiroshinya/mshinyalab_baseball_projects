# 2026-11-03 の版（10 名、S04 再測定前）：学会発表で使ったデータ

次の発表のグラフ・数値は、すべてこの版。

- 2026 バイオメカニクス学会のポスター（`Manuscript/03_2026箱根合宿/02_ポスター/2026＿バイメカ学会_ポスター_ver.02`）
- 2026 野球学会のポスター（`Manuscript/04_2026野球学会/02_ポスター/`）
- 修士論文中間発表のスライド（`Manuscript/05_修士論文/03_中間発表資料/`）

## この版の特徴

- 10 名（S01〜S10）。S03 は再測定後（2026-11-03）、S04 は**再測定前**の旧データ
- x8 の出力。git のコミット 5aa081a の時点のもの（StatTable.mat は `Manuscript/05_修士論文/03_中間発表資料/Figure/phase_time_stack_slide/StatTable_2026-11-03.mat` と同一）
- 今の x8 の出力（S04 を 2026-11-16 に再測定した後）とは、平均が少し違う（例：MT の Free 721 → 724 ms）

## ファイル

| ファイル | 内容 |
|---|---|
| StatTable.mat | TrialTable・SubjectTable（git 5aa081a から取り出した） |
| stat_table_trial.csv | 1 行 1 試行（同） |
| stat_table_subject.csv | 1 行 1 被験者×条件（同） |
| stat_table_subject_wide.csv | JASP の RM-ANOVA 用、1 行 1 被験者（同） |
| RM-ANOVA_2026-1103.jasp | 上の wide.csv での RM-ANOVA（7 指標）。git dcde045 の stat_table_subject_wide.jasp を取り出した |
| stat_table_subject_wide.pdf | 上の JASP の結果の PDF |
| RM-ANOVA_2026-1103_結果まとめ.md | 結果の整理（発表の有意差はこれによる） |

LT + AT（LoopAccelTime_ms）の列はこの版にはない（2026-12-02 に x8 に加えた）。
