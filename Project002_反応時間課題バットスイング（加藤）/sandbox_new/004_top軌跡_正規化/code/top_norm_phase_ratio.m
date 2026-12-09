% top_norm_phase_ratio.m
%
% 動作開始 = 0 %、スイング速度ピーク = 100 % としたときに、
% フック頂点・ループ最深点が何 % の位置に来るか（＝ MT の中の HT・LT・AT の配分）を、
% 被験者 × 条件でまとめる。
%   フック頂点 % = HT / MT × 100
%   ループ最深点 % = (HT + LT) / MT × 100
%   HT・LT・AT の割合 = 各局面の時間 / MT × 100（足すと 100 %）
%
% 出力（../output/）：
%   phase_ratio_subject_condition.csv   被験者 × 条件の平均（試行の平均）
%   phase_ratio_group.png               条件ごとの配分（被験者の平均）と、HT の割合の個人の値
%
% 統計の検定はしない（記述だけ）。
%
% 使い方：code フォルダで top_norm_phase_ratio を実行する。
%
% 2026-12-09

%% 設定
ConditionNameArray = {'free', 'simple', 'gonogo', 'gostop'} ;
ConditionLabel     = {'Free', 'Simple', 'Go/No-go', 'Go/Stop'} ;
PhaseColor         = [0.85 0.33 0.10 ;    % HT
                      0.00 0.45 0.74 ;    % LT
                      0.47 0.67 0.19] ;   % AT

scriptFolder = fileparts(mfilename('fullpath')) ;
outFolder    = fullfile(scriptFolder, '..', 'output') ;
if ~exist(outFolder, 'dir'), mkdir(outFolder) ; end

%% データ
N = load_top_norm() ;
Ev = vertcat(N.EventPct) ;   % [0 フック頂点% ループ最深点% 100]
Ms = vertcat(N.EventMs) ;    % [0 HT HT+LT MT] [ms]

TrialT = table([N.Subject]', string({N.Condition})', [N.Trial]', ...
    Ev(:,2), Ev(:,3), Ms(:,2), Ms(:,3) - Ms(:,2), Ms(:,4) - Ms(:,3), Ms(:,4), ...
    'VariableNames', {'Subject', 'Condition', 'Trial', 'HookPct', 'LoopPct', 'HT_ms', 'LT_ms', 'AT_ms', 'MT_ms'}) ;
TrialT.HTPct = TrialT.HT_ms ./ TrialT.MT_ms * 100 ;   % = HookPct
TrialT.LTPct = TrialT.LT_ms ./ TrialT.MT_ms * 100 ;
TrialT.ATPct = TrialT.AT_ms ./ TrialT.MT_ms * 100 ;

%% 被験者 × 条件の平均
vars = {'HookPct', 'LoopPct', 'HTPct', 'LTPct', 'ATPct', 'HT_ms', 'LT_ms', 'AT_ms', 'MT_ms'} ;
SubjT = groupsummary(TrialT, {'Subject', 'Condition'}, 'mean', vars) ;
SubjT.Properties.VariableNames = regexprep(SubjT.Properties.VariableNames, '^mean_', '') ;
SubjT.Properties.VariableNames{'GroupCount'} = 'nTrial' ;
[~, order] = ismember(SubjT.Condition, string(ConditionNameArray)) ;
SubjT = sortrows(addvars(SubjT, order, 'NewVariableNames', 'CondOrder'), {'Subject', 'CondOrder'}) ;
SubjT.CondOrder = [] ;
writetable(SubjT, fullfile(outFolder, 'phase_ratio_subject_condition.csv')) ;

%% 条件ごとの平均 ± SD（被験者の平均を代表値にする）
SubjectArray = unique(SubjT.Subject) ;
nSubject     = numel(SubjectArray) ;
nCondition   = numel(ConditionNameArray) ;
fprintf('\n条件ごとの平均 ± SD（%d 名、被験者ごとの平均を代表値）\n', nSubject) ;
fprintf('%-9s  %-13s %-13s %-13s %-13s %-13s %-13s\n', '条件', '▲ %', '● %', 'HT %', 'LT %', 'AT %', 'MT ms') ;
M = zeros(nSubject, nCondition, numel(vars)) ;   % 被験者 × 条件 × 指標
for jc = 1:nCondition
    for is = 1:nSubject
        row = SubjT.Subject == SubjectArray(is) & SubjT.Condition == ConditionNameArray{jc} ;
        if any(row)
            M(is, jc, :) = SubjT{row, vars} ;
        else
            M(is, jc, :) = NaN ;
        end
    end
    m = squeeze(mean(M(:, jc, :), 1, 'omitnan')) ;
    s = squeeze(std(M(:, jc, :), 0, 1, 'omitnan')) ;
    fprintf('%-9s  %5.1f ± %4.1f  %5.1f ± %4.1f  %5.1f ± %4.1f  %5.1f ± %4.1f  %5.1f ± %4.1f  %5.0f ± %4.0f\n', ...
        ConditionLabel{jc}, m(1), s(1), m(2), s(2), m(3), s(3), m(4), s(4), m(5), s(5), m(9), s(9)) ;
end

%% 図
fig = figure('Color', 'w', 'Position', [100 100 1100 420]) ;

% 左：MT の中の HT・LT・AT の配分（被験者の平均）
subplot(1, 2, 1) ;
iVar  = [3 4 5] ;   % HTPct, LTPct, ATPct
share = squeeze(mean(M(:, :, iVar), 1, 'omitnan')) ;   % 条件 × 局面
b = barh(1:nCondition, share, 'stacked', 'BarWidth', 0.6) ;
for p = 1:3
    b(p).FaceColor = PhaseColor(p,:) ;
    b(p).EdgeColor = 'none' ;
end
set(gca, 'YDir', 'reverse', 'YTick', 1:nCondition, 'YTickLabel', ConditionLabel, 'TickLength', [0 0]) ;
xlim([0 100]) ; box off
xlabel('動作開始からの時間（% MT）') ;
legend({'HT', 'LT', 'AT'}, 'Location', 'southoutside', 'Orientation', 'horizontal', 'Box', 'off') ;
title(sprintf('MT の中の局面の配分（%d 名の平均）', nSubject), 'FontWeight', 'normal') ;
for jc = 1:nCondition   % 境目の %（▲ フック頂点・● ループ最深点）を書く
    x1 = share(jc,1) ; x2 = share(jc,1) + share(jc,2) ;
    text(x1/2, jc, sprintf('%.0f', share(jc,1)), 'HorizontalAlignment', 'center', 'Color', 'w') ;
    text(x1 + share(jc,2)/2, jc, sprintf('%.0f', share(jc,2)), 'HorizontalAlignment', 'center', 'Color', 'w') ;
    text((x2 + 100)/2, jc, sprintf('%.0f', share(jc,3)), 'HorizontalAlignment', 'center', 'Color', 'w') ;
end

% 右：HT の割合（▲ フック頂点の %）の個人の値と平均
subplot(1, 2, 2) ; hold on
Y = M(:, :, 3) ;   % 被験者 × 条件
plot(1:nCondition, Y', '-o', 'Color', [0.7 0.7 0.7], 'MarkerFaceColor', [0.7 0.7 0.7], 'MarkerSize', 4) ;
errorbar(1:nCondition, mean(Y, 1, 'omitnan'), std(Y, 0, 1, 'omitnan'), '-o', 'Color', 'k', ...
    'MarkerFaceColor', 'k', 'LineWidth', 1.5, 'CapSize', 6) ;
set(gca, 'XTick', 1:nCondition, 'XTickLabel', ConditionLabel) ;
xlim([0.5 nCondition + 0.5]) ; box off
ylabel('HT / MT (%)　＝ ▲ フック頂点の位置') ;
title('HT の割合（灰：個人、黒：平均 ± SD）', 'FontWeight', 'normal') ;

exportgraphics(fig, fullfile(outFolder, 'phase_ratio_group.png'), 'Resolution', 200) ;
fprintf('\n%s に保存しました\n', outFolder) ;