function N = load_top_norm(nPoint)
% load_top_norm.m
%
% top マーカーの軌跡を、動作開始（Onset）= 0 %、スイング速度ピーク = 100 % として
% 時間を正規化して返す。そろえるのはこの 2 点だけで、フック頂点・ループ最深点はそろえない。
% top_norm_viewer.m と top_norm_phase_ratio.m が共通で使う。
%
% データ：
%   試行と座標   ../../002_top軌跡/code/load_top_onset.m の Traj
%                （x8 の Go 試行、x3 の top に m3 と同じ前処理、局面の時点は x8 の HT・LT・AT から）
%   速さ         座標を m3 と同じ diff3p（3 点微分）で微分したもののノルム [m/s]
%   正規化       各試行の 動作開始 〜 ピーク を、0〜100 % の nPoint 点に線形補間する
%   局面の時点   フック頂点・ループ最深点を、その試行の MT に対する % で表す
%                （フック頂点 % = HT / MT × 100、ループ最深点 % = (HT + LT) / MT × 100）
%
% 2026-12-09

if nargin < 1, nPoint = 101 ; end   % 0, 1, ..., 100 %

scriptFolder   = fileparts(mfilename('fullpath')) ;
projectFolder  = fullfile(scriptFolder, '..', '..', '..', '..') ;   % code → 02_正規化後 → 002_top軌跡 → sandbox_new → Project002
analysisFolder = fullfile(projectFolder, 'Experiments', 'Main experiments', '03_Analysis') ;
addpath(fullfile(scriptFolder, '..', '..', '01_正規化前', 'code')) ;   % load_top_onset.m
addpath(analysisFolder) ;                                               % diff3p.m

Traj = load_top_onset() ;
pct  = linspace(0, 100, nPoint)' ;

N = struct('Subject', {}, 'Condition', {}, 'Trial', {}, ...
    'XYZ', {}, 'Speed', {}, 'TimeMs', {}, 'XYZRaw', {}, 'SpeedRaw', {}, ...
    'EventPct', {}, 'EventMs', {}) ;

for k = 1:numel(Traj)
    fs  = Traj(k).Fs ;
    iEv = Traj(k).IEvent ;   % [動作開始 フック頂点 ループ最深点 ピーク]（窓の中のフレーム）

    % 速さ：窓全体で微分してから切り出す（端の 3 点微分の影響を避ける）
    vel   = diff3p(Traj(k).XYZ, 1/fs) ;
    speed = sqrt(sum(vel.^2, 2)) ;

    % 動作開始 〜 ピーク（実時間）
    r      = iEv(1):iEv(4) ;
    tMs    = (r - iEv(1))' / fs * 1000 ;   % 動作開始からの時間 [ms]
    mtMs   = tMs(end) ;                    % = MT
    evMs   = (iEv - iEv(1)) / fs * 1000 ;  % [0 HT HT+LT MT]

    % 0〜100 % に正規化（線形補間）
    pctRaw = tMs / mtMs * 100 ;

    N(end+1).Subject = Traj(k).Subject ; %#ok<AGROW>
    N(end).Condition = Traj(k).Condition ;
    N(end).Trial     = Traj(k).Trial ;
    N(end).XYZ       = interp1(pctRaw, Traj(k).XYZ(r,:), pct) ;   % nPoint × 3 [m]（実験室の座標）
    N(end).Speed     = interp1(pctRaw, speed(r), pct) ;           % nPoint × 1 [m/s]
    N(end).TimeMs    = tMs ;                                      % 実時間の表示用
    N(end).XYZRaw    = Traj(k).XYZ(r,:) ;
    N(end).SpeedRaw  = speed(r) ;
    N(end).EventPct  = evMs / mtMs * 100 ;   % [0 フック頂点% ループ最深点% 100]
    N(end).EventMs   = evMs ;                % [0 HT HT+LT MT] [ms]
end

fprintf('動作開始 = 0 %%、ピーク = 100 %% で正規化しました：%d 試行（%d 点）\n', numel(N), nPoint) ;
end