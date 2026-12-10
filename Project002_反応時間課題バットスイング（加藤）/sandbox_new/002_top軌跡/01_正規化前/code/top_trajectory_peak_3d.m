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