# top マーカーの軌跡を、動作開始（Onset）を起点に描くツール（技術説明）

作成：2026-12-03　加藤 和太郎（student）、Claude Code

2026-12-10：`sandbox_new/002_top軌跡/` の直下から `sandbox_new/002_top軌跡/01_正規化前/` に移した。コードの `projectFolder` の行を 1 段深くした（下のコードは変更後のもの）

## 1. 目的

バット先端（top マーカー）の軌跡を、**動作開始（Onset）を起点**にして描き、被験者ごとに条件を見比べる。

[スイング速度ピーク基準の版](技術説明_PeakVelTop基準.md)と同じ形のツールで、起点だけを動作開始にしたもの。2 つを見比べると、条件の違いが動作の始まり（HT）にあるのか、終わり（AT）にあるのかが分かりやすい。

平面図（[一括出力](技術説明_平面図一括出力.md)の `output/SNN/`）から読み取ったことと、次に確かめることは [7 節](#7-図の読み取り定性的な観察2026-12-04)にまとめた。

## 2. ピーク基準の版・前の版との違い

|                            | 前の版（[top_trajectory_3d](../../../sandbox/7.1_解析結果/03_top軌道_MT局面/top_trajectory_3d/技術説明.md)） | ピーク基準の版                                         | この版（Onset 基準）                                                                  |
| -------------------------- | -------------------------------------------------------------------------------------------------------- | ------------------------------------------------------ | ------------------------------------------------------------------------------------- |
| 時間の 0                   | 動作開始                                                                                                 | スイング速度ピーク                                     | 動作開始                                                                              |
| 空間の原点（そろえるとき） | 動作開始の位置                                                                                           | ピークの位置                                           | 動作開始の位置                                                                        |
| 抜き出す区間               | 動作開始 〜 ピーク + 0.1 s（試行で長さが違う）                                                           | ピーク − 1.2 s 〜 ピーク + 0.1 s                      | 動作開始 〜 動作開始 + 1.3 s（全試行で同じ長さ）。描くのは各試行のピーク + 0.1 s まで |
| 条件平均                   | 動作開始 〜 ピークを 0〜100% に時間正規化                                                                | ピークからの実時間で平均                               | **局面ごとに時間正規化**して平均（3 節）                                        |
| 図                         | 3 次元の軌跡だけ                                                                                         | 3 次元と X–Z 平面を別々のツール                       | 同じ（3 次元と X–Z 平面を別々のツール）                                              |
| 印                         | ピークだけ                                                                                               | ○ 動作開始・▲ フック頂点・● ループ最深点・星 ピーク | 同じ                                                                                  |
| 試行                       | S03・S04 は除外基準に引っかかった試行を全部外した                                                        | x8 の除外に従う（450 試行）                            | 同じ                                                                                  |

## 3. データと計算

- **試行・座標**：ピーク基準の版と同じ（x8 の Go 試行で `MT_ms` と `HookTime_ms` が NaN でない 450 試行。x3 の top に m3 と同じ前処理）
- **局面の時点**：x8 の値から、動作開始から順に足していく（ピーク基準の版はピークから引いていく。理由は[ピーク基準の版の 3 節](技術説明_PeakVelTop基準.md)と同じ）
  - 動作開始 ＝ `SwingOnsetForce`（床反力のサンプル番号、1000 Hz）をマーカーのフレーム番号（250 Hz）に直した時点（m3 と同じ）
  - フック頂点 ＝ 動作開始 + HT
  - ループ最深点 ＝ フック頂点 + LT
  - ピーク ＝ ループ最深点 + AT（x8 の `TPeakVelTop` と合わないときは注意を出す。450 試行すべてで合った）
- **条件平均**：局面ごとに時間を正規化して平均する
  1. 選んだ試行の、動作開始・フック頂点・ループ最深点・ピーク・ピーク + 0.1 s の時点を平均する（平均の時点）
  2. 各試行の時間を、この 5 つの時点が平均の時点に重なるように、区間ごとに線形に伸び縮みさせる
  3. 同じ時刻の座標を平均する。局面の印は、平均の時点に打つ

### 平均を局面ごとの正規化にした理由

初めは、ピーク基準の版と同じく**動作開始からの実時間**で平均した。すると、試行の軌跡はどれも同じ形なのに、平均の軌跡はループが小さくつぶれた（S06 の X–Z 平面で確認）。

原因は、同じ条件の中でも HT の長さが試行ごとに大きく違うこと。S06 では、HT の最短と最長の差は 1 条件の中で 72〜148 ms（SD 24〜55 ms）あった。LT は SD 4〜8 ms、AT は SD 2〜3 ms しかない。動作開始からの同じ時刻でも、ある試行はまだフックの途中、別の試行はもうループに入っている。違う局面の位置を平均するので、形がくずれる。ピーク基準の版では、ピーク付近（AT・LT）の長さの違いが小さいので、目立たなかった（動作開始の近くは、ピーク基準の版でも同じ理由でぼやける）。

局面ごとに正規化すると、フック頂点・ループ最深点・ピークがすべての試行でそろうので、平均の軌跡が試行と同じ形になる。前の版の「0〜100% の正規化」は動作開始とピークの 2 点だけをそろえる方法で、これを 5 点に増やしたもの。時間軸は平均の時点の長さになるので、各局面の長さ（ms）は平均の HT・LT・AT のまま残る。

時間はマーカーのフレーム（250 Hz）で、4 ms 刻み。

## 4. 確かめたこと（2026-12-03、MATLAB R2026a、プロジェクト外の作業用フォルダで実行）

- 450 試行を抜き出した。窓（動作開始 + 1.3 s）の外にピーク + 0.1 s が出る試行、NaN が残る試行はなかった
- 足し算で求めたピークが、450 試行すべてで x8 の `TPeakVelTop` と一致した
- ▲ ● が、軌跡の X の最大（動作開始〜ループ最深点）・最小（動作開始〜ピーク）と全試行で一致した
- S06 で、3 次元・X–Z 平面の両方のツールの、試行の表示と平均だけの表示を確かめた。局面ごとの正規化にしたあと、平均の軌跡が試行と同じ形になった

## 5. 使い方

1. 6 節の 3 つのコードを、このフォルダの `code/` に保存する（ピーク基準の版のコードと同じ場所。名前が違うので並べて置ける）
2. MATLAB の現在のフォルダを `code/` にして、`top_trajectory_onset_3d`（3 次元）か `top_trajectory_onset_xz`（X–Z 平面）を実行する。どちらも `load_top_onset` でデータを読む。初回は x3 を読むので時間がかかる。キャッシュは `code/cache/top_onset_cache.mat`（ピーク基準の版とは別のファイル）
3. 左で被験者・条件・表示を選ぶ。3 次元の図はマウスで回せる。「図を保存」で画面全体を `output/` に PNG で保存する（ファイル名は `top_trajectory_onset_3d_SNN_<日時>.png` など）

x8 の StatTable.mat が新しくなったときや、`WinSec`・`PostSec`（`load_top_onset.m` の設定）を変えたときは、キャッシュを自動で作り直す。x3 だけを作り直したときは、`code/cache/top_onset_cache.mat` を消してから実行する。

### 見るときの注意

- 3 次元の図：被験者によって Y の向きが逆（打席の左右）。被験者をまたいで重ねない
- X–Z 平面：横から見た図なので、Y の動きは見えない
- 平均の線の時間軸は、局面ごとに伸び縮みさせたもの。平均の線の上の点は、ある実時間での位置ではなく、「局面の中で同じ割合まで進んだ時点」の位置の平均

## 6. コード

| ファイル                      | 役割                                                                                                               |
| ----------------------------- | ------------------------------------------------------------------------------------------------------------------ |
| `load_top_onset.m`          | データの抜き出しとキャッシュ（3 節）。2 つのツールで共通                                                           |
| `top_trajectory_onset_3d.m` | 3 次元の軌跡を描く画面                                                                                             |
| `top_trajectory_onset_xz.m` | X–Z 平面の軌跡を描く画面。3d との違いは、`plot3` を `plot`（X と Z だけ）にし、視点の回転をなくしたところだけ |

ピーク基準の版（`top_trajectory_peak_3d.m` など）との違いは、`load_top_peak` → `load_top_onset`、原点にする位置（`iPeak` → `iOnset`）、各試行を描く区間（`1:Traj(k).IEnd`）、`meanTrajectory`（局面ごとの正規化）だけ。

### 6.1 load_top_onset.m

```matlab
function Traj = load_top_onset()
% load_top_onset.m
%
% top マーカーの軌跡を、動作開始（Onset）を起点に抜き出して返す。
% top_trajectory_onset_3d.m と top_trajectory_onset_xz.m が共通で使う。
% （スイング速度ピークを起点にする版は load_top_peak.m）
%
% データ：
%   試行の選別と時刻   x8_StatTable/StatTable.mat の TrialTable
%                      （Go 試行で、x8 の除外のあと MT と局面の時間が NaN でない試行）
%   top の座標         x3_DataChecked/DataNN.mat の DataArray(Trial, 条件).Markers.top
%                      （m3 と同じ前処理：NaN の線形補間 → 30 Hz 2 次 Butterworth の filtfilt）
%   抜き出す区間       動作開始 〜 動作開始 + WinSec（全試行で同じ長さ）
%   局面の時点         x8 の時間から求める：動作開始 = SwingOnsetForce をマーカーのフレームに直した時点、
%                      フック頂点 = 動作開始 + HT、ループ最深点 = フック頂点 + LT、ピーク = ループ最深点 + AT
%                      （m3_analyze_single_trial と同じフレーム）
%
% 抜き出した軌跡は cache/ に保存し、2 回目からはそれを読む。
% x8 の StatTable.mat が新しくなったとき、WinSec・PostSec を変えたときは、自動で作り直す。
%
% 2026-12-03

%% 設定
WinSec  = 1.30 ;   % 動作開始から抜き出す長さ [s]（MT の最大 約 1.1 s + PostSec より長く）
PostSec = 0.10 ;   % ピークより後に描く長さ [s]
ConditionNameArray = {'free', 'simple', 'gonogo', 'gostop'} ;   % x3 の DataArray の列の並び

scriptFolder   = fileparts(mfilename('fullpath')) ;
projectFolder  = fullfile(scriptFolder, '..', '..', '..', '..') ;   % code → 01_正規化前 → 002_top軌跡 → sandbox_new → Project002
analysisFolder = fullfile(projectFolder, 'Experiments', 'Main experiments', '03_Analysis') ;
statPath       = fullfile(analysisFolder, 'x8_StatTable', 'StatTable.mat') ;
cacheFolder    = fullfile(scriptFolder, 'cache') ;
cachePath      = fullfile(cacheFolder, 'top_onset_cache.mat') ;

%% キャッシュがあり、設定と x8 が同じなら読む
statInfo = dir(statPath) ;
if exist(cachePath, 'file')
    C = load(cachePath) ;
    if C.WinSec == WinSec && C.PostSec == PostSec && C.StatDatenum == statInfo.datenum
        Traj = C.Traj ;
        fprintf('キャッシュを読みました：%d 試行\n', numel(Traj)) ;
        return
    end
    fprintf('設定か x8 が変わったので、キャッシュを作り直します\n') ;
end

%% 抜き出してキャッシュに保存する
Traj = extractTrajectories(analysisFolder, statPath, ConditionNameArray, WinSec, PostSec) ;
StatDatenum = statInfo.datenum ;
if ~exist(cacheFolder, 'dir'), mkdir(cacheFolder) ; end
save(cachePath, 'Traj', 'WinSec', 'PostSec', 'StatDatenum') ;
fprintf('キャッシュを保存しました：%d 試行\n', numel(Traj)) ;
end


%% ローカル関数
function Traj = extractTrajectories(analysisFolder, statPath, ConditionNameArray, WinSec, PostSec)
% x8 で残った Go 試行について、x3 の top 座標から 動作開始 〜 動作開始 + WinSec を抜き出す

addpath(analysisFolder) ;   % parameters.m
Prm = parameters ;

load(statPath, 'TrialTable') ;
T = TrialTable(TrialTable.IsGo & ~isnan(TrialTable.MT_ms) & ~isnan(TrialTable.HookTime_ms), :) ;

Traj = struct('Subject', {}, 'Condition', {}, 'Trial', {}, 'Fs', {}, 'T', {}, 'XYZ', {}, 'IEvent', {}, 'IEnd', {}) ;

for iSubject = unique(T.Subject)'
    fprintf('S%02d の x3 を読み込み中...\n', iSubject) ;
    S  = load(fullfile(analysisFolder, 'x3_DataChecked', sprintf('Data%02d.mat', iSubject)), 'DataArray') ;
    Ts = T(T.Subject == iSubject, :) ;

    for r = 1:height(Ts)
        iCondition = find(strcmp(ConditionNameArray, Ts.Condition(r))) ;
        Data = S.DataArray(Ts.Trial(r), iCondition) ;
        fs   = Data.FrameRate ;

        % m3_analyze_single_trial と同じ前処理（NaN の線形補間 → filtfilt）
        x = Data.Markers.(Prm.Excl.TopMarkerName) ;
        t = (1:size(x,1))' ;
        for col = 1:3
            nanIdx = isnan(x(:,col)) ;
            if any(nanIdx) && any(~nanIdx)
                x(nanIdx,col) = interp1(t(~nanIdx), x(~nanIdx,col), t(nanIdx), 'linear', 'extrap') ;
            end
        end
        [b, a] = butter(2, Prm.Fc/(fs/2)) ;
        x = filtfilt(b, a, x) / 1000 ;   % [m]

        % 局面の時点（試行の先頭からのフレーム番号）
        %   動作開始は床反力（アナログ）のサンプル番号なので、マーカーのフレーム番号に直す（m3 と同じ）
        iOnsetAbs = max(1, round(Ts.SwingOnsetForce(r) / Data.AnalogFs * fs)) ;
        iHookAbs  = iOnsetAbs + round(Ts.HookTime_ms(r)   / 1000 * fs) ;
        iLoopAbs  = iHookAbs  + round(Ts.LoopTime_ms(r)   / 1000 * fs) ;
        iPeakAbs  = iLoopAbs  + round(Ts.AccelTime_ms(r)  / 1000 * fs) ;
        if iPeakAbs ~= Ts.TPeakVelTop(r)   % x8 のピークのフレームと合うかを確かめる
            fprintf(2, '  （注意）S%02d %s Trial %d：求めたピーク %d が x8 の TPeakVelTop %d と違います\n', ...
                iSubject, Ts.Condition(r), Ts.Trial(r), iPeakAbs, Ts.TPeakVelTop(r)) ;
        end

        % 窓：動作開始 〜 動作開始 + WinSec（試行の外は NaN）
        nWin  = round(WinSec  * fs) ;
        nPost = round(PostSec * fs) ;
        iWin  = iOnsetAbs + (0:nWin)' ;
        valid = iWin >= 1 & iWin <= size(x,1) ;
        XYZ   = nan(numel(iWin), 3) ;
        XYZ(valid,:) = x(iWin(valid),:) ;
        IEvent = [iOnsetAbs iHookAbs iLoopAbs iPeakAbs] - iOnsetAbs + 1 ;   % 窓の中の位置
        IEnd   = IEvent(4) + nPost ;                                        % 描く区間の終わり
        if IEnd > numel(iWin)
            fprintf(2, '  （注意）S%02d %s Trial %d：ピーク + PostSec が窓の外（MT + PostSec > WinSec）なので飛ばします\n', ...
                iSubject, Ts.Condition(r), Ts.Trial(r)) ;
            continue
        end

        Traj(end+1).Subject = iSubject ; %#ok<AGROW>
        Traj(end).Condition = char(Ts.Condition(r)) ;
        Traj(end).Trial     = Ts.Trial(r) ;
        Traj(end).Fs        = fs ;
        Traj(end).T         = (0:nWin)' / fs ;   % 動作開始からの時間 [s]
        Traj(end).XYZ       = XYZ ;
        Traj(end).IEvent    = IEvent ;   % [動作開始 フック頂点 ループ最深点 ピーク]
        Traj(end).IEnd      = IEnd ;     % ピーク + PostSec
    end
    clear S
end
end
```

### 6.2 top_trajectory_onset_3d.m

```matlab
function top_trajectory_onset_3d()
% top_trajectory_onset_3d.m
%
% バット先端（top マーカー）の軌跡を、動作開始（Onset）を起点にして 3 次元で描き、
% 被験者ごとに条件を出し入れして見比べるツール。
% 打席の左右で軌跡の向きが逆になるので、被験者は 1 名ずつ選ぶ。
% データの抜き出しは load_top_onset.m（top_trajectory_onset_xz.m と共通。スイング速度ピークを起点にする版は top_trajectory_peak_3d.m）。
%
% 使い方：code フォルダで top_trajectory_onset_3d を実行する。
%
% 2026-12-03

%% 設定
ConditionNameArray = {'free', 'simple', 'gonogo', 'gostop'} ;
ConditionLabel     = {'Free', 'Simple', 'Go/No-go', 'Go/Stop'} ;
ConditionColor     = [0.40 0.40 0.40 ;    % free    灰
                      0.00 0.45 0.70 ;    % simple  青
                      0.90 0.62 0.00 ;    % gonogo  橙
                      0.80 0.20 0.20] ;   % gostop  赤
EventMarker = {'o', '^', 'o', 'p'} ;      % 動作開始（白抜き）・フック頂点・ループ最深点・ピーク

scriptFolder = fileparts(mfilename('fullpath')) ;
outFolder    = fullfile(scriptFolder, '..', 'output') ;

%% データ
Traj = load_top_onset() ;
SubjectArray = unique([Traj.Subject]) ;
nCondition   = numel(ConditionNameArray) ;
tAxis        = Traj(1).T ;              % 動作開始からの時間 [s]（全試行で同じ）
iOnset       = find(tAxis == 0) ;       % 窓の中での動作開始の位置（全試行で同じ = 1）
PostSec      = (Traj(1).IEnd - Traj(1).IEvent(4)) / Traj(1).Fs ;   % ピークの後に描く長さ [s]

%% 画面を作る
fig = uifigure('Name', 'top trajectory 3D（Onset 基準）', 'Position', [100 80 1150 750]) ;
gl  = uigridlayout(fig, [1 2]) ;
gl.ColumnWidth = {240, '1x'} ;

% ---- 左：操作パネル ----
pl = uigridlayout(gl, [13 1]) ;
pl.RowHeight = {20, '1x', 20, 22, 22, 22, 22, 20, 22, 22, 22, 22, 30} ;

uilabel(pl, 'Text', '被験者', 'FontWeight', 'bold') ;
subjItems = arrayfun(@(s) sprintf('S%02d', s), SubjectArray, 'UniformOutput', false) ;
lbSubject = uilistbox(pl, 'Items', subjItems, 'ItemsData', SubjectArray, ...
    'Value', SubjectArray(1), 'ValueChangedFcn', @(~,~) redraw()) ;

uilabel(pl, 'Text', '条件', 'FontWeight', 'bold') ;
cbCondition = gobjects(1, nCondition) ;
for ic = 1:nCondition
    cbCondition(ic) = uicheckbox(pl, 'Text', ConditionLabel{ic}, 'Value', true, ...
        'FontColor', ConditionColor(ic,:), 'FontWeight', 'bold', 'ValueChangedFcn', @(~,~) redraw()) ;
end

uilabel(pl, 'Text', '表示', 'FontWeight', 'bold') ;
cbAlign    = uicheckbox(pl, 'Text', '動作開始の位置を原点にそろえる', 'Value', true, ...
    'ValueChangedFcn', @(~,~) redraw()) ;
cbEvent    = uicheckbox(pl, 'Text', '局面の印を描く', 'Value', true, ...
    'ValueChangedFcn', @(~,~) redraw()) ;
cbMean     = uicheckbox(pl, 'Text', '条件平均を太線で重ねる', 'Value', false, ...
    'ValueChangedFcn', @(~,~) redraw()) ;
cbMeanOnly = uicheckbox(pl, 'Text', '平均だけを描く（試行を隠す）', 'Value', false, ...
    'ValueChangedFcn', @(~,~) redraw()) ;
uibutton(pl, 'Text', '図を保存（PNG）', 'ButtonPushedFcn', @(~,~) saveFigure()) ;

% ---- 右：3 次元の軸 ----
ax = uiaxes(gl) ;
view(ax, 3) ;
rotate3d(ax, 'on') ;

redraw() ;

%% 入れ子関数（画面の操作で呼ばれる）
    function redraw()
        [az, el] = view(ax) ;   % 回した視点を保つ
        cla(ax) ; hold(ax, 'on') ; grid(ax, 'on') ;
        selSubject   = lbSubject.Value ;
        legendHandle = gobjects(0) ;
        legendText   = {} ;

        for jc = 1:nCondition
            if ~cbCondition(jc).Value, continue, end
            idx = find([Traj.Subject] == selSubject & strcmp({Traj.Condition}, ConditionNameArray{jc})) ;
            col = ConditionColor(jc,:) ;
            legendHandle(end+1) = plot3(ax, NaN, NaN, NaN, '-', 'Color', col, 'LineWidth', 2) ; %#ok<AGROW>
            legendText{end+1}   = sprintf('%s（%d 試行）', ConditionLabel{jc}, numel(idx)) ; %#ok<AGROW>
            if isempty(idx), continue, end

            % 各試行：動作開始 〜 ピーク + PostSec
            if ~cbMeanOnly.Value
                for k = idx
                    P = shapeTrajectory(k) ;
                    r = 1:Traj(k).IEnd ;
                    plot3(ax, P(r,1), P(r,2), P(r,3), '-', 'Color', [col 0.35], 'LineWidth', 0.8) ;
                    if cbEvent.Value, drawEvents(P, Traj(k).IEvent, col, 4) ; end
                end
            end

            % 条件平均：局面ごとに時間を正規化して平均し、動作開始 〜 平均のピーク + PostSec を描く
            if cbMean.Value || cbMeanOnly.Value
                [Pm, iEvMean, iEndMean] = meanTrajectory(idx) ;
                r = 1:iEndMean ;
                plot3(ax, Pm(r,1), Pm(r,2), Pm(r,3), '-', 'Color', col, 'LineWidth', 3) ;
                if cbEvent.Value, drawEvents(Pm, iEvMean, col, 8) ; end
            end
        end

        axis(ax, 'equal') ;
        xlabel(ax, 'X：投手方向 (m)') ;
        ylabel(ax, 'Y (m)') ;
        zlabel(ax, 'Z：鉛直 (m)') ;
        if cbAlign.Value
            originText = '動作開始の位置を原点' ;
        else
            originText = '実験室の座標' ;
        end
        title(ax, {sprintf('被験者 S%02d（%s）', selSubject, originText), ...
            sprintf('線：動作開始 → ピーク + %.2f s', PostSec), ...
            '○ 動作開始　▲ フック頂点　● ループ最深点　星 ピーク'}, 'FontWeight', 'normal') ;
        legend(ax, legendHandle, legendText, 'Location', 'northeastoutside') ;
        view(ax, az, el) ;
    end

    function P = shapeTrajectory(k)
        % 表示の設定（動作開始の位置を原点にそろえるか）に合わせて 1 試行の軌跡を変換する
        P = Traj(k).XYZ ;
        if cbAlign.Value, P = P - P(iOnset,:) ; end
    end

    function [Pm, iEvMean, iEndMean] = meanTrajectory(idx)
        % 局面ごとに時間を正規化して平均する。
        % 各試行の 動作開始・フック頂点・ループ最深点・ピーク・ピーク + PostSec を、
        % 選んだ試行の平均の時点に合わせて区間ごとに線形に伸び縮みさせ、同じ時刻の座標を平均する。
        % （動作開始からの実時間でそのまま平均すると、HT の長さが試行で違うため局面がずれ、軌跡がつぶれる）
        Ev       = vertcat(Traj(idx).IEvent) ;
        nPost    = Traj(idx(1)).IEnd - Traj(idx(1)).IEvent(4) ;
        iEvMean  = round(mean(Ev, 1)) ;
        iEndMean = iEvMean(4) + nPost ;
        tau      = (1:iEndMean)' ;   % 平均の時間軸（窓の中の位置）
        P3 = zeros(iEndMean, 3, numel(idx)) ;
        for j = 1:numel(idx)
            Q  = shapeTrajectory(idx(j)) ;
            tq = interp1([iEvMean iEndMean], [Ev(j,:) Ev(j,4) + nPost], tau) ;   % 平均の時刻 → この試行の時刻
            P3(:,:,j) = interp1((1:size(Q,1))', Q, tq) ;
        end
        Pm = mean(P3, 3) ;
    end

    function drawEvents(P, iEv, col, ms)
        % ○ 動作開始・▲ フック頂点・● ループ最深点・★ ピーク
        for e = 1:4
            if e == 1, face = 'w' ; else, face = col ; end   % 動作開始は白抜き
            plot3(ax, P(iEv(e),1), P(iEv(e),2), P(iEv(e),3), EventMarker{e}, 'MarkerSize', ms, ...
                'MarkerFaceColor', face, 'MarkerEdgeColor', col) ;
        end
    end

    function saveFigure()
        if ~exist(outFolder, 'dir'), mkdir(outFolder) ; end
        base = sprintf('top_trajectory_onset_3d_S%02d_%s', lbSubject.Value, char(datetime('now', 'Format', 'yyyyMMdd_HHmmss'))) ;
        exportapp(fig, fullfile(outFolder, [base '.png'])) ;
        uialert(fig, sprintf('%s に保存しました', fullfile(outFolder, [base '.png'])), '保存', 'Icon', 'success') ;
    end

end
```

### 6.3 top_trajectory_onset_xz.m

```matlab
function top_trajectory_onset_xz()
% top_trajectory_onset_xz.m
%
% バット先端（top マーカー）の軌跡を、動作開始（Onset）を起点にして X–Z 平面（横から見た図）に描き、
% 被験者ごとに条件を出し入れして見比べるツール。
% 被験者は 1 名ずつ選ぶ。
% データの抜き出しは load_top_onset.m（top_trajectory_onset_3d.m と共通。スイング速度ピークを起点にする版は top_trajectory_peak_xz.m）。
%
% 使い方：code フォルダで top_trajectory_onset_xz を実行する。
%
% 2026-12-03

%% 設定
ConditionNameArray = {'free', 'simple', 'gonogo', 'gostop'} ;
ConditionLabel     = {'Free', 'Simple', 'Go/No-go', 'Go/Stop'} ;
ConditionColor     = [0.40 0.40 0.40 ;    % free    灰
                      0.00 0.45 0.70 ;    % simple  青
                      0.90 0.62 0.00 ;    % gonogo  橙
                      0.80 0.20 0.20] ;   % gostop  赤
EventMarker = {'o', '^', 'o', 'p'} ;      % 動作開始（白抜き）・フック頂点・ループ最深点・ピーク

scriptFolder = fileparts(mfilename('fullpath')) ;
outFolder    = fullfile(scriptFolder, '..', 'output') ;

%% データ
Traj = load_top_onset() ;
SubjectArray = unique([Traj.Subject]) ;
nCondition   = numel(ConditionNameArray) ;
tAxis        = Traj(1).T ;              % 動作開始からの時間 [s]（全試行で同じ）
iOnset       = find(tAxis == 0) ;       % 窓の中での動作開始の位置（全試行で同じ = 1）
PostSec      = (Traj(1).IEnd - Traj(1).IEvent(4)) / Traj(1).Fs ;   % ピークの後に描く長さ [s]

%% 画面を作る
fig = uifigure('Name', 'top trajectory X-Z（Onset 基準）', 'Position', [100 80 1150 750]) ;
gl  = uigridlayout(fig, [1 2]) ;
gl.ColumnWidth = {240, '1x'} ;

% ---- 左：操作パネル ----
pl = uigridlayout(gl, [13 1]) ;
pl.RowHeight = {20, '1x', 20, 22, 22, 22, 22, 20, 22, 22, 22, 22, 30} ;

uilabel(pl, 'Text', '被験者', 'FontWeight', 'bold') ;
subjItems = arrayfun(@(s) sprintf('S%02d', s), SubjectArray, 'UniformOutput', false) ;
lbSubject = uilistbox(pl, 'Items', subjItems, 'ItemsData', SubjectArray, ...
    'Value', SubjectArray(1), 'ValueChangedFcn', @(~,~) redraw()) ;

uilabel(pl, 'Text', '条件', 'FontWeight', 'bold') ;
cbCondition = gobjects(1, nCondition) ;
for ic = 1:nCondition
    cbCondition(ic) = uicheckbox(pl, 'Text', ConditionLabel{ic}, 'Value', true, ...
        'FontColor', ConditionColor(ic,:), 'FontWeight', 'bold', 'ValueChangedFcn', @(~,~) redraw()) ;
end

uilabel(pl, 'Text', '表示', 'FontWeight', 'bold') ;
cbAlign    = uicheckbox(pl, 'Text', '動作開始の位置を原点にそろえる', 'Value', true, ...
    'ValueChangedFcn', @(~,~) redraw()) ;
cbEvent    = uicheckbox(pl, 'Text', '局面の印を描く', 'Value', true, ...
    'ValueChangedFcn', @(~,~) redraw()) ;
cbMean     = uicheckbox(pl, 'Text', '条件平均を太線で重ねる', 'Value', false, ...
    'ValueChangedFcn', @(~,~) redraw()) ;
cbMeanOnly = uicheckbox(pl, 'Text', '平均だけを描く（試行を隠す）', 'Value', false, ...
    'ValueChangedFcn', @(~,~) redraw()) ;
uibutton(pl, 'Text', '図を保存（PNG）', 'ButtonPushedFcn', @(~,~) saveFigure()) ;

% ---- 右：X–Z 平面の軸 ----
ax = uiaxes(gl) ;

redraw() ;

%% 入れ子関数（画面の操作で呼ばれる）
    function redraw()
        cla(ax) ; hold(ax, 'on') ; grid(ax, 'on') ;
        selSubject   = lbSubject.Value ;
        legendHandle = gobjects(0) ;
        legendText   = {} ;

        for jc = 1:nCondition
            if ~cbCondition(jc).Value, continue, end
            idx = find([Traj.Subject] == selSubject & strcmp({Traj.Condition}, ConditionNameArray{jc})) ;
            col = ConditionColor(jc,:) ;
            legendHandle(end+1) = plot(ax, NaN, NaN, '-', 'Color', col, 'LineWidth', 2) ; %#ok<AGROW>
            legendText{end+1}   = sprintf('%s（%d 試行）', ConditionLabel{jc}, numel(idx)) ; %#ok<AGROW>
            if isempty(idx), continue, end

            % 各試行：動作開始 〜 ピーク + PostSec
            if ~cbMeanOnly.Value
                for k = idx
                    P = shapeTrajectory(k) ;
                    r = 1:Traj(k).IEnd ;
                    plot(ax, P(r,1), P(r,3), '-', 'Color', [col 0.35], 'LineWidth', 0.8) ;
                    if cbEvent.Value, drawEvents(P, Traj(k).IEvent, col, 4) ; end
                end
            end

            % 条件平均：局面ごとに時間を正規化して平均し、動作開始 〜 平均のピーク + PostSec を描く
            if cbMean.Value || cbMeanOnly.Value
                [Pm, iEvMean, iEndMean] = meanTrajectory(idx) ;
                r = 1:iEndMean ;
                plot(ax, Pm(r,1), Pm(r,3), '-', 'Color', col, 'LineWidth', 3) ;
                if cbEvent.Value, drawEvents(Pm, iEvMean, col, 8) ; end
            end
        end

        axis(ax, 'equal') ;
        xlabel(ax, 'X：投手方向 (m)') ;
        ylabel(ax, 'Z：鉛直 (m)') ;
        if cbAlign.Value
            originText = '動作開始の位置を原点' ;
        else
            originText = '実験室の座標' ;
        end
        title(ax, {sprintf('被験者 S%02d（%s）', selSubject, originText), ...
            sprintf('線：動作開始 → ピーク + %.2f s', PostSec), ...
            '○ 動作開始　▲ フック頂点　● ループ最深点　星 ピーク'}, 'FontWeight', 'normal') ;
        legend(ax, legendHandle, legendText, 'Location', 'northeastoutside') ;
    end

    function P = shapeTrajectory(k)
        % 表示の設定（動作開始の位置を原点にそろえるか）に合わせて 1 試行の軌跡を変換する
        P = Traj(k).XYZ ;
        if cbAlign.Value, P = P - P(iOnset,:) ; end
    end

    function [Pm, iEvMean, iEndMean] = meanTrajectory(idx)
        % 局面ごとに時間を正規化して平均する。
        % 各試行の 動作開始・フック頂点・ループ最深点・ピーク・ピーク + PostSec を、
        % 選んだ試行の平均の時点に合わせて区間ごとに線形に伸び縮みさせ、同じ時刻の座標を平均する。
        % （動作開始からの実時間でそのまま平均すると、HT の長さが試行で違うため局面がずれ、軌跡がつぶれる）
        Ev       = vertcat(Traj(idx).IEvent) ;
        nPost    = Traj(idx(1)).IEnd - Traj(idx(1)).IEvent(4) ;
        iEvMean  = round(mean(Ev, 1)) ;
        iEndMean = iEvMean(4) + nPost ;
        tau      = (1:iEndMean)' ;   % 平均の時間軸（窓の中の位置）
        P3 = zeros(iEndMean, 3, numel(idx)) ;
        for j = 1:numel(idx)
            Q  = shapeTrajectory(idx(j)) ;
            tq = interp1([iEvMean iEndMean], [Ev(j,:) Ev(j,4) + nPost], tau) ;   % 平均の時刻 → この試行の時刻
            P3(:,:,j) = interp1((1:size(Q,1))', Q, tq) ;
        end
        Pm = mean(P3, 3) ;
    end

    function drawEvents(P, iEv, col, ms)
        % ○ 動作開始・▲ フック頂点・● ループ最深点・★ ピーク
        for e = 1:4
            if e == 1, face = 'w' ; else, face = col ; end   % 動作開始は白抜き
            plot(ax, P(iEv(e),1), P(iEv(e),3), EventMarker{e}, 'MarkerSize', ms, ...
                'MarkerFaceColor', face, 'MarkerEdgeColor', col) ;
        end
    end

    function saveFigure()
        if ~exist(outFolder, 'dir'), mkdir(outFolder) ; end
        base = sprintf('top_trajectory_onset_xz_S%02d_%s', lbSubject.Value, char(datetime('now', 'Format', 'yyyyMMdd_HHmmss'))) ;
        exportapp(fig, fullfile(outFolder, [base '.png'])) ;
        uialert(fig, sprintf('%s に保存しました', fullfile(outFolder, [base '.png'])), '保存', 'Icon', 'success') ;
    end

end
```

## 7. 図の読み取り（定性的な観察、2026-12-04）

加藤 和太郎（student）、Claude Code

[平面図の一括出力](技術説明_平面図一括出力.md)の図（`output/SNN/Onset基準_{XZ,XY,YZ}平面_*.png`）を見て、条件の違いを定性的にとらえた。数値で確かめる前の段階の観察と考え。

### 7.1 加藤の観察

- **X を含む平面（X–Z・X–Y）**：Go/Stop と Free では、ほかの条件より、▲ フック頂点がより投手方向（+X）にあり、● ループ最深点がより浅い（捕手方向 −X に引ききらない）。時間的特性（HT・LT の条件差）にも表れている傾向と合う
  - S06：▲ は Simple・Go/No-go で X ≈ 0.1〜0.2 m、Free・Go/Stop で 0.25〜0.35 m。● は Simple・Go/No-go で X ≈ −0.7〜−0.6 m、Free・Go/Stop で −0.55〜−0.5 m
  - S08 も、X を含む平面で同じような挙動を見せている。全体としてこの傾向が強いと考えている
- **ピーク（星）の位置**：▲・● がずれても、ピークの位置はあまり変わらない
- **Y–Z 平面（投手方向から）**：S06 の Go/Stop は、若干下側を振っているような傾向がある（● が Z ≈ −0.85 m 前後で、ほかの条件の −0.7 m 前後より低い）
- **疑問**：なぜ、フック頂点やループ最深点がずれても、ピークの位置はおおむねそろうのか。MT の速度波形を局面ごとに色分けすれば分かるか

### 7.2 AI（Claude Code）の考え

**(1) ▲・● は課題で位置が決まらない点、ピークは課題で位置が決まる点**

▲・● は、打つための準備の途中の点で、課題によって位置が決まらない。なので、ずれてもかまわない。一方、ピークは打つ場所（ヒッティングゾーン）の近くで、課題によって位置が決まる。なので、そろう。

ただし、▲・● のずれは、何もしなければそのままピークに持ち越される。後の位置は、その点の位置にその後の移動を足したものだからである。ピークがそろうのは、ずれた分をその後（LT・AT）の動きで埋め合わせているからだと考えられる。例えば、ループが浅い試行では、● からピークまでの X の移動が短くなっているはず。

「初めのばらつきは許され、課題に関わるところで収束する」のは運動制御でよく見られる形で、この意味で、ピークでそろうことは納得できる結果。ただし、埋め合わせが本当に起きているかは、まだ確かめていない仮説。7.3 の ③ と、● からピークまでの移動量の条件間の比較で確かめる。

> **注意（誤解しやすい点）**：「▲・● は X 方向の速度が 0 なので、位置がずれてもその後の位置に影響しない」という理由づけは成り立たない。
> - 速度が 0 でも、位置のずれはそのまま後に持ち越される
> - X 方向の速度が 0 なのは、▲・● を X の最大・最小として決めたためで、必ずそうなる。特別な動きをしているという意味ではない
> - ● でもバットは止まっておらず、Y–Z 平面では斜めの線に沿って動いている

**(2) Y–Z 平面では、軌跡がほぼ 1 本の斜めの線に乗る**

S08 で特にはっきりしていて、● が条件にかかわらず同じ線の上に並ぶ。スイングがほぼ一つの傾いた面の中で行われていて、Y–Z 平面ではその面を真横から見ている、ということ。

- 条件の違いは、主に**面の中での違い**（どこまで引くか＝ループの大きさ）で、**面の傾きの違いは小さい**
- 面が同じで行き着く先（ヒッティングゾーン）も同じなら、ループの大きさが違ってもピークの位置はそろいやすい
- S06 の Go/Stop だけは、● が少し下で、線から少し外れる（7.1 の「若干下側を振っている」に当たる）

**(3) X–Z 平面では、ループの下側（AT の途中）で条件の線が重なっていく**

S06 では Z ≈ −1.2〜−1.4 m のあたりで、Free・Go/Stop の線が Simple・Go/No-go の線にほぼ重なる。どこで収束しているかを示せれば、7.1 の疑問に正面から答えられる。

**(4) 注意**

- Onset 基準の図は「動作開始の位置からの変位」。実験室の座標（打つ場所の目印など）でもピークがそろっているかは、別に確かめる必要がある
- 速度波形の局面ごとの色分けで分かるのは「いつ速くなるか」（時間）。「どこでそろうか」（空間）は直接は分からないので、空間の情報が入った図と組み合わせる

### 7.3 次に確かめることの案

| 案 | 図 | 分かること |
| -- | -- | ---------- |
| ① | 速さ \|v\| の波形をピーク基準で並べ、HT・LT・AT で色分け（条件ごとのパネル） | いつ速くなるか。● での速さが条件間で同じか。AT の中の速くなり方が同じか |
| ② | 平面図の軌跡に、速さで色を付ける | **どこで**速くなるか。速くなる区間と、線が重なる区間が一致するか |
| ③ | 局面ごとに正規化した時間の各点で、条件平均の位置の条件間のばらつき（と試行間の SD）を描く | **どこで収束するか**を数値で示せる（「じょうご」の図） |

7.1 の疑問に一番近いのは ③。① と ② は、その理由（速くなる区間と収束する区間が重なるか）を見る補助。① は作るのが簡単なので、最初に試すのによい。

① のコード案（`load_top_onset` の `Traj` をそのまま使う。`code/` で実行。未実行・未保存の案）：

```matlab
Traj  = load_top_onset() ;
sub   = 6 ;
conds = unique({Traj([Traj.Subject] == sub).Condition}, 'stable') ;
phaseCol = [0.6 0.6 0.6 ; 0.85 0.33 0.1 ; 0 0.45 0.74 ; 0.47 0.67 0.19] ;  % HT, LT, AT, ピーク後

figure ;
for c = 1:numel(conds)
    subplot(numel(conds), 1, c) ; hold on
    idx = find([Traj.Subject] == sub & strcmp({Traj.Condition}, conds{c})) ;
    for k = idx
        P  = Traj(k).XYZ(1:Traj(k).IEnd, :) ;
        v  = [0 ; vecnorm(diff(P), 2, 2)] * Traj(k).Fs ;          % 速さ [m/s]
        t  = ((1:numel(v))' - Traj(k).IEvent(4)) / Traj(k).Fs ;  % ピークからの時間 [s]
        ev = [Traj(k).IEvent numel(v)] ;                          % 局面の境目
        for p = 1:4
            r = ev(p):ev(p+1) ;
            plot(t(r), v(r), 'Color', phaseCol(p,:)) ;
        end
    end
    title(conds{c}) ; ylabel('|v| (m/s)') ; xlim([-1.2 0.1]) ;
end
xlabel('ピークからの時間 (s)')
```

- `v` は、隣り合うフレームの間の 3 次元の距離 × 250 Hz で、top の速さ
- 時間の 0 をピークにしているので、AT・LT の区間が縦にそろう。● での速さとピークでの速さを条件間で比べる
