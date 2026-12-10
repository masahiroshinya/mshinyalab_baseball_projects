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