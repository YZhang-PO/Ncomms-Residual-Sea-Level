clc; clear; close all;

%% ============================================================
%  Table 1 update:
%  raw and detrended correlation between ensemble residual and observed DSSLa
%  Robust version: automatically reads time/SSLa variables from each site file
%% ============================================================

%% --- Load common files ---
load('Figure2_3x3_7Locations_Components_20250219.mat')
load('ResidualTrendsWithErrors_20250219.mat')
load('DeepStericSeaLevel_Trends_Error.mat','Trend_DSSL','Error_DSSL')
load('FN_UniformGrid1x1_Residual_ARGOensemble_05_22.mat','TIME_ALL')

TREND(:,1) = Trends_R_E;
TREND(:,2) = Trend_DSSL;

ERROR(:,1) = Errors_R_E;
ERROR(:,2) = Error_DSSL;

%% --- Site info ---
locNames = {'BATS','HOT','RAPIDwest','RAPIDmarwest','RAPIDeast','MOVE1','MOVE3'};

siteFiles = { ...
    'Z_SSL_BATS_rho.mat', ...
    'Z_SSL_HOTS_rho.mat', ...
    'Z_SSL_RAPIDwest_rho.mat', ...
    'Z_SSL_RAPIDmarwest_rho.mat', ...
    'Z_SSL_RAPIDeast_rho.mat', ...
    'Z_SSL_MOVE1_rho.mat', ...
    'Z_SSL_MOVE3_rho.mat'};

nLoc = numel(locNames);

%% --- Preallocate ---
Std_Ens      = nan(nLoc,1);
Std_Obs      = nan(nLoc,1);

R_raw        = nan(nLoc,1);
P_raw        = nan(nLoc,1);

R_detr       = nan(nLoc,1);
P_detr       = nan(nLoc,1);

Npoints      = nan(nLoc,1);

%% ============================================================
%  Main loop
%% ============================================================
for i = 1:nLoc

    % ---------- residual series ----------
    res_raw  = Residual_ensemble.(locNames{i})(:);
    res_anom = res_raw - nanmean(res_raw);
    res_sm   = movmean(res_anom, 12, 'omitnan');
    t_res    = TIME_ALL(:);

    % ---------- load observed site file ----------
    S = load(siteFiles{i});

    % find time variable automatically
    timeVar = [];
    sslaVar = [];

    fn = fieldnames(S);
    for k = 1:numel(fn)
        vname = fn{k};

        % find TIME_* variable
        if startsWith(vname,'TIME','IgnoreCase',true)
            timeVar = S.(vname);
        end

        % find SSLa_* variable
        if contains(vname,'SSLa','IgnoreCase',true)
            sslaVar = S.(vname);
        end
    end

    if isempty(timeVar)
        error('No TIME variable found in %s', siteFiles{i});
    end
    if isempty(sslaVar)
        error('No SSLa variable found in %s', siteFiles{i});
    end

    t_obs   = timeVar(:);
    obs_raw = sslaVar(:);

    % special handling for RAPIDmarwest if needed
    if strcmp(locNames{i}, 'RAPIDmarwest')
        nuse = min([numel(t_obs), numel(obs_raw), 196]);
        t_obs   = t_obs(1:nuse);
        obs_raw = obs_raw(1:nuse);
    else
        nuse = min(numel(t_obs), numel(obs_raw));
        t_obs   = t_obs(1:nuse);
        obs_raw = obs_raw(1:nuse);
    end

    % ---------- smooth obs ----------
    obs_sm = movmean(obs_raw, 12, 'omitnan');

    % ---------- interpolate obs to residual time ----------
    obs_on_res = interp1(t_obs, obs_sm, t_res);

    % ---------- overlap ----------
    mask = ~isnan(res_sm) & ~isnan(obs_on_res);
    x = res_sm(mask);
    y = obs_on_res(mask);

    Npoints(i) = sum(mask);

    if Npoints(i) < 3
        continue
    end

    % ---------- std ----------
    Std_Ens(i) = std(x, 'omitnan');
    Std_Obs(i) = std(y, 'omitnan');

    % ---------- raw correlation ----------
    [Rmat, Pmat] = corrcoef(x, y);
    R_raw(i) = Rmat(1,2);
    P_raw(i) = Pmat(1,2);

    % ---------- detrended correlation ----------
    x_dt = detrend(x);
    y_dt = detrend(y);

    [Rmat_dt, Pmat_dt] = corrcoef(x_dt, y_dt);
    R_detr(i) = Rmat_dt(1,2);
    P_detr(i) = Pmat_dt(1,2);
end

%% --- trends from existing files ---
trendEns   = TREND(1:7,1);
trendObs   = TREND(1:7,2);
CI_Ens_95  = ERROR(1:7,1);
CI_Obs_95  = ERROR(1:7,2);

%% --- significance stars ---
sig_raw  = cell(nLoc,1);
sig_detr = cell(nLoc,1);

for i = 1:nLoc
    sig_raw{i}  = p_to_stars(P_raw(i));
    sig_detr{i} = p_to_stars(P_detr(i));
end

%% --- numeric table ---
StatsTable = table( ...
    locNames', ...
    Std_Ens, ...
    Std_Obs, ...
    trendEns, CI_Ens_95, ...
    trendObs, CI_Obs_95, ...
    R_raw, P_raw, ...
    R_detr, P_detr, ...
    Npoints, ...
    'VariableNames', { ...
    'Location', ...
    'Std_res_mm', ...
    'Std_obs_mm', ...
    'Trend_res_mm_per_yr', 'Trend_res_CI95_mm_per_yr', ...
    'Trend_obs_mm_per_yr', 'Trend_obs_CI95_mm_per_yr', ...
    'R_raw', 'P_raw', ...
    'R_detrended', 'P_detrended', ...
    'N'});

disp(StatsTable)

%% --- manuscript-style strings ---
TrendRes_str = strings(nLoc,1);
TrendObs_str = strings(nLoc,1);
Rraw_str     = strings(nLoc,1);
Rdetr_str    = strings(nLoc,1);

for i = 1:nLoc
    TrendRes_str(i) = sprintf('%.2f ± %.2f', trendEns(i), CI_Ens_95(i));
    TrendObs_str(i) = sprintf('%.2f ± %.2f', trendObs(i), CI_Obs_95(i));

    if isnan(R_raw(i))
        Rraw_str(i) = "";
    else
        Rraw_str(i) = sprintf('%.2f%s', R_raw(i), sig_raw{i});
    end

    if isnan(R_detr(i))
        Rdetr_str(i) = "";
    else
        Rdetr_str(i) = sprintf('%.2f%s', R_detr(i), sig_detr{i});
    end
end

Table_for_Manuscript = table( ...
    locNames', ...
    Std_Ens, ...
    Std_Obs, ...
    TrendRes_str, ...
    TrendObs_str, ...
    Rraw_str, ...
    Rdetr_str, ...
    Npoints, ...
    'VariableNames', { ...
    'Location', ...
    'Std_res_mm', ...
    'Std_obs_mm', ...
    'Trend_res_mm_per_yr_95CI', ...
    'Trend_obs_mm_per_yr_95CI', ...
    'r', ...
    'r_detrended', ...
    'N'});

disp(Table_for_Manuscript)

% writetable(StatsTable, 'Table1_stats_with_detrended_correlation_numeric.csv');
% writetable(Table_for_Manuscript, 'Table1_stats_with_detrended_correlation_manuscript.csv');

%% ============================================================
function stars = p_to_stars(p)
    if isnan(p)
        stars = '';
    elseif p < 0.01
        stars = '**';
    elseif p < 0.05
        stars = '*';
    else
        stars = '';
    end
end