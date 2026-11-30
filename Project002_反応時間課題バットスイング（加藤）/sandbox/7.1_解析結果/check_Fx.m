% S05・単純反応・Trial 12 の Fx から、動作開始（RT）が定義どおりに決まっているかを目で確かめる
here = fileparts(mfilename('fullpath')) ;                                  % このスクリプトのフォルダ
an   = fullfile(here, '..', '..', 'Experiments', 'Main experiments', '03_Analysis') ;
addpath(an)                                   % parameters.m を使う
Prm = parameters ;
S = load(fullfile(an, 'x3_DataChecked', 'Data05.mat')) ;
d = S.DataArray(12, 2) ;                      % 行 = 試行、列 = 条件（2：simple）
R = load(fullfile(an, 'x5_SingleTrialAnalysisResultsChecked', 'SingleTrialAnalysisResults05.mat')) ;
r = R.SingleTrialResultArray(12, 2) ;

fsA  = d.AnalogFs ;                                                   % 1000 Hz
tCue = find(d.LEDData(:, 2) > Prm.Cue.GoThresholdV, 1, 'first') ;    % 1度目の Go 刺激

% m3 と同じ処理：末尾の NaN を除き、50 Hz でローパスして前後方向を合成
last = find(~any(isnan(d.Force1), 2) & ~any(isnan(d.Force2), 2), 1, 'last') ;
[b, a] = butter(2, Prm.RT.FxFc/(fsA/2)) ;
F1f = filtfilt(b, a, d.Force1(1:last, :)) ;
F2f = filtfilt(b, a, d.Force2(1:last, :)) ;
fx  = F1f(:, 1) + F2f(:, 1) ;

nBase   = round(Prm.RT.BaseSec * fsA) ;
fxBase  = median(fx(tCue-nBase : tCue-1)) ;                          % 基準値（Go 刺激前 0.5 s の中央値）
fz2Base = median(F2f(tCue-nBase : tCue-1, 3)) ;
tFC = tCue - 1 + find(F2f(tCue:end, 3) > fz2Base + Prm.RT.FootContactN, 1, 'first') ;   % 踏み込み足の接地
[pk, iPk] = max(fx(tCue:tFC)) ;  iPk = iPk + tCue - 1 ;              % 接地までの最大値
fxThr = fxBase + Prm.RT.FxRatio * (pk - fxBase) ;                    % 閾値

isOver = fx > fxThr ;  nDur = round(Prm.RT.DurMs/1000 * fsA) ;
for k = tCue+1 : tFC-nDur+1
    if ~isOver(k-1) && all(isOver(k : k+nDur-1)), tOn = k ; break, end
end

fprintf('基準値 %.2f N（x5 の値 %.2f）\n', fxBase, r.FxBase)
fprintf('閾値   %.2f N（x5 の値 %.2f）\n', fxThr,  r.FxThr)
fprintf('ピーク %.1f N（Go 刺激から %d ms）、接地 %d ms\n', pk, iPk-tCue, tFC-tCue)
fprintf('RT     %d ms（x5 の値 %d）\n', tOn-tCue, r.RTForce)

t = ((1:numel(fx))' - tCue) / fsA * 1000 ;   % Go 刺激からの時間 [ms]
w = t >= -600 & t <= 600 ;
figure('Color', 'w')
subplot(2, 1, 1) ; hold on
plot(t(w), fx(w), 'k', 'LineWidth', 1.5)
plot(t(tOn:tOn+nDur-1), fx(tOn:tOn+nDur-1), 'r', 'LineWidth', 4)   % 閾値を続けて超えた 20 ms
plot(t(iPk), pk, 'bo', 'MarkerFaceColor', 'b')
yline(fxBase, ':', '基準値') ;  yline(fxThr, '--', '閾値')
xline(-500, ':', '基準値の窓') ;  xline(0, 'g', 'Go刺激')
xline(t(tOn), 'r', '動作開始') ;  xline(t(tFC), 'b', '接地')
ylabel('Fx（N）')
subplot(2, 1, 2) ; hold on
plot(t(w), F2f(w, 3), 'k', 'LineWidth', 1.5)
yline(fz2Base + Prm.RT.FootContactN, '--', '接地の閾値') ;  xline(t(tFC), 'b', '接地')
ylabel('踏み込み足 Fz（N）') ;  xlabel('Go刺激からの時間（ms）')