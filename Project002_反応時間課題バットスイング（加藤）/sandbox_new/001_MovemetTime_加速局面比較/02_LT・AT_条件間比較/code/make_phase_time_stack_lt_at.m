% MT の内訳図から HT を除き、LT・AT だけを条件間で比べる（スイング速度ピークの時点で右端をそろえる）
%
% 元：01_tPeak基準_MT条件間比較/code/make_phase_time_stack_peak.m（2026-12-02）。
% 変えたのは次の点だけ。データ・色・文字の大きさは元と同じ。
%   - HT の棒を描かない。棒は右から AT・LT の 2 つ（左端はフック頂点の時点）
%   - 誤差棒 = LT + AT の SD（被験者間）。被験者ごとに LT と AT の平均を足した値の SD
%   - 棒の左の数 = LT + AT の平均 [ms]
%   - 横軸は -400〜0 ms（LT + AT は 260〜295 ms 程度なので、MT の図の -900〜0 ms から狭めた）
%   - 書き出しの名前（phase_time_stack_lt_at）と保存先（1 つ上のフォルダの output/LT+AT_tPeak基準/）
%   データ：元と同じ 2026-11-03 の版の StatTable.mat（このフォルダの StatTable_2026-11-03.mat。git の 5aa081a のものと同一）
%
% 局面の定義（m3_analyze_single_trial.m）：
%   LT（ループ）：フック頂点 → ループ最深点（top が最も捕手側に来た時点）
%   AT（加速）  ：ループ最深点 → top 合成速度ピーク
%
% 手順（figure-toolkit のフォルダで実行する。figure-toolkit/AGENTS.md の 4 節）：
%   1. matlab -batch "addpath('matlab') ; run('<このスクリプト>')"
%   2. python3 tools/stack_component_pages.py phase_time_stack_lt_at
%   3. AFFINITY_COLLECT_DIR=<このフォルダの 1 つ上>/output/LT+AT_tPeak基準 node tools/affinity-mcp.mjs run affinity/compose/compose_single_panels.js --set inputFolder=phase_time_stack_lt_at
%   4. 確認：node tools/affinity-mcp.mjs run affinity/compose/check_figure.js --set checkFigureTitles=phase_time_stack_lt_at
%
% 2026-12-02

%% 準備
figureFolder = fileparts(mfilename('fullpath')) ; % このスクリプトのフォルダ
projectFolder = fullfile(figureFolder, '..', '..', '..', '..') ; % Project002 のフォルダ（code → 02_… → MovemetTime_加速局面比較 → sandbox_new → Project002）
addpath(fullfile(projectFolder, '..', 'figure-toolkit', 'matlab')) ;
outDir = fullfile(toolkitPaths().input, 'phase_time_stack_lt_at') ;

%% データ（x8_StatTable の SubjectTable、2026-11-03 の版）
load(fullfile(figureFolder, 'StatTable_2026-11-03.mat'), 'SubjectTable')

ConditionNameArray = {'free', 'simple', 'gonogo', 'gostop'} ;
ConditionLabelArray = {'Free', 'Simple', 'Go/No-go', 'Go/Stop'} ;
PhaseLabel = {'LT', 'AT'} ;
PhaseShare = [0.40, 0.15] ; % 色の濃さ（条件の色の割合。残りは白）。MT の図の LT・AT と同じ
PhaseCol = {'LoopTime_ms', 'AccelTime_ms'} ;

SubjectArray = unique(SubjectTable.Subject)' ;
nS = numel(SubjectArray) ;
nC = numel(ConditionNameArray) ;
nP = numel(PhaseCol) ;
phaseMean = nan(nC, nP) ;
sumMean = nan(nC, 1) ;
sumSd = nan(nC, 1) ;
for ic = 1:nC
    m = SubjectTable.Condition == ConditionNameArray{ic} ;
    if sum(m) ~= nS
        error('%s：被験者の数が %d ではありません', ConditionNameArray{ic}, nS) ;
    end
    for ip = 1:nP
        phaseMean(ic, ip) = mean(SubjectTable.(PhaseCol{ip})(m)) ;
    end
    ltAt = SubjectTable.LoopTime_ms(m) + SubjectTable.AccelTime_ms(m) ; % 被験者ごとの LT + AT
    sumMean(ic) = mean(ltAt) ;
    sumSd(ic) = std(ltAt) ;
end

%% データを描く：誤差棒（棒の背面）、積み上げ横棒（局面ごとに 1 つ）、凡例用の灰色の棒
% スイング速度ピークを 0 にするので、各局面の時間を負の値にして積む。列の順を AT・LT にすると、右（0 の側）から AT・LT と並ぶ
revPhase = fliplr(1:nP) ; % AT・LT の順
yPos = nC:-1:1 ; % 上から Free・Simple・Go/No-go・Go/Stop
[fig, ax, style] = createPanelAxes('bar-points') ;
style.figureSizeCm = [8, 6.6] ;
style.innerPositionCm = [1.6, 1.1, 5.8, 4.3] ;
fig.Position = [2, 2, style.figureSizeCm] ;
ax.InnerPosition = style.innerPositionCm ;
errorBarHandle = errorbar(ax, -sumMean, yPos, [], [], sumSd, sumSd) ;
% barh は棒を縦の位置の順（下から）に並べ替え、CData もその順に当てるので、データを位置の順（下から Go/Stop … Free）に並べて渡す
order = fliplr(1:nC) ; % yPos が 1, 2, … になる条件の順
barHandles = barh(ax, yPos(order), -phaseMean(order, revPhase), style.barWidth, 'stacked') ; % barHandles(k) は局面 revPhase(k)
legendHandles = gobjects(1, nP) ;
for ip = 1:nP
    legendHandles(ip) = barh(ax, NaN, NaN) ; % 凡例の見本だけ（データはない）
end

%% 体裁（データの値は変えない）
conditionColours = style.colours(1:nC, :) ;
set(errorBarHandle, 'Color', 'k', 'LineStyle', 'none', 'LineWidth', style.lineWidth) ;
for k = 1:nP
    ip = revPhase(k) ;
    set(barHandles(k), 'FaceColor', 'flat', 'CData', PhaseShare(ip)*conditionColours(order, :) + (1 - PhaseShare(ip)), ...
        'EdgeColor', 'k', 'LineWidth', style.lineWidth, 'ShowBaseLine', 'off') ;
end
for ip = 1:nP
    set(legendHandles(ip), 'FaceColor', (1 - PhaseShare(ip))*[1, 1, 1], 'EdgeColor', 'k', 'LineWidth', style.lineWidth) ;
end
xlim(ax, [-400, 0]) ;
ylim(ax, [0.4, nC + 0.6]) ;
xticks(ax, -400:100:0) ;
yticks(ax, 1:nC) ;
yticklabels(ax, flip(ConditionLabelArray)) ;
ax.YAxis.TickLength = [0, 0] ;
xlabel(ax, 'Time from peak bat-tip speed (ms)') ;
legendHandle = legend(ax, legendHandles, PhaseLabel, 'Orientation', 'horizontal', 'Box', 'off', ...
    'FontName', style.fontName, 'FontSize', style.fontSize, 'AutoUpdate', 'off') ;
legendHandle.ItemTokenSize = [12, 8] ; % 見本の四角を短くして、凡例を図の幅に収める
legendHandle.Units = 'centimeters' ;
legendHandle.Position(1:2) = [style.innerPositionCm(1), style.innerPositionCm(2) + style.innerPositionCm(4) + 0.25] ;

%% 注釈：棒の中の数（LT・AT）と、棒の左の LT + AT の平均（Affinity で加える。位置はデータ座標）
annotations = {} ;
for ic = 1:nC
    right = 0 ;
    for ip = revPhase
        annotations{end+1} = struct('type', 'text', 'name', sprintf('%s %s', ConditionNameArray{ic}, PhaseLabel{ip}), ...
            'text', sprintf('%.0f', phaseMean(ic, ip)), 'position', [right - phaseMean(ic, ip)/2, yPos(ic)], 'anchor', 'center-middle') ; %#ok<AGROW>
        right = right - phaseMean(ic, ip) ;
    end
    annotations{end+1} = struct('type', 'text', 'name', sprintf('%s LT+AT', ConditionNameArray{ic}), ...
        'text', sprintf('%.0f', sumMean(ic)), 'position', [-sumMean(ic) - sumSd(ic), yPos(ic)], 'offsetMm', [-1.5, 0], 'anchor', 'right-middle') ; %#ok<AGROW>
end

%% 書き出し：成分は背面から前面の順（誤差棒は棒の背面）
dataComponents = [{'error bars', errorBarHandle} ; ...
    cellfun(@(c) sprintf('bars %s', c), PhaseLabel(revPhase)', 'UniformOutput', false), num2cell(barHandles(:))] ;
spec = struct() ;
spec.name = 'phase_time_stack_lt_at' ;
spec.panel = 'A' ;
spec.outDir = outDir ;
spec.style = style ;
spec.components = [dataComponents; {'axes', []}; {'legend', []}] ;
spec.legend = legendHandle ;
spec.annotations = annotations ;
spec.column = 'single' ;
exportPanel(fig, ax, spec) ;
for ic = 1:nC
    fprintf('%s：LT %.1f AT %.1f LT+AT %.1f ± %.1f ms\n', ConditionLabelArray{ic}, phaseMean(ic, :), sumMean(ic), sumSd(ic)) ;
end
close(fig) ;
