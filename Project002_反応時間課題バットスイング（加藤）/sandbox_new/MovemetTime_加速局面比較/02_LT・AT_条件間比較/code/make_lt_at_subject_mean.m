% LT（Loop Time）・AT（Accel Time）・LT + AT の、被験者ごとの平均の条件比較を、1 指標 1 枚の図にする（figure-toolkit の流れに従う）
% 4 条件（Free・Simple・Go/No-go・Go/Stop）の版と、反応時間課題 3 条件（Simple・Go/No-go・Go/Stop）の版の、計 6 枚
%
% 元：sandbox/7.1_解析結果/01_主要指標_条件別/subject_mean_by_condition/make_subject_mean_by_condition.m（ポスターの HT の図、Fig.4）。
% 変えたのは次の点だけ。図の種類・体裁・有意差記号の置き方は元と同じ。
%   - 指標：LT（LoopTime_ms）・AT（AccelTime_ms）・LT + AT（LoopAccelTime_ms。x8 で試行ごとに LT と AT を足した値の被験者平均）
%   - 4 条件の版と反応課題 3 条件の版を作る。3 条件の版の色は 4 条件の版と同じ（元の RT の図と同じ扱い）
%   - データ：今の x8 の出力（2026-12-02 に実行した StatTable.mat。S03 は 2026-11-03、S04 は 2026-11-16 に再測定したもの）。
%     元の図（2026-11-03 の版）とはデータの版が違う
%   - 統計の結果：stat_table_subject_wide.jasp（2026-12-02、ユーザーが JASP で実行）の RM-ANOVA の事後検定。
%     4 条件の版は 4 条件の解析（6 組）、3 条件の版は 3 条件の解析（_Reaction、3 組）の pHolm
%   - 書き出しの名前（<指標>_4cond_subject_mean・<指標>_3cond_subject_mean）と保存先
%
% 図の種類：bar-points（figure-toolkit/figure-types/bar-points/recipe.md）。
%   棒 = 条件の平均（被験者 10 人の平均）、誤差棒 = SD（棒の背面）、灰色の線 = 被験者ごとの値を条件間で結ぶ、点 = 被験者ごとの平均
% データ：Experiments/Main experiments/03_Analysis/x8_StatTable/StatTable.mat の SubjectTable
%   （x8_make_stat_table.m で、除外の後の Go 試行の値を被験者 × 条件ごとに平均したもの。stat_table_subject.csv と同じ）。S01〜S10。
%   このスクリプトで行う計算は、条件ごとの被験者間の平均と SD だけ。
% 局面の定義（m3_analyze_single_trial.m）：
%   LT（ループ）：フック頂点 → ループ最深点（top が最も捕手側に来た時点）
%   AT（加速）  ：ループ最深点 → top 合成速度ピーク
%
% 手順（figure-toolkit のフォルダで実行する。figure-toolkit/AGENTS.md の 4 節）。<out> は 1 つ上のフォルダの output/LT・AT_被験者平均_棒グラフ
%   1. matlab -batch "run('<このスクリプト>')"
%      → デスクトップの affinity_mcp_work/input/lt_at_subject_mean_4cond/ と lt_at_subject_mean_3cond/ に書き出す
%   2. python3 tools/stack_component_pages.py lt_at_subject_mean_4cond lt_at_subject_mean_3cond
%   3. AFFINITY_COLLECT_DIR=<out>/4条件 node tools/affinity-mcp.mjs run affinity/compose/compose_single_panels.js --set inputFolder=lt_at_subject_mean_4cond
%      AFFINITY_COLLECT_DIR=<out>/反応課題3条件 node tools/affinity-mcp.mjs run affinity/compose/compose_single_panels.js --set inputFolder=lt_at_subject_mean_3cond
%   4. 確認：node tools/affinity-mcp.mjs run affinity/compose/check_figure.js --set checkFigureTitles=<6 枚の名前>
%
% 2026-12-02（同日、LT + AT と 3 条件の版を加えた）

%% 準備
figureFolder = fileparts(mfilename('fullpath')) ; % このスクリプトのフォルダ
projectFolder = fullfile(figureFolder, '..', '..', '..', '..') ; % Project002 のフォルダ（code → 02_… → MovemetTime_加速局面比較 → sandbox_new → Project002）
addpath(fullfile(projectFolder, '..', 'figure-toolkit', 'matlab')) ;

%% データ（x8_StatTable の SubjectTable、今の版）
load(fullfile(projectFolder, 'Experiments', 'Main experiments', '03_Analysis', 'x8_StatTable', 'StatTable.mat'), 'SubjectTable')

ConditionNameArray = {'free', 'simple', 'gonogo', 'gostop'} ;
ConditionLabelArray = {'Free', 'Simple', 'Go/No-go', 'Go/Stop'} ; % 横軸の目盛りの文字

% 指標名（ファイル名の接頭語）・列名・縦軸のラベル・描く条件（ConditionNameArray の番号）・版の名前・縦軸
cond4 = 1:4 ; % Free・Simple・Go/No-go・Go/Stop
cond3 = 2:4 ; % 反応時間課題 3 条件
Metric = struct( ...
    'Tag',    {'LT', 'AT', 'LTAT', 'LT', 'AT', 'LTAT'}, ...
    'Col',    {'LoopTime_ms', 'AccelTime_ms', 'LoopAccelTime_ms', 'LoopTime_ms', 'AccelTime_ms', 'LoopAccelTime_ms'}, ...
    'YLabel', {'Loop time (ms)', 'Accel time (ms)', 'Loop + accel time (ms)', 'Loop time (ms)', 'Accel time (ms)', 'Loop + accel time (ms)'}, ...
    'Conds',  {cond4, cond4, cond4, cond3, cond3, cond3}, ...
    'Set',    {'4cond', '4cond', '4cond', '3cond', '3cond', '3cond'}, ...
    'YLim',   {[0, 400], [0, 100], [0, 500], [0, 400], [0, 100], [0, 500]}, ...
    'YTick',  {0:100:400, 0:20:100, 0:100:500, 0:100:400, 0:20:100, 0:100:500}) ;

% 統計の結果（stat_table_subject_wide.jasp、2026-12-02。反復測定分散分析の事後検定、Holm の補正。10 名）。
% 有意差記号は有意かどうかだけを示す（p < 0.05 で *）。有意でない比較は描かない（元の図と同じ。キャプションに「表示していない比較は有意差なし」と書く）。
% Condition の主効果（Greenhouse-Geisser）：
%   4 条件：LT F(1.82, 16.37) = 5.81、p = .014
%           AT F(1.66, 14.90) = 4.92、p = .028（Mauchly の検定 p = .026 で球面性が成り立たない。有意な組はない）
%           LT + AT F(1.96, 17.63) = 6.40、p = .008
%   3 条件：LT F(1.43, 12.90) = 4.93、p = .034
%           AT F(1.42, 12.77) = 5.07、p = .033（有意な組はない）
%           LT + AT F(1.48, 13.34) = 5.49、p = .025
pairs4 = {'simple', 'gonogo' ; 'simple', 'gostop' ; 'simple', 'free' ; 'gonogo', 'gostop' ; 'gonogo', 'free' ; 'gostop', 'free'} ;
pairs3 = {'simple', 'gonogo' ; 'simple', 'gostop' ; 'gonogo', 'gostop'} ;
Stats = struct() ;
Stats.LT_4cond   = struct('Pairs', {pairs4}, 'PHolm', [0.688 ; 0.149 ; 0.742 ; 0.077 ; 0.149 ; 0.003]) ;
Stats.AT_4cond   = struct('Pairs', {pairs4}, 'PHolm', [0.956 ; 0.160 ; 0.505 ; 0.208 ; 0.231 ; 0.160]) ;
Stats.LTAT_4cond = struct('Pairs', {pairs4}, 'PHolm', [0.718 ; 0.120 ; 0.718 ; 0.065 ; 0.132 ; 0.003]) ;
Stats.LT_3cond   = struct('Pairs', {pairs3}, 'PHolm', [0.344 ; 0.075 ; 0.046]) ;
Stats.AT_3cond   = struct('Pairs', {pairs3}, 'PHolm', [0.956 ; 0.080 ; 0.104]) ;
Stats.LTAT_3cond = struct('Pairs', {pairs3}, 'PHolm', [0.359 ; 0.060 ; 0.039]) ;

SubjectArray = unique(SubjectTable.Subject)' ;
nS = numel(SubjectArray) ;

for im = 1:numel(Metric)

    condIdx   = Metric(im).Conds ;
    CondNames = ConditionNameArray(condIdx) ;
    nC        = numel(CondNames) ;
    yLim      = Metric(im).YLim ;
    figName   = sprintf('%s_%s', Metric(im).Tag, Metric(im).Set) ; % 例：LT_4cond
    outDir    = fullfile(toolkitPaths().input, ['lt_at_subject_mean_' Metric(im).Set]) ;

    %% データ：被験者 × 条件 の値（SubjectTable の値のまま）と、条件ごとの被験者間の平均・SD
    Y = nan(nS, nC) ;
    for iS = 1:nS
        for ic = 1:nC
            m = SubjectTable.Subject == SubjectArray(iS) & SubjectTable.Condition == CondNames{ic} ;
            if any(m), Y(iS,ic) = SubjectTable.(Metric(im).Col)(m) ; end
        end
    end
    if any(isnan(Y(:)))
        error('%s：値のない被験者 × 条件があります', figName) ;
    end
    meanY = mean(Y, 1) ;
    sdY   = std(Y, 0, 1) ;
    if max(meanY + sdY) > yLim(2) || max(Y(:)) > yLim(2)
        error('%s：縦軸の範囲 [%g, %g] に収まりません', figName, yLim) ;
    end

    %% データを描く：誤差棒（棒の背面）、棒（条件ごとに 1 つ）、被験者ごとの線、条件ごとの点
    [fig, ax, style] = createPanelAxes('bar-points') ;
    errorBarHandle = errorbar(ax, 1:nC, meanY, sdY) ;
    barHandles = gobjects(1, nC) ;
    for ic = 1:nC
        barHandles(ic) = bar(ax, ic, meanY(ic), style.barWidth) ;
    end
    participantLineHandles = gobjects(nS, 1) ;
    for iS = 1:nS
        participantLineHandles(iS) = plot(ax, 1:nC, Y(iS,:)) ;
    end
    markerHandles = gobjects(1, nC) ;
    for ic = 1:nC
        markerHandles(ic) = plot(ax, ic*ones(nS, 1), Y(:,ic)) ;
    end

    %% 体裁（データの値は変えない）
    conditionColours = style.colours(condIdx, :) ;
    barShare = style.barColourPercent/100 ; % 棒の塗り：条件の色の割合（残りは白）
    paleColours = barShare*conditionColours + (1 - barShare) ;
    set(errorBarHandle, 'Color', 'k', 'LineStyle', 'none', 'LineWidth', style.lineWidth) ;
    for ic = 1:nC
        set(barHandles(ic), 'FaceColor', paleColours(ic,:), 'EdgeColor', 'k', 'LineWidth', style.lineWidth, 'ShowBaseLine', 'off') ;
        set(markerHandles(ic), 'LineStyle', 'none', 'Marker', 'o', 'MarkerSize', style.markerSizePt, ...
            'MarkerFaceColor', conditionColours(ic,:), 'MarkerEdgeColor', 'none') ;
    end
    set(participantLineHandles, 'Color', style.participantLineColour(:).'/255, 'LineWidth', style.lineWidth) ;

    xlim(ax, [0.4, nC + 0.6]) ;
    ylim(ax, yLim) ;
    xticks(ax, 1:nC) ;
    xticklabels(ax, ConditionLabelArray(condIdx)) ;
    yticks(ax, Metric(im).YTick) ;
    ylabel(ax, Metric(im).YLabel) ;

    %% 注釈：有意差のブラケットと記号（Affinity で加える。位置はデータ座標。置き方は元の図と同じ）
    annotations = {} ;
    if isfield(Stats, figName)
        st = Stats.(figName) ;
        isSig = st.PHolm < 0.05 ;
        st.Pairs = st.Pairs(isSig,:) ;
        st.PHolm = st.PHolm(isSig) ;
        perMm = (yLim(2) - yLim(1))/(10*style.innerPositionCm(4)) ; % 縦軸の 1 mm のデータの単位
        yTop = max([Y(:) ; (meanY + sdY)']) ;
        nPair = numel(st.PHolm) ;
        pairX = zeros(nPair, 2) ;
        for k = 1:nPair
            pair = sort([find(strcmp(CondNames, st.Pairs{k,1})), find(strcmp(CondNames, st.Pairs{k,2}))]) ;
            inset = 0.06*(pair(2) - pair(1) == 1) ;
            pairX(k,:) = [pair(1) + inset, pair(2) - inset] ;
        end
        tier = zeros(nPair, 1) ;
        [~, placeOrder] = sortrows([pairX(:,2) - pairX(:,1), pairX(:,1)]) ;
        for k = placeOrder'
            tier(k) = 1 ;
            while any(tier > 0 & tier == tier(k) & (1:nPair)' ~= k & pairX(:,1) < pairX(k,2) & pairX(k,1) < pairX(:,2))
                tier(k) = tier(k) + 1 ;
            end
        end
        for k = 1:nPair
            level = yTop + perMm*(2.7 + 3.8*(tier(k) - 1)) ;
            annotations{end+1} = struct('type', 'bracket', 'name', sprintf('significance %s-%s', st.Pairs{k,:}), ...
                'x', pairX(k,:), 'y', level, 'legMm', 1.0, ...
                'text', '*', 'textGapMm', 0.5) ; %#ok<AGROW>
        end
        if ~isempty(annotations) && max(cellfun(@(a) a.y, annotations)) + 3.1*perMm > yLim(2) % 記号の文字（7.5 pt、約 2.6 mm）と間隔（0.5 mm）の分
            error('%s：有意差記号が縦軸の範囲に収まりません', figName) ;
        end
    end

    %% 書き出し：成分は背面から前面の順（誤差棒は棒の背面）
    dataComponents = [{'error bars', errorBarHandle} ; ...
        cellfun(@(c) sprintf('bars %s', c), CondNames(:), 'UniformOutput', false), num2cell(barHandles(:)) ; ...
        {'lines participants', participantLineHandles} ; ...
        cellfun(@(c) sprintf('markers %s', c), CondNames(:), 'UniformOutput', false), num2cell(markerHandles(:))] ;
    spec = struct() ;
    spec.name = sprintf('%s_subject_mean', figName) ;
    spec.panel = 'A' ;
    spec.outDir = outDir ;
    spec.style = style ;
    spec.components = [dataComponents; {'axes', []}] ;
    spec.legend = [] ;
    spec.annotations = annotations ;
    spec.column = 'single' ;
    exportPanel(fig, ax, spec) ;
    fprintf('%s mean (SD), n = %d: %s\n', figName, nS, sprintf('%.4g (%.3g)  ', [meanY; sdY])) ;
    close(fig) ;
end
