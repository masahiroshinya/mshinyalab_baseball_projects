function top_norm_viewer()
% top_norm_viewer.m
%
% バット先端（top マーカー）の X・Y・Z と速さを、動作開始 = 0 %、スイング速度ピーク = 100 % に
% 時間を正規化して描き、被験者ごとに条件を出し入れして見比べるツール。
% フック頂点（▲）・ループ最深点（●）はそろえないので、その % の位置の違いが「時間の配分」の違いになる。
% 時間軸を「実時間（動作開始からの ms）」に切り替えて、正規化の前と見比べることもできる。
% データは load_top_norm.m。
%
% 使い方：code フォルダで top_norm_viewer を実行する。
%
% 2026-12-09

%% 設定
ConditionNameArray = {'free', 'simple', 'gonogo', 'gostop'} ;
ConditionLabel     = {'Free', 'Simple', 'Go/No-go', 'Go/Stop'} ;
ConditionColor     = [0.40 0.40 0.40 ;    % free    灰
                      0.00 0.45 0.70 ;    % simple  青
                      0.90 0.62 0.00 ;    % gonogo  橙
                      0.80 0.20 0.20] ;   % gostop  赤
EventMarker = {'^', 'o'} ;                % フック頂点・ループ最深点
PanelLabel  = {'X：投手方向 (m)', 'Y (m)', 'Z：鉛直 (m)', '速さ |v| (m/s)'} ;

scriptFolder = fileparts(mfilename('fullpath')) ;
outFolder    = fullfile(scriptFolder, '..', 'output') ;

%% データ
N = load_top_norm() ;
SubjectArray = unique([N.Subject]) ;
nCondition   = numel(ConditionNameArray) ;
pct          = linspace(0, 100, size(N(1).XYZ, 1))' ;

%% 画面を作る
fig = uifigure('Name', 'top 正規化（動作開始 = 0 %、ピーク = 100 %）', 'Position', [80 60 1200 820]) ;
gl  = uigridlayout(fig, [1 2]) ;
gl.ColumnWidth = {240, '1x'} ;

% ---- 左：操作パネル ----
pl = uigridlayout(gl, [17 1]) ;
pl.RowHeight = {20, '1x', 20, 22, 22, 22, 22, 20, 24, 20, 22, 22, 22, 22, 30, 20, 110} ;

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

uilabel(pl, 'Text', '時間軸', 'FontWeight', 'bold') ;
ddTime = uidropdown(pl, 'Items', {'正規化（% MT）', '実時間（ms）'}, ...
    'ItemsData', {'pct', 'ms'}, 'Value', 'pct', 'ValueChangedFcn', @(~,~) redraw()) ;

uilabel(pl, 'Text', '表示', 'FontWeight', 'bold') ;
cbAlign    = uicheckbox(pl, 'Text', '動作開始の位置を 0 にそろえる', 'Value', true, ...
    'ValueChangedFcn', @(~,~) redraw()) ;
cbEvent    = uicheckbox(pl, 'Text', '局面の印を描く', 'Value', true, ...
    'ValueChangedFcn', @(~,~) redraw()) ;
cbMean     = uicheckbox(pl, 'Text', '条件平均を太線で重ねる', 'Value', false, ...
    'ValueChangedFcn', @(~,~) redraw()) ;
cbMeanOnly = uicheckbox(pl, 'Text', '平均だけを描く（試行を隠す）', 'Value', false, ...
    'ValueChangedFcn', @(~,~) redraw()) ;
uibutton(pl, 'Text', '図を保存（PNG）', 'ButtonPushedFcn', @(~,~) saveFigure()) ;
uilabel(pl, 'Text', '条件の平均（この被験者）', 'FontWeight', 'bold') ;
taSummary = uitextarea(pl, 'Editable', 'off', 'FontName', 'Menlo', 'FontSize', 11) ;

% ---- 右：上から X・Y・Z・速さ ----
gr = uigridlayout(gl, [4 1]) ;
gr.RowSpacing = 4 ;
ax = gobjects(1, 4) ;
for ip = 1:4
    ax(ip) = uiaxes(gr) ;
end

redraw() ;

%% 入れ子関数（画面の操作で呼ばれる）
    function redraw()
        selSubject = lbSubject.Value ;
        isPct      = strcmp(ddTime.Value, 'pct') ;
        for ip = 1:4
            cla(ax(ip)) ; hold(ax(ip), 'on') ; grid(ax(ip), 'on') ;
        end
        legendHandle = gobjects(0) ;
        legendText   = {} ;
        summaryText  = {'条件      ▲ %   ● %   MT ms'} ;

        for jc = 1:nCondition
            if ~cbCondition(jc).Value, continue, end
            idx = find([N.Subject] == selSubject & strcmp({N.Condition}, ConditionNameArray{jc})) ;
            col = ConditionColor(jc,:) ;
            legendHandle(end+1) = plot(ax(1), NaN, NaN, '-', 'Color', col, 'LineWidth', 2) ; %#ok<AGROW>
            legendText{end+1}   = sprintf('%s（%d 試行）', ConditionLabel{jc}, numel(idx)) ; %#ok<AGROW>
            if isempty(idx), continue, end
            Ev = vertcat(N(idx).EventPct) ;
            Ms = vertcat(N(idx).EventMs) ;
            summaryText{end+1} = sprintf('%-9s %4.0f  %4.0f  %5.0f', ...
                ConditionLabel{jc}, mean(Ev(:,2)), mean(Ev(:,3)), mean(Ms(:,4))) ; %#ok<AGROW>

            % 各試行
            if ~cbMeanOnly.Value
                for k = idx
                    [t, Y, tEv] = trialCurve(k, isPct) ;
                    for ip = 1:4
                        plot(ax(ip), t, Y(:,ip), '-', 'Color', [col 0.35], 'LineWidth', 0.8) ;
                        if cbEvent.Value, drawEvents(ax(ip), t, Y(:,ip), tEv, col, 4) ; end
                    end
                end
            end

            % 条件平均：正規化した時間（0〜100 %）の各点で平均する
            %   実時間の表示では、平均の線の時間軸を、その条件の平均の MT に伸ばして描く
            if cbMean.Value || cbMeanOnly.Value
                Ym = zeros(numel(pct), 4) ;
                for k = idx
                    Ym = Ym + normCurve(k) ;
                end
                Ym = Ym / numel(idx) ;
                if isPct
                    t   = pct ;
                    tEv = mean(Ev(:,2:3), 1) ;
                else
                    t   = pct / 100 * mean(Ms(:,4)) ;
                    tEv = mean(Ms(:,2:3), 1) ;
                end
                for ip = 1:4
                    plot(ax(ip), t, Ym(:,ip), '-', 'Color', col, 'LineWidth', 3) ;
                    if cbEvent.Value, drawEvents(ax(ip), t, Ym(:,ip), tEv, col, 8) ; end
                end
            end
        end

        for ip = 1:4
            ylabel(ax(ip), PanelLabel{ip}) ;
            if isPct
                xlim(ax(ip), [0 100]) ;
            else
                xlim(ax(ip), 'auto') ;
            end
        end
        if isPct
            xlabel(ax(4), '動作開始からの時間（% MT：動作開始 = 0、ピーク = 100）') ;
        else
            xlabel(ax(4), '動作開始からの時間 (ms)') ;
        end
        title(ax(1), sprintf('被験者 S%02d　　▲ フック頂点　● ループ最深点', selSubject), 'FontWeight', 'normal') ;
        legend(ax(1), legendHandle, legendText, 'Location', 'best') ;
        taSummary.Value = summaryText ;
    end

    function Y = normCurve(k)
        % 正規化した 1 試行の [X Y Z 速さ]（nPoint × 4）
        P = N(k).XYZ ;
        if cbAlign.Value, P = P - P(1,:) ; end
        Y = [P N(k).Speed] ;
    end

    function [t, Y, tEv] = trialCurve(k, isPct)
        % 表示の時間軸に合わせた 1 試行の [X Y Z 速さ] と、▲ ● の時点
        if isPct
            t   = pct ;
            Y   = normCurve(k) ;
            tEv = N(k).EventPct(2:3) ;
        else
            P = N(k).XYZRaw ;
            if cbAlign.Value, P = P - P(1,:) ; end
            t   = N(k).TimeMs ;
            Y   = [P N(k).SpeedRaw] ;
            tEv = N(k).EventMs(2:3) ;
        end
    end

    function drawEvents(a, t, y, tEv, col, ms)
        % ▲ フック頂点・● ループ最深点（その時点の値を線から読む）
        for e = 1:2
            plot(a, tEv(e), interp1(t, y, tEv(e)), EventMarker{e}, 'MarkerSize', ms, ...
                'MarkerFaceColor', col, 'MarkerEdgeColor', col) ;
        end
    end

    function saveFigure()
        if ~exist(outFolder, 'dir'), mkdir(outFolder) ; end
        base = sprintf('top_norm_viewer_S%02d_%s_%s', lbSubject.Value, ddTime.Value, ...
            char(datetime('now', 'Format', 'yyyyMMdd_HHmmss'))) ;
        exportapp(fig, fullfile(outFolder, [base '.png'])) ;
        uialert(fig, sprintf('%s に保存しました', fullfile(outFolder, [base '.png'])), '保存', 'Icon', 'success') ;
    end

end