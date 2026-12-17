# top マーカーの軌跡を、スイング速度ピークを起点に描くツール（技術説明）

作成：2026-12-03　加藤 和太郎（student）、Claude Code

2026-12-10：`sandbox_new/002_top軌跡/` の直下から `sandbox_new/002_top軌跡/01_正規化前/` に移した。コードの `projectFolder` の行を 1 段深くした（下のコードは変更後のもの）

## 1. 目的

バット先端（top マーカー）の軌跡を、**スイング速度ピーク（top 合成速度のピーク ＝ MT の終わり）を起点**にして描き、被験者ごとに条件を見比べる。

前の版（[top_trajectory_3d](../../../sandbox/7.1_解析結果/03_top軌道_MT局面/top_trajectory_3d/技術説明.md)）は動作開始（Onset）を起点にしていた。ピークを起点にすると、ピークの直前（AT・LT）が条件で重なるか、条件の違いが前半（HT）に出るかを、時間と位置の両方で見られる（[001 の tPeak 基準の MT の内訳図](../001_MovemetTime_加速局面比較/01_tPeak基準_MT条件間比較/) と同じ考え方）。

## 2. 前の版（Onset 基準）から変えたところ

|                            | 前の版（top_trajectory_3d）                       | この版                                                                      |
| -------------------------- | ------------------------------------------------- | --------------------------------------------------------------------------- |
| 時間の 0                   | 動作開始                                          | スイング速度ピーク（x8 の `TPeakVelTop`）                                 |
| 空間の原点（そろえるとき） | 動作開始の位置                                    | ピークの位置                                                                |
| 抜き出す区間               | 動作開始 〜 ピーク + 0.1 s（試行で長さが違う）    | ピーク − 1.2 s 〜 ピーク + 0.1 s（全試行で同じ長さ）。描くのは動作開始から |
| 条件平均                   | 動作開始 〜 ピークを 0〜100% に時間正規化         | **ピークからの実時間**で平均（正規化しない）。平均の動作開始から描く  |
| 図                         | 3 次元の軌跡だけ                                  | 3 次元の軌跡と、X–Z 平面（横から見た図）を別々のツールにした（6 節）       |
| 印                         | ピークだけ                                        | ○ 動作開始・▲ フック頂点・● ループ最深点・星 ピーク                      |
| 試行                       | S03・S04 は除外基準に引っかかった試行を全部外した | x8 の除外に従う（S03・S04 は再測定したので、追加の除外はしない）            |

## 3. データと計算

- **試行**：x8 の `TrialTable` のうち、Go 試行で、`MT_ms` と `HookTime_ms` が NaN でない試行（**450 試行**、2026-12-02 の StatTable.mat）。x8 の top・RT の除外で落ちた試行は入らない
- **座標**：x3 の `DataArray(Trial, 条件).Markers.top`。m3 と同じ前処理（NaN の線形補間 → 30 Hz・2 次 Butterworth の `filtfilt`）のあと m に直す
- **局面の時点**：x8 の時間から逆算する（m3 の HT・LT・AT と同じフレームになる）
  - ループ最深点 ＝ ピーク − AT
  - フック頂点 ＝ ループ最深点 − LT
  - 動作開始 ＝ フック頂点 − HT
  - 逆算にした理由：HT・LT・AT は、m3 が top の X 座標から決めた時点（ループ最深点 ＝ 動作開始〜ピークで X が最小、フック頂点 ＝ 動作開始〜ループ最深点で X が最大）の間の時間。逆算すると、統計に使った値と図の印が必ず同じ時点になる。また、m3 の定義をツールに書き写さずに済む（m3 を変えても、x8 を作り直せば図もそろう）。動作開始は床反力から決めた時点なので、座標からは求められない。座標から探し直した時点とは、450 試行すべてで一致した（4 節）
- **条件平均**：各時刻（ピークからの時間）で、試行の座標を平均する。局面の印は、各時点の窓の中の位置を平均したところに打つ

時間はマーカーのフレーム（250 Hz）で、4 ms 刻み。

## 4. 確かめたこと（2026-12-03、MATLAB R2026a、プロジェクト外の作業用フォルダで実行）

- 450 試行を抜き出した。窓（ピーク − 1.2 s）の外に動作開始が出る試行、NaN が残る試行はなかった
- 逆算した ▲ ●が、軌跡の X の最大（動作開始〜ループ最深点）・最小（動作開始〜ピーク）と全試行で一致した（m3 の定義どおり）
- S01（試行）と S06（平均だけ）を描き、印・凡例・ピークの位置が原点に来ることを画面で確かめた
- やり取り 2 で、3 次元と X–Z 平面を別々のツールに分けた。S06 で、両方のツールの試行の表示・平均だけの表示を確かめた（キャッシュは分ける前と同じものを読む）

## 5. 使い方

1. 6 節の 3 つのコードを、このフォルダの `code/` に保存する（ファイル名は各コードの見出しのとおり）。前の版の `code/top_trajectory_peak.m`（3 次元と X−時間を 1 つの画面に描いていたもの）は、使わなくなるので消してよい
2. MATLAB の現在のフォルダを `code/` にして、`top_trajectory_peak_3d`（3 次元）か `top_trajectory_peak_xz`（X–Z 平面）を実行する。どちらも `load_top_peak` でデータを読む。前の版で作ったキャッシュ（`code/cache/`）はそのまま使える
3. 左で被験者・条件・表示を選ぶ。3 次元の図はマウスで回せる。「図を保存」で画面全体を `output/` に PNG で保存する（ファイル名に `3d`・`xz` と被験者番号が入る）

x8 の StatTable.mat が新しくなったときや、`PreSec`・`PostSec`（`load_top_peak.m` の設定）を変えたときは、キャッシュを自動で作り直す。x3 だけを作り直したときは、`code/cache/top_peak_cache.mat` を消してから実行する。

### 見るときの注意

- 3 次元の図：被験者によって Y の向きが逆（打席の左右）。被験者をまたいで重ねない
- X–Z 平面：横から見た図なので、Y の動きは見えない。X–Z で線が重なって見えても、3 次元では離れていることがある
- 平均の線のうち、平均の動作開始より前の部分は描かない。ただし平均には、動作開始より前（構えている間）の位置を含む試行が混じる（MT が短い試行）

## 6. コード

| ファイル                     | 役割                                                                                                               |
| ---------------------------- | ------------------------------------------------------------------------------------------------------------------ |
| `load_top_peak.m`          | データの抜き出しとキャッシュ（3 節）。2 つのツールで共通                                                           |
| `top_trajectory_peak_3d.m` | 3 次元の軌跡を描く画面                                                                                             |
| `top_trajectory_peak_xz.m` | X–Z 平面の軌跡を描く画面。3d との違いは、`plot3` を `plot`（X と Z だけ）にし、視点の回転をなくしたところだけ |

### 6.1 load_top_peak.m

```matlab
function Traj = load_top_peak()
% load_top_peak.m
%
% top マーカーの軌跡を、スイング速度ピーク（top 合成速度のピーク = MT の終わり）を起点に抜き出して返す。
% top_trajectory_peak_3d.m と top_trajectory_peak_xz.m が共通で使う。
%
% データ：
%   試行の選別と時刻   x8_StatTable/StatTable.mat の TrialTable
%                      （Go 試行で、x8 の除外のあと MT と局面の時間が NaN でない試行）
%   top の座標         x3_DataChecked/DataNN.mat の DataArray(Trial, 条件).Markers.top
%                      （m3 と同じ前処理：NaN の線形補間 → 30 Hz 2 次 Butterworth の filtfilt）
%   抜き出す区間       ピーク − PreSec 〜 ピーク + PostSec（全試行で同じ長さ）
%   局面の時点         x8 の時間から逆算：ループ最深点 = ピーク − AT、フック頂点 = ループ最深点 − LT、
%                      動作開始 = フック頂点 − HT（m3_analyze_single_trial と同じフレーム）
%
% 抜き出した軌跡は cache/ に保存し、2 回目からはそれを読む。
% x8 の StatTable.mat が新しくなったとき、PreSec・PostSec を変えたときは、自動で作り直す。
%
% 2026-12-03

%% 設定
PreSec  = 1.20 ;   % ピークより前に抜き出す長さ [s]（MT の最大 約 1.1 s より長く）
PostSec = 0.10 ;   % ピークより後に描く長さ [s]
ConditionNameArray = {'free', 'simple', 'gonogo', 'gostop'} ;   % x3 の DataArray の列の並び

scriptFolder   = fileparts(mfilename('fullpath')) ;
projectFolder  = fullfile(scriptFolder, '..', '..', '..', '..') ;   % code → 01_正規化前 → 002_top軌跡 → sandbox_new → Project002
analysisFolder = fullfile(projectFolder, 'Experiments', 'Main experiments', '03_Analysis') ;
statPath       = fullfile(analysisFolder, 'x8_StatTable', 'StatTable.mat') ;
cacheFolder    = fullfile(scriptFolder, 'cache') ;
cachePath      = fullfile(cacheFolder, 'top_peak_cache.mat') ;

%% キャッシュがあり、設定と x8 が同じなら読む
statInfo = dir(statPath) ;
if exist(cachePath, 'file')
    C = load(cachePath) ;
    if C.PreSec == PreSec && C.PostSec == PostSec && C.StatDatenum == statInfo.datenum
        Traj = C.Traj ;
        fprintf('キャッシュを読みました：%d 試行\n', numel(Traj)) ;
        return
    end
    fprintf('設定か x8 が変わったので、キャッシュを作り直します\n') ;
end

%% 抜き出してキャッシュに保存する
Traj = extractTrajectories(analysisFolder, statPath, ConditionNameArray, PreSec, PostSec) ;
StatDatenum = statInfo.datenum ;
if ~exist(cacheFolder, 'dir'), mkdir(cacheFolder) ; end
save(cachePath, 'Traj', 'PreSec', 'PostSec', 'StatDatenum') ;
fprintf('キャッシュを保存しました：%d 試行\n', numel(Traj)) ;
end


%% ローカル関数
function Traj = extractTrajectories(analysisFolder, statPath, ConditionNameArray, PreSec, PostSec)
% x8 で残った Go 試行について、x3 の top 座標から ピーク − PreSec 〜 ピーク + PostSec を抜き出す

addpath(analysisFolder) ;   % parameters.m
Prm = parameters ;

load(statPath, 'TrialTable') ;
T = TrialTable(TrialTable.IsGo & ~isnan(TrialTable.MT_ms) & ~isnan(TrialTable.HookTime_ms), :) ;

Traj = struct('Subject', {}, 'Condition', {}, 'Trial', {}, 'Fs', {}, 'T', {}, 'XYZ', {}, 'IEvent', {}) ;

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

        % 局面の時点（試行の先頭からのフレーム番号）。x8 の時間 [ms] から逆算する
        iPeakAbs  = Ts.TPeakVelTop(r) ;
        iLoopAbs  = iPeakAbs - round(Ts.AccelTime_ms(r) / 1000 * fs) ;
        iHookAbs  = iLoopAbs - round(Ts.LoopTime_ms(r)  / 1000 * fs) ;
        iOnsetAbs = iHookAbs - round(Ts.HookTime_ms(r)  / 1000 * fs) ;

        % 窓：ピーク − PreSec 〜 ピーク + PostSec（試行の外は NaN）
        nPre  = round(PreSec  * fs) ;
        nPost = round(PostSec * fs) ;
        iWin  = iPeakAbs + (-nPre:nPost)' ;
        valid = iWin >= 1 & iWin <= size(x,1) ;
        XYZ   = nan(numel(iWin), 3) ;
        XYZ(valid,:) = x(iWin(valid),:) ;
        IEvent = [iOnsetAbs iHookAbs iLoopAbs iPeakAbs] - iPeakAbs + nPre + 1 ;   % 窓の中の位置
        if IEvent(1) < 1
            fprintf(2, '  （注意）S%02d %s Trial %d：動作開始が窓の外（MT > PreSec）なので飛ばします\n', ...
                iSubject, Ts.Condition(r), Ts.Trial(r)) ;
            continue
        end

        Traj(end+1).Subject = iSubject ; %#ok<AGROW>
        Traj(end).Condition = char(Ts.Condition(r)) ;
        Traj(end).Trial     = Ts.Trial(r) ;
        Traj(end).Fs        = fs ;
        Traj(end).T         = (-nPre:nPost)' / fs ;   % ピークからの時間 [s]
        Traj(end).XYZ       = XYZ ;
        Traj(end).IEvent    = IEvent ;   % [動作開始 フック頂点 ループ最深点 ピーク]
    end
    clear S
end
end
```

### 6.2 top_trajectory_peak_3d.m

```matlab
function top_trajectory_peak_3d()
% top_trajectory_peak_3d.m
%
% バット先端（top マーカー）の軌跡を、スイング速度ピークを起点にして 3 次元で描き、
% 被験者ごとに条件を出し入れして見比べるツール。
% 打席の左右で軌跡の向きが逆になるので、被験者は 1 名ずつ選ぶ。
% データの抜き出しは load_top_peak.m（top_trajectory_peak_xz.m と共通）。
%
% 使い方：code フォルダで top_trajectory_peak_3d を実行する。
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
Traj = load_top_peak() ;
SubjectArray = unique([Traj.Subject]) ;
nCondition   = numel(ConditionNameArray) ;
tAxis        = Traj(1).T ;              % ピークからの時間 [s]（全試行で同じ）
iPeak        = find(tAxis == 0) ;       % 窓の中でのピークの位置（全試行で同じ）
PostSec      = tAxis(end) ;

%% 画面を作る
fig = uifigure('Name', 'top trajectory 3D（スイング速度ピーク基準）', 'Position', [100 80 1150 750]) ;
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
cbAlign    = uicheckbox(pl, 'Text', 'ピークの位置を原点にそろえる', 'Value', true, ...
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
                    r = Traj(k).IEvent(1):numel(tAxis) ;
                    plot3(ax, P(r,1), P(r,2), P(r,3), '-', 'Color', [col 0.35], 'LineWidth', 0.8) ;
                    if cbEvent.Value, drawEvents(P, Traj(k).IEvent, col, 4) ; end
                end
            end

            % 条件平均：ピークからの実時間で平均し、平均の動作開始 〜 ピーク + PostSec を描く
            if cbMean.Value || cbMeanOnly.Value
                [Pm, iEvMean] = meanTrajectory(idx) ;
                r = iEvMean(1):numel(tAxis) ;
                plot3(ax, Pm(r,1), Pm(r,2), Pm(r,3), '-', 'Color', col, 'LineWidth', 3) ;
                if cbEvent.Value, drawEvents(Pm, iEvMean, col, 8) ; end
            end
        end

        axis(ax, 'equal') ;
        xlabel(ax, 'X：投手方向 (m)') ;
        ylabel(ax, 'Y (m)') ;
        zlabel(ax, 'Z：鉛直 (m)') ;
        if cbAlign.Value
            originText = 'ピークの位置を原点' ;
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
        % 表示の設定（ピークの位置を原点にそろえるか）に合わせて 1 試行の軌跡を変換する
        P = Traj(k).XYZ ;
        if cbAlign.Value, P = P - P(iPeak,:) ; end
    end

    function [Pm, iEvMean] = meanTrajectory(idx)
        % ピークからの実時間で平均する。局面の印は、各時点の窓の中の位置の平均
        P3 = zeros(numel(tAxis), 3, numel(idx)) ;
        for j = 1:numel(idx)
            P3(:,:,j) = shapeTrajectory(idx(j)) ;
        end
        Pm      = mean(P3, 3, 'omitnan') ;
        iEvMean = round(mean(vertcat(Traj(idx).IEvent), 1)) ;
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
        base = sprintf('top_trajectory_peak_3d_S%02d_%s', lbSubject.Value, char(datetime('now', 'Format', 'yyyyMMdd_HHmmss'))) ;
        exportapp(fig, fullfile(outFolder, [base '.png'])) ;
        uialert(fig, sprintf('%s に保存しました', fullfile(outFolder, [base '.png'])), '保存', 'Icon', 'success') ;
    end

end
```

### 6.3 top_trajectory_peak_xz.m

```matlab
function top_trajectory_peak_xz()
% top_trajectory_peak_xz.m
%
% バット先端（top マーカー）の軌跡を、スイング速度ピークを起点にして X–Z 平面（横から見た図）に描き、
% 被験者ごとに条件を出し入れして見比べるツール。
% 被験者は 1 名ずつ選ぶ。
% データの抜き出しは load_top_peak.m（top_trajectory_peak_3d.m と共通）。
%
% 使い方：code フォルダで top_trajectory_peak_xz を実行する。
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
Traj = load_top_peak() ;
SubjectArray = unique([Traj.Subject]) ;
nCondition   = numel(ConditionNameArray) ;
tAxis        = Traj(1).T ;              % ピークからの時間 [s]（全試行で同じ）
iPeak        = find(tAxis == 0) ;       % 窓の中でのピークの位置（全試行で同じ）
PostSec      = tAxis(end) ;

%% 画面を作る
fig = uifigure('Name', 'top trajectory X-Z（スイング速度ピーク基準）', 'Position', [100 80 1150 750]) ;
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
cbAlign    = uicheckbox(pl, 'Text', 'ピークの位置を原点にそろえる', 'Value', true, ...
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
                    r = Traj(k).IEvent(1):numel(tAxis) ;
                    plot(ax, P(r,1), P(r,3), '-', 'Color', [col 0.35], 'LineWidth', 0.8) ;
                    if cbEvent.Value, drawEvents(P, Traj(k).IEvent, col, 4) ; end
                end
            end

            % 条件平均：ピークからの実時間で平均し、平均の動作開始 〜 ピーク + PostSec を描く
            if cbMean.Value || cbMeanOnly.Value
                [Pm, iEvMean] = meanTrajectory(idx) ;
                r = iEvMean(1):numel(tAxis) ;
                plot(ax, Pm(r,1), Pm(r,3), '-', 'Color', col, 'LineWidth', 3) ;
                if cbEvent.Value, drawEvents(Pm, iEvMean, col, 8) ; end
            end
        end

        axis(ax, 'equal') ;
        xlabel(ax, 'X：投手方向 (m)') ;
        ylabel(ax, 'Z：鉛直 (m)') ;
        if cbAlign.Value
            originText = 'ピークの位置を原点' ;
        else
            originText = '実験室の座標' ;
        end
        title(ax, {sprintf('被験者 S%02d（%s）', selSubject, originText), ...
            sprintf('線：動作開始 → ピーク + %.2f s', PostSec), ...
            '○ 動作開始　▲ フック頂点　● ループ最深点　星 ピーク'}, 'FontWeight', 'normal') ;
        legend(ax, legendHandle, legendText, 'Location', 'northeastoutside') ;
    end

    function P = shapeTrajectory(k)
        % 表示の設定（ピークの位置を原点にそろえるか）に合わせて 1 試行の軌跡を変換する
        P = Traj(k).XYZ ;
        if cbAlign.Value, P = P - P(iPeak,:) ; end
    end

    function [Pm, iEvMean] = meanTrajectory(idx)
        % ピークからの実時間で平均する。局面の印は、各時点の窓の中の位置の平均
        P3 = zeros(numel(tAxis), 3, numel(idx)) ;
        for j = 1:numel(idx)
            P3(:,:,j) = shapeTrajectory(idx(j)) ;
        end
        Pm      = mean(P3, 3, 'omitnan') ;
        iEvMean = round(mean(vertcat(Traj(idx).IEvent), 1)) ;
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
        base = sprintf('top_trajectory_peak_xz_S%02d_%s', lbSubject.Value, char(datetime('now', 'Format', 'yyyyMMdd_HHmmss'))) ;
        exportapp(fig, fullfile(outFolder, [base '.png'])) ;
        uialert(fig, sprintf('%s に保存しました', fullfile(outFolder, [base '.png'])), '保存', 'Icon', 'success') ;
    end

end
```

## 7. LT を強調した 1 試行の X–Z 平面の図（2026-12-15）

局面の説明（`Manuscript/06_分析の流れ資料/` の実測版の動画）と同じ色で、1 試行の軌跡の LT の部分を強調した図。

- 出力：`output/LT強調_1試行/PeakVelTop基準_XZ平面_LT強調_S06_simple_Trial10.png`（300 dpi）と `.pdf`（ベクター）
- 試行：S06 の Simple・Trial 10（これまでの模式図・資料で代表試行として使ってきた試行）。HT 324 ms・LT 192 ms・AT 56 ms
- データ：このツールの `load_top_peak.m` の Traj（キャッシュ）をそのまま使った。ピークの位置を原点にそろえた（`top_trajectory_peak_xz` の既定と同じ）
- 線：LT ＝ 水色 #56B4E9 の太線（5 pt）、HT ＝ #D55E00・AT ＝ #CC79A7 の細線（1.5 pt）、局面の外（動作開始の前の構え、ピーク + 0.1 s まで）＝ 灰色の細線。色はポスターの Fig.5（`phaseColour`）と同じ
- 印：○ 動作開始・▲ フック頂点・● ループ最深点・★ ピーク（黒）
- スクリプト：student ロールのためプロジェクトには置かず、下に全文を載せる。使うときは `make_lt_highlight_xz.m` として保存し、MATLAB で `make_lt_highlight_xz(6, 'simple', 10, '<このフォルダ>/output/LT強調_1試行')` を実行する（出力フォルダの 2 つ上の `code/` から `load_top_peak` を読む）。被験者・条件（`'free'`・`'simple'`・`'gonogo'`・`'gostop'`）・試行番号を変えれば、ほかの試行も描ける

### LT と AT を太くした版（2026-12-15）

- 出力：`output/LT強調_1試行/PeakVelTop基準_XZ平面_LT・AT強調_S06_simple_Trial10.png`・`.pdf`（LT だけを太くした版も残してある）
- 下の `make_lt_highlight_xz.m` から次の 3 か所を変え、`make_lt_at_highlight_xz.m` として保存して実行した（引数は同じ）
  - 関数名を `make_lt_at_highlight_xz` にする
  - `hAT = seg(ev(3), ev(4), colAT, 1.5) ;` の線の太さを `5` にする（LT と同じ）
  - ファイル名の `LT強調` を `LT・AT強調` にする

### トラブルシューティング：load_top_peak が見つからない

- 症状：はじめの実行で `addpath` が「名前が存在しないか、ディレクトリではありません」と警告し、`関数または変数 'load_top_peak' が認識されません` で止まった
- 原因：`code/` の場所を「出力フォルダ/../../code」で求めていたが、出力フォルダがまだなかったため、パスが解決できなかった
- 解決：先に出力フォルダを作ってから `addpath` するように直した

### make_lt_highlight_xz.m

```matlab
function make_lt_highlight_xz(subject, condition, trial, outFolder)
% スイング速度ピーク基準の top 軌跡（1 試行）を X–Z 平面に描き、LT を太い水色で強調する
%   データ：load_top_peak.m（sandbox_new/002_top軌跡/01_正規化前/code）の Traj
%   線：局面の前・ピークのあと ＝ 灰色の細線、HT・AT ＝ 局面の色の細線、LT ＝ 水色の太線
%   局面の色：ポスター Fig.5 の phaseColour（HT #D55E00・LT #56B4E9・AT #CC79A7）
%   印：○ 動作開始・▲ フック頂点・● ループ最深点・★ ピーク
if ~exist(outFolder, 'dir'), mkdir(outFolder) ; end
codeFolder = fullfile(outFolder, '..', '..', 'code') ;
addpath(codeFolder) ;
Traj = load_top_peak() ;
k = find([Traj.Subject] == subject & strcmp({Traj.Condition}, condition) & [Traj.Trial] == trial) ;
assert(numel(k) == 1, '試行が見つかりません') ;

hex = @(h) sscanf(h(2:end), '%2x%2x%2x')' / 255 ;
colHT = hex('#D55E00') ; colLT = hex('#56B4E9') ; colAT = hex('#CC79A7') ;
colOut = [0.65 0.65 0.65] ; ink = hex('#2B2B2B') ;

tAxis = Traj(k).T ; iPeak = find(tAxis == 0) ;
P  = Traj(k).XYZ - Traj(k).XYZ(iPeak,:) ;   % ピークの位置を原点（ツールの既定と同じ）
ev = Traj(k).IEvent ;                        % [動作開始 フック頂点 ループ最深点 ピーク]
first = find(~isnan(P(:,1)), 1) ; last = find(~isnan(P(:,1)), 1, 'last') ;

fig = figure('Color', 'w', 'Units', 'centimeters', 'Position', [2 2 16 13], 'Visible', 'off') ;
ax = axes(fig) ; hold(ax, 'on') ;
set(ax, 'FontName', 'Hiragino Sans', 'FontSize', 11, 'LineWidth', 0.8, 'TickDir', 'out', 'Box', 'off') ;
seg = @(a, b, c, w) plot(ax, P(a:b,1), P(a:b,3), '-', 'Color', c, 'LineWidth', w) ;
hOut = seg(first, ev(1), colOut, 1.2) ;      % 局面の前（構え）
seg(ev(4), last, colOut, 1.2) ;              % ピークのあと
hHT = seg(ev(1), ev(2), colHT, 1.5) ;
hAT = seg(ev(3), ev(4), colAT, 1.5) ;
hLT = seg(ev(2), ev(3), colLT, 5) ;          % LT だけ太く

mk = {'o', '^', 'o', 'p'} ; ms = [8 9 8 14] ;
for e = 1:4
    face = ink ; if e == 1, face = 'w' ; end
    plot(ax, P(ev(e),1), P(ev(e),3), mk{e}, 'MarkerSize', ms(e), 'MarkerFaceColor', face, ...
        'MarkerEdgeColor', ink, 'LineWidth', 1.2) ;
end

axis(ax, 'equal') ;
xlabel(ax, 'X：投手方向 (m)') ; ylabel(ax, 'Z：鉛直 (m)') ;
condLabel = containers.Map({'free','simple','gonogo','gostop'}, {'Free','Simple','Go/No-go','Go/Stop'}) ;
title(ax, {sprintf('S%02d %s Trial %d（ピークの位置を原点）', subject, condLabel(condition), trial), ...
    '○ 動作開始　▲ フック頂点　● ループ最深点　★ ピーク'}, 'FontWeight', 'normal', 'FontSize', 11) ;
legend(ax, [hHT hLT hAT hOut], {'HT', 'LT', 'AT', '局面の外'}, 'Location', 'northeastoutside', 'Box', 'off') ;

if ~exist(outFolder, 'dir'), mkdir(outFolder) ; end
base = sprintf('PeakVelTop基準_XZ平面_LT強調_S%02d_%s_Trial%02d', subject, condition, trial) ;
exportgraphics(fig, fullfile(outFolder, [base '.png']), 'Resolution', 300) ;
exportgraphics(fig, fullfile(outFolder, [base '.pdf']), 'ContentType', 'vector') ;
fprintf('HT %.0f ms・LT %.0f ms・AT %.0f ms\n', diff(ev) / Traj(k).Fs * 1000) ;
fprintf('保存：%s\n', fullfile(outFolder, base)) ;
end
```
