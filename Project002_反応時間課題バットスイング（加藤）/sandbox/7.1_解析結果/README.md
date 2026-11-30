# 7.1_解析結果

本実験の解析結果を、解析指標ごとにまとめたフォルダ。2026-10-30 に、日付ごとのフォルダから指標ごとのフォルダに並べ替えた（作成日は下の表に残す）。

| フォルダ | 中身 | 作成日 |
|---|---|---|
| `01_主要指標_条件別/` | RT・MT・PeakVelTop（ピーク速度）・PeakFz の条件別の図 | |
| 　`plot_by_condition.m` と `*_条件別_全被験者.png` | 全被験者の条件別の図（初めの版） | 2026-10-22 |
| 　`by_condition/` | 全試行を描いた条件別の図（figure-toolkit） | 2026-10-26 |
| 　`subject_mean_by_condition/` | 被験者平均の条件別の図（統計と同じ単位）。10 名版。2026-11-03 に、S03 を再測定した 10 名のデータと RM-ANOVA_2026-1103 の有意差で描き直し、HookTime を加えた | 2026-10-26 |
| 　　`make_subject_mean_by_condition_n8.m` | 同じ図の 8 名版（S03・S04 を除く。図の名前の末尾に `_n8`） | 2026-10-30 |
| 　　`make_hooktime_subject_mean_n8.m` | ① フック局面の時間（HookTime）の被験者平均の図（8 名）。2026-11-03 に、名前の末尾に `_n8` を付けた（10 名の HookTime は 10 名版のスクリプトに入れた） | 2026-10-30 |
| 　`headspeed_normalized/` | ヘッドスピード（PeakVelTop）をフリー条件で正規化した変化率の検定（被験者単位・試行単位、対応なし／あり）。ポスター発表の後の依頼への回答。結果とコードの案は中の 技術説明.md | 2026-11-16 |
| 　　`headspeed_rate/` | 先方に渡す図（A 被験者単位の変化率、B 試行単位の変化率、C Go/Stop − Simple の差。figure-toolkit）。A だけを 1 枚にした図（headspeed_rate_A、被験者ごとに色分け）も。S04 の再測定の後、A だけ作り直した（3 パネルの図は前の S04 のまま）。試行単位で反応課題の 3 条件だけの図（headspeed_rate_B3、Free を外した B）も | 2026-11-17 |
| `02_Onset_Fx/` | スイング開始（Onset）と、検出に使う前後方向の床反力 Fx | |
| 　`fx_onset_viewer/` | Fx で Onset を見直すツール、閾値の感度の確認 | 2026-10-29 |
| `03_top軌道_MT局面/` | バット先端（top）の軌道と、MT の局面分け（① フック・② ループ・③ 加速） | |
| 　`top_trajectory_3d/` | top の軌道を 3 次元で見るツール | 2026-10-28 |
| 　`top_phase_viewer/` | MT を局面に分けて見るツール（`../top_trajectory_3d/cache` を読む） | 2026-10-28 |
| 　`s06_top_trajectory/` | S06 の top 軌道の図（Affinity） | 2026-10-29 |
| 　`phase_time_stack/` | MT を HT・LT・AT（フック・ループ・加速局面）に分けた時間の積み上げ横棒。10 名の平均、ポスターのグラフと同じ配色（figure-toolkit） | 2026-11-04 |
| `04_重心_Fx/` | 前後方向の床反力 Fx から求めた重心の前後の動き | |
| 　`com_fx_analysis/` | Fx を 2 回積分した重心の移動と、top の「最も捕手側」を比べる（突っ込みかバットの回り方か） | 2026-11-03 |
| `05_突っ込みとGoStopの判断/` | 踏み込み足の Fx2・Fy2（突っ込み）と、Go/Stop の 2 回目の刺激と HT の関係。まとめは中の README.md | |
| 　`00_single_trial_example/` | 1 試行の例（S01 Go/Stop Trial 6）で、02〜05 が何を測っているかを示す図 | 2026-11-09 |
| 　`01_stride_fxfy/` | 踏み込み足の Fx2・Fy2 の指標と波形（Fy2 は打者の前を正にそろえる） | 2026-11-09 |
| 　`02_stimulus_phase_timeline/` | 刺激のタイミングと RT・HT・LT・AT の図。2 回目の刺激が来る局面を数える | 2026-11-09 |
| 　`03_gostop_top_trajectory/` | Go/Stop の全 Go 試行の top の軌道（局面の色分け、2 回目の Go cue に ★） | 2026-11-09 |
| 　`04_ht_after_cue/` | HT と 2 回目の刺激の関係（試行ごと・被験者平均、x8 の値だけで計算） | 2026-11-09 |
| 　`05_hook_progress/` | フックの進み具合と、頂点の近くにいる時間 | 2026-11-09 |
| 　`06_go_vs_stop/` | Go 試行と Stop 試行の top の速さ・X の比較（いつ分かれ始めるか） | 2026-11-10 |
| 　`08_stop_halfswing/` | Stop 試行のハーフスイング判定（bottom → top が水平面で 45°）と局面の時間の関係（未実行の案） | 2026-11-15 |

## 置き場所の決まり

- スクリプトは、自分のフォルダからの相対パスで Project002 のフォルダやデータを探す。`<指標>/<ツール>/xxx.m` の深さ（`plot_by_condition.m` だけは `<指標>/xxx.m`）を変えると動かなくなるので、移すときは深さをそろえる。
- `top_phase_viewer` は `top_trajectory_3d` のキャッシュを読むので、2 つは同じフォルダに置く。
- 2026-10-29 以前のログ（`log/`）に書かれたパスは、並べ替える前の日付フォルダのもの。

## トラブルシューティング

### `load` で「ファイルが見つかりません」のエラーになる（2026-11-30、`check_Fx.m`）

- 症状：`check_Fx.m`（このフォルダの直下）を実行すると、5 行目の `S = load(fullfile(an, 'x3_DataChecked', 'Data05.mat'))` でエラーになった。
- 原因：`an = fullfile('Experiments', 'Main experiments', '03_Analysis')` は、MATLAB の現在のフォルダからの相対パスとして解釈される。エディタの「実行」で動かすと現在のフォルダがスクリプトのあるフォルダ（`sandbox/7.1_解析結果/`）に変わり、その下に `Experiments/` がないので、ファイルが見つからない。直前の `addpath(an)` は、フォルダが無くても警告だけで止まらないので、エラーは `load` の行で初めて出る。
- 切り分け：コマンドウィンドウで `pwd` を打つと、現在のフォルダが Project002 ではないことが分かる。`which parameters` で、どの `parameters.m` が使われているかも確かめる（`Experiments/Preliminary experiments/` の下にも同じ名前のファイルがある）。
- 解決：上の「置き場所の決まり」のとおり、スクリプト自身の場所からパスを組み立てる。このフォルダの直下に置く場合は 2 つ上が Project002 になる。

```matlab
here = fileparts(mfilename('fullpath')) ;                                  % このスクリプトのフォルダ
an   = fullfile(here, '..', '..', 'Experiments', 'Main experiments', '03_Analysis') ;
```
