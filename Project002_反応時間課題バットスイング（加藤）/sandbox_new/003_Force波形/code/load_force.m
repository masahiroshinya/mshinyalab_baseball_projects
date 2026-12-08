function Wave = load_force()
% load_force.m
%
% 床反力（2 枚のフォースプレートの Fx・Fy・Fz）を、m3 と同じフィルタをかけて
% キューの前後で抜き出して返す。force_waveform_viewer.m が使う。
%
% データ：
%   試行の選別と時刻   x8_StatTable/StatTable.mat の TrialTable
%                      （Go 試行で、x8 の除外のあと PeakFz1_BW・PeakFz2_BW が NaN でない試行）
%   床反力             x3_DataChecked/DataNN.mat の DataArray(Trial, 条件).Force1 / Force2
%                      （Force1 = プレート 1・後ろ足、Force2 = プレート 2・踏み込み足、[N]、1000 Hz）
%                      m3 の Fz と同じ前処理：末尾の NaN を切る → 30 Hz 2 次 Butterworth の filtfilt
%   抜き出す区間       キュー − PreSec 〜 キュー + PostSec（全試行で同じ長さ、記録の外は NaN）
%   局面の時点         キュー     ＝ TCueMarker をアナログのサンプル番号に直した時点（x7_3 と同じ）
%                      動作開始   ＝ SwingOnsetForce（アナログのサンプル番号）
%                      ピーク     ＝ TPeakVelTop をアナログのサンプル番号に直した時点
%                      ループ最深点 ＝ ピーク − AT、フック頂点 ＝ ループ最深点 − LT（x8 の時間から逆算）
%                      踏み込み足接地 ＝ m3 と同じ求め方（Fz2 を 50 Hz でフィルタし、キュー後に
%                                     「キュー前 0.5 s の中央値 + 50 N」を初めて超えた点）。m3 は保存しないので求め直す
%
% 全被験者の x3 を読むが、数秒で終わるのでキャッシュは作らない（毎回 x3・x8 から作り直す）。
%
% 2026-12-08（同日、踏み込み足接地を追加）

%% 設定
PreSec  = 1.0 ;   % キューより前に抜き出す長さ [s]
PostSec = 2.5 ;   % キューより後に抜き出す長さ [s]（RT の最大 約 0.8 s + MT の最大 約 1.1 s より長く）
ConditionNameArray = {'free', 'simple', 'gonogo', 'gostop'} ;   % x3 の DataArray の列の並び

scriptFolder   = fileparts(mfilename('fullpath')) ;
projectFolder  = fullfile(scriptFolder, '..', '..', '..') ;   % code → 003_… → sandbox_new → Project002
analysisFolder = fullfile(projectFolder, 'Experiments', 'Main experiments', '03_Analysis') ;
statPath       = fullfile(analysisFolder, 'x8_StatTable', 'StatTable.mat') ;

%% 抜き出す
Wave = extractWaves(analysisFolder, statPath, ConditionNameArray, PreSec, PostSec) ;
fprintf('%d 試行を読み込みました\n', numel(Wave)) ;
end


%% ローカル関数
function Wave = extractWaves(analysisFolder, statPath, ConditionNameArray, PreSec, PostSec)
% x8 で床反力が残った Go 試行について、x3 の Force1 / Force2 をフィルタして
% キュー − PreSec 〜 キュー + PostSec を抜き出す

addpath(analysisFolder) ;   % parameters.m
Prm = parameters ;

load(statPath, 'TrialTable') ;
T = TrialTable(TrialTable.IsGo & ~isnan(TrialTable.PeakFz1_BW) & ~isnan(TrialTable.PeakFz2_BW), :) ;

Wave = struct('Subject', {}, 'Condition', {}, 'Trial', {}, 'Fs', {}, 'T', {}, ...
              'Force', {}, 'BW', {}, 'IEvent', {}) ;

for iSubject = unique(T.Subject)'
    fprintf('S%02d の x3 を読み込み中...\n', iSubject) ;
    S  = load(fullfile(analysisFolder, 'x3_DataChecked', sprintf('Data%02d.mat', iSubject)), 'DataArray') ;
    Ts = T(T.Subject == iSubject, :) ;

    for r = 1:height(Ts)
        iCondition = find(strcmp(ConditionNameArray, Ts.Condition(r))) ;
        Data = S.DataArray(Ts.Trial(r), iCondition) ;
        fs   = Data.FrameRate ;   % マーカー 250 Hz
        fsA  = Data.AnalogFs ;    % 床反力 1000 Hz

        % m3 と同じ前処理：末尾の NaN を切り落とし、30 Hz 2 次でローパス（filtfilt）
        F = [Data.Force1 Data.Force2] ;   % [Fx1 Fy1 Fz1 Fx2 Fy2 Fz2]
        lastValid = find(~any(isnan(F), 2), 1, 'last') ;
        F = F(1:lastValid, :) ;
        if isempty(F) || any(isnan(F(:)))
            fprintf(2, '  （注意）S%02d %s Trial %d：床反力の途中に NaN があるので飛ばします\n', ...
                iSubject, Ts.Condition(r), Ts.Trial(r)) ;
            continue
        end
        [b, a] = butter(2, Prm.Fc/(fsA/2)) ;
        Ff = filtfilt(b, a, F) ;   % 描く波形（30 Hz）

        % 踏み込み足接地：m3 と同じく、Fz2 を 50 Hz（Prm.RT.FxFc）でフィルタした波形で求める
        iCueA  = round(Ts.TCueMarker(r) / fs * fsA) ;   % x7_3 と同じ換算
        [bR, aR] = butter(2, Prm.RT.FxFc/(fsA/2)) ;
        fz2R   = filtfilt(bR, aR, F(:,6)) ;
        nBase  = round(Prm.RT.BaseSec * fsA) ;
        fz2Base = median(fz2R(max(1, iCueA-nBase) : iCueA-1)) ;
        iFCA   = find(fz2R(iCueA:end) > fz2Base + Prm.RT.FootContactN, 1, 'first') + iCueA - 1 ;
        if isempty(iFCA), iFCA = NaN ; end

        % 局面の時点（試行の先頭からのアナログのサンプル番号）
        iOnsetA = Ts.SwingOnsetForce(r) ;
        if ~isnan(Ts.HookTime_ms(r))   % top と RT の除外で落ちていない試行だけ
            iPeakA = round(Ts.TPeakVelTop(r) / fs * fsA) ;
            iLoopA = iPeakA - round(Ts.AccelTime_ms(r) / 1000 * fsA) ;
            iHookA = iLoopA - round(Ts.LoopTime_ms(r)  / 1000 * fsA) ;
        else
            [iPeakA, iLoopA, iHookA] = deal(NaN) ;
        end

        % 窓：キュー − PreSec 〜 キュー + PostSec（記録の外は NaN）
        nPre  = round(PreSec  * fsA) ;
        nPost = round(PostSec * fsA) ;
        iWin  = iCueA + (-nPre:nPost)' ;
        valid = iWin >= 1 & iWin <= size(Ff,1) ;
        Fw    = nan(numel(iWin), 6, 'single') ;
        Fw(valid,:) = Ff(iWin(valid),:) ;

        Wave(end+1).Subject = iSubject ; %#ok<AGROW>
        Wave(end).Condition = char(Ts.Condition(r)) ;
        Wave(end).Trial     = Ts.Trial(r) ;
        Wave(end).Fs        = fsA ;
        Wave(end).T         = (-nPre:nPost)' / fsA ;   % キューからの時間 [s]
        Wave(end).Force     = Fw ;                     % [Fx1 Fy1 Fz1 Fx2 Fy2 Fz2] [N]（single）
        Wave(end).BW        = Ts.BWest_N(r) ;          % x8 の推定体重 [N]
        Wave(end).IEvent    = [iCueA iOnsetA iHookA iLoopA iPeakA iFCA] - iCueA + nPre + 1 ;   % 窓の中の位置
        %  [キュー 動作開始 フック頂点 ループ最深点 ピーク 踏み込み足接地]
    end
    clear S
end
end