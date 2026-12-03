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