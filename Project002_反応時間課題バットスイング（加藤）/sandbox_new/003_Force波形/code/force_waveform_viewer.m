function force_waveform_viewer()
% force_waveform_viewer.m
%
% フィルタ後の床反力の波形を、被験者ごとに全試行重ねて描き、条件を出し入れして見比べるツール。
% 上段に後ろ足（プレート 1）、下段に踏み込み足（プレート 2）を描く。
% 時間の 0（基準）は、キュー・動作開始・スイング速度ピークから選ぶ。
% データの抜き出しは load_force.m。
%
% 使い方：code フォルダで force_waveform_viewer を実行する。
%
% 2026-12-08（同日、踏み込み足接地の印を追加）

%% 設定
ConditionNameArray = {'free', 'simple', 'gonogo', 'gostop'} ;
ConditionLabel     = {'Free', 'Simple', 'Go/No-go', 'Go/Stop'} ;
ConditionColor     = [0.40 0.40 0.40 ;    % free    灰
                      0.00 0.45 0.70 ;    % simple  青
                      0.90 0.62 0.00 ;    % gonogo  橙
                      0.80 0.20 0.20] ;   % gostop  赤

% 局面の印：キュー・動作開始（白抜き）・フック頂点・ループ最深点・ピーク・踏み込み足接地（白抜き）
EventMarker = {'x', 'o', '^', 'o', 'p', 's'} ;
nEvent      = numel(EventMarker) ;

% 成分：Force の列（[Fx1 Fy1 Fz1 Fx2 Fy2 Fz2]）のうち、上段（後ろ足）と下段（踏み込み足）に使う列
ComponentItems  = {'Fz（鉛直）', 'Fx（X：投手方向）', 'Fy（Y）'} ;
ComponentColumn = [3 6 ; 1 4 ; 2 5] ;

% 基準：IEvent の何番目を時間の 0 にするか
BaseItems = {'キュー', '動作開始', 'スイング速度ピーク'} ;
BaseEvent = [1 2 5] ;
BaseXLim  = [-0.5 1.5 ; -0.5 1.2 ; -1.2 0.3] ;   % 基準ごとの表示範囲の初期値 [s]

scriptFolder = fileparts(mfilename('fullpath')) ;
outFolder    = fullfile(scriptFolder, '..', 'output') ;

%% データ
Wave = load_force() ;
SubjectArray = unique([Wave.Subject]) ;
nCondition   = numel(ConditionNameArray) ;
fsA          = Wave(1).Fs ;              % 1000 Hz（全試行で同じ）
nWin         = numel(Wave(1).T) ;

%% 画面を作る
fig = uifigure('Name', 'Force waveform（フィルタ後の床反力）', 'Position', [80 60 1250 820]) ;
gl  = uigridlayout(fig, [1 2]) ;
gl.ColumnWidth = {250, '1x'} ;

% ---- 左：操作パネル ----
pl = uigridlayout(gl, [21 1]) ;
pl.RowHeight = {20, '1x', 20, 22, 22, 22, 22, 20, 22, 20, 22, 20, 22, 22, 22, 22, 22, 20, 22, 44, 30} ;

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

uilabel(pl, 'Text', '成分', 'FontWeight', 'bold') ;
ddComponent = uidropdown(pl, 'Items', ComponentItems, 'ItemsData', 1:numel(ComponentItems), ...
    'Value', 1, 'ValueChangedFcn', @(~,~) redraw()) ;

uilabel(pl, 'Text', '時間の 0（基準）', 'FontWeight', 'bold') ;
ddBase = uidropdown(pl, 'Items', BaseItems, 'ItemsData', 1:numel(BaseItems), ...
    'Value', 1, 'ValueChangedFcn', @(~,~) changeBase()) ;

uilabel(pl, 'Text', '表示範囲 [s]（左・右）', 'FontWeight', 'bold') ;
glRange = uigridlayout(pl, [1 2], 'Padding', [0 0 0 0]) ;
efXMin = uieditfield(glRange, 'numeric', 'Value', BaseXLim(1,1), 'ValueChangedFcn', @(~,~) redraw()) ;
efXMax = uieditfield(glRange, 'numeric', 'Value', BaseXLim(1,2), 'ValueChangedFcn', @(~,~) redraw()) ;

cbBW       = uicheckbox(pl, 'Text', '体重で割る（BW）', 'Value', true, ...
    'ValueChangedFcn', @(~,~) redraw()) ;
cbEvent    = uicheckbox(pl, 'Text', '局面の印を描く', 'Value', true, ...
    'ValueChangedFcn', @(~,~) redraw()) ;
cbMean     = uicheckbox(pl, 'Text', '条件平均を太線で重ねる', 'Value', false, ...
    'ValueChangedFcn', @(~,~) redraw()) ;
cbMeanOnly = uicheckbox(pl, 'Text', '平均だけを描く（試行を隠す）', 'Value', false, ...
    'ValueChangedFcn', @(~,~) redraw()) ;
cbSameY    = uicheckbox(pl, 'Text', '上下段の縦軸をそろえる', 'Value', true, ...
    'ValueChangedFcn', @(~,~) redraw()) ;

uilabel(pl, 'Text', 'クリックした試行', 'FontWeight', 'bold') ;
lblPicked = uilabel(pl, 'Text', '（線をクリックすると表示）') ;
uilabel(pl, 'Text', {'× キュー　○ 動作開始　□ 踏み込み足接地', '▲ フック頂点　● ループ最深点　星 ピーク'}, ...
    'FontSize', 11) ;
uibutton(pl, 'Text', '図を保存（PNG）', 'ButtonPushedFcn', @(~,~) saveFigure()) ;

% ---- 右：上段 後ろ足、下段 踏み込み足 ----
ga = uigridlayout(gl, [2 1]) ;
ax(1) = uiaxes(ga) ;
ax(2) = uiaxes(ga) ;
PlateName = {'後ろ足（プレート 1）', '踏み込み足（プレート 2）'} ;

pickedLine = gobjects(0) ;   % クリックで太くした線
redraw() ;

%% 入れ子関数（画面の操作で呼ばれる）
    function changeBase()
        % 基準を変えたら、表示範囲をその基準の初期値に戻す
        efXMin.Value = BaseXLim(ddBase.Value, 1) ;
        efXMax.Value = BaseXLim(ddBase.Value, 2) ;
        redraw() ;
    end

    function redraw()
        selSubject = lbSubject.Value ;
        iBaseEv    = BaseEvent(ddBase.Value) ;
        xRange     = [efXMin.Value efXMax.Value] ;
        if xRange(1) >= xRange(2)
            uialert(fig, '表示範囲は「左 < 右」にしてください', '表示範囲') ;
            return
        end
        % 表示範囲を、基準からのサンプル数で表す（平均を取る共通の時間軸）
        gAxis = (round(xRange(1)*fsA) : round(xRange(2)*fsA))' ;
        pickedLine = gobjects(0) ;
        lblPicked.Text = '（線をクリックすると表示）' ;

        for p = 1:2
            cla(ax(p)) ; hold(ax(p), 'on') ; grid(ax(p), 'on') ;
            legendHandle = gobjects(0) ;
            legendText   = {} ;
            col6 = ComponentColumn(ddComponent.Value, p) ;   % Force の列

            for jc = 1:nCondition
                if ~cbCondition(jc).Value, continue, end
                idx = find([Wave.Subject] == selSubject & strcmp({Wave.Condition}, ConditionNameArray{jc})) ;
                idx = idx(arrayfun(@(k) ~isnan(Wave(k).IEvent(iBaseEv)), idx)) ;   % 基準の時点がある試行だけ
                col = ConditionColor(jc,:) ;
                legendHandle(end+1) = plot(ax(p), NaN, NaN, '-', 'Color', col, 'LineWidth', 2) ; %#ok<AGROW>
                legendText{end+1}   = sprintf('%s（%d 試行）', ConditionLabel{jc}, numel(idx)) ; %#ok<AGROW>
                if isempty(idx), continue, end

                % 各試行を基準の時点にそろえ、表示範囲を切り出す（行 = 時刻、列 = 試行）
                Y   = nan(numel(gAxis), numel(idx)) ;
                IEv = nan(numel(idx), nEvent) ;   % 基準からのサンプル数
                for j = 1:numel(idx)
                    w   = Wave(idx(j)) ;
                    iW  = w.IEvent(iBaseEv) + gAxis ;    % 窓の中の位置
                    ok  = iW >= 1 & iW <= nWin ;
                    Y(ok,j)  = scaleForce(w, col6, iW(ok)) ;
                    IEv(j,:) = w.IEvent - w.IEvent(iBaseEv) ;
                end
                tPlot = gAxis / fsA ;

                if ~cbMeanOnly.Value
                    for j = 1:numel(idx)
                        k = idx(j) ;
                        h = plot(ax(p), tPlot, Y(:,j), '-', 'Color', [col 0.35], 'LineWidth', 0.8) ;
                        h.ButtonDownFcn = @(src,~) pickTrial(src, k) ;
                        if cbEvent.Value, drawEvents(ax(p), tPlot, Y(:,j), IEv(j,:), gAxis, col, 5) ; end
                    end
                end

                % 条件平均：基準からの実時間で平均する。局面の印は、各時点の平均の位置
                if cbMean.Value || cbMeanOnly.Value
                    Ym = mean(Y, 2, 'omitnan') ;
                    plot(ax(p), tPlot, Ym, '-', 'Color', col, 'LineWidth', 3, 'HitTest', 'off') ;
                    if cbEvent.Value
                        drawEvents(ax(p), tPlot, Ym, round(mean(IEv, 1, 'omitnan')), gAxis, col, 9) ;
                    end
                end
            end

            xline(ax(p), 0, 'k--', 'HitTest', 'off') ;
            xlim(ax(p), xRange) ;
            xlabel(ax(p), sprintf('%sからの時間 (s)', BaseItems{ddBase.Value})) ;
            if cbBW.Value, unitText = 'BW' ; else, unitText = 'N' ; end
            compText = extractBefore(ComponentItems{ddComponent.Value}, '（') ;
            ylabel(ax(p), sprintf('%s (%s)', compText, unitText)) ;
            title(ax(p), sprintf('S%02d　%s　%s', selSubject, PlateName{p}, ComponentItems{ddComponent.Value}), ...
                'FontWeight', 'normal') ;
            legend(ax(p), legendHandle, legendText, 'Location', 'northeastoutside') ;
        end

        % 上下段の縦軸をそろえる
        ylim(ax(1), 'auto') ; ylim(ax(2), 'auto') ;
        if cbSameY.Value
            yl = [ylim(ax(1)) ; ylim(ax(2))] ;
            ylim(ax(1), [min(yl(:,1)) max(yl(:,2))]) ;
            ylim(ax(2), [min(yl(:,1)) max(yl(:,2))]) ;
        end
    end

    function y = scaleForce(w, col6, iW)
        % 1 試行の 1 成分を取り出し、表示の設定（体重で割るか）に合わせる
        y = double(w.Force(iW, col6)) ;
        if cbBW.Value, y = y / w.BW ; end
    end

    function drawEvents(a, tPlot, y, iEv, gAxis, col, ms)
        % 局面の印を、その時点の波形の上に打つ（表示範囲の外と、時点がない試行は描かない）
        for e = 1:nEvent
            if isnan(iEv(e)), continue, end
            r = iEv(e) - gAxis(1) + 1 ;
            if r < 1 || r > numel(gAxis) || isnan(y(r)), continue, end
            if any(e == [2 6]), face = 'w' ; elseif e == 1, face = 'none' ; else, face = col ; end   % 動作開始・接地は白抜き
            plot(a, tPlot(r), y(r), EventMarker{e}, 'MarkerSize', ms, ...
                'MarkerFaceColor', face, 'MarkerEdgeColor', col, 'LineWidth', 1, 'HitTest', 'off') ;
        end
    end

    function pickTrial(src, k)
        % クリックした線を太くし、試行の情報を出す（前に選んだ線は元に戻す）
        if ~isempty(pickedLine) && isvalid(pickedLine)
            pickedLine.LineWidth = 0.8 ;
            pickedLine.Color(4)  = 0.35 ;
        end
        src.LineWidth = 2.5 ;
        src.Color(4)  = 1 ;
        pickedLine = src ;
        jc = strcmp(ConditionNameArray, Wave(k).Condition) ;
        lblPicked.Text = sprintf('S%02d %s　Trial %d', Wave(k).Subject, ConditionLabel{jc}, Wave(k).Trial) ;
    end

    function saveFigure()
        if ~exist(outFolder, 'dir'), mkdir(outFolder) ; end
        base = sprintf('force_waveform_S%02d_%s_%s', lbSubject.Value, ...
            extractBefore(ComponentItems{ddComponent.Value}, '（'), char(datetime('now', 'Format', 'yyyyMMdd_HHmmss'))) ;
        exportapp(fig, fullfile(outFolder, [base '.png'])) ;
        uialert(fig, sprintf('%s に保存しました', fullfile(outFolder, [base '.png'])), '保存', 'Icon', 'success') ;
    end

end