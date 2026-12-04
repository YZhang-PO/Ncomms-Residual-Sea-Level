%% Figure 4 — NEA sea level & components (Obs vs ECCO) + global-mean component backgrounds
clc; clear; close all

%% ===== Load regional time series =====
load('Obs_SSH_NEA.mat')     % provides SSH_NEA_Obs
load('ECCO_SSH_NEA.mat')    % provides SSH_NEA_ECCO

%% ===== Load global-mean component series (from your Fig1e products) =====
% (a) Global mean total sea level (GMSL; mm; datetime)
GMSL = load('Z_Mergerd_global_GMSL_MergedDMNRT_GIAcorrected.mat', ...
            'global_mean_sla_seasonalREMOVED_GIAcorrected','time_merged');
t_gmsl = GMSL.time_merged(:);
y_gmsl = GMSL.global_mean_sla_seasonalREMOVED_GIAcorrected(:);   % mm

% (b) Global mean upper-ocean steric (0–2000 m; mm; datetime)
SIO = load('Fig1_addSIO_Steric_climRemoved_monthly_CI95_ready.mat','Fig1_addSIO');
t_sio = SIO.Fig1_addSIO.t(:);
y_sio = SIO.Fig1_addSIO.mean(:);                                 % mm

% (d) Global mean ocean mass (JPL; convert cm->mm; datetime)
MASS = load('JPL_GlobalOceanMean_AllOceans_monthlyFull_CI95yearwise_STRICTgaps.mat', ...
            'JPL_tdt','JPL_gm_ocean_anom_climRemoved');
t_mass = MASS.JPL_tdt(:);
y_mass = MASS.JPL_gm_ocean_anom_climRemoved(:) * 10;             % cm -> mm

% (c) Global mean deep steric (>2000 m):
% If you have a monthly time series, load it here instead.
% For now: use a PJ10-style long-term trend line (still OK as "background context").
t_deep = (datetime(2005,1,1):calmonths(1):datetime(2016,12,1))';
trend_deep_mm_per_yr = 0.11;         % << edit if needed
tdec = datetime2tdec(t_deep);
tdec0 = 2010;
y_deep = 0 + trend_deep_mm_per_yr*(tdec - tdec0);  % mm (reference arbitrary)

%% ===== USER KNOBS: vertical shift of GLOBAL backgrounds (mm) =====
% global series are anomalies already; use these only for visual separation if desired
SHIFT.bgA = 0;   % panel (a): GMSL background
SHIFT.bgB = 0;   % panel (b): global 0–2000 m steric background
SHIFT.bgC = 0;   % panel (c): global deep background
SHIFT.bgD = 0;   % panel (d): global mass background

%% ===== Style =====
colors = [
    0, 0, 1;                 % Blue
    0.8500, 0.3250, 0.0980;  % Orange
    0.9290, 0.6940, 0.1250;  % Yellow
    0.4940, 0.1840, 0.5560;  % Purple
    0.4660, 0.6740, 0.1880;  % Green
    0.3010, 0.7450, 0.9330;  % Light Blue
    0, 0, 0                  % Black
];

bgCol = [0.55 0.55 0.55];    % background global mean line
bgLW  = 7.3;

% Panel (d) colours separated (Dr. Liang comment)
col_obp    = [0.80 0.00 0.00];   % red
%col_resid  = [0.45 0.00 0.70];   % deep purple (NOT green)
% --- Panel (d): color for "Observation total - Upper-Ocean Steric" ---
col_resid = [102 159 90]/255;   % ~ #669F5A (your screenshot green)

col_purple = [0.4940 0.1840 0.5560];

%% ===== Figure =====
figure('Units','inches','Position',[1 0 12 12]);

%% --------------------------------------------------
% 0. Define time windows and indices (regional series are in decimal years)
% --------------------------------------------------
tObs   = SSH_NEA_Obs.time(:);
tECCO  = SSH_NEA_ECCO.time(:);
tRAPID = SSH_NEA_Obs.RAPIDtime(:);

tmin = 2005;
tmax = 2016;

idxObs  = tObs >= tmin & tObs <= tmax;

% ECCO subset you trust
idxECCO_sub = 145:288;
tECCO_sub   = tECCO(idxECCO_sub);

% Convert regional x-axes to datetime for consistent overlay
tObs_dt      = toDT(tObs);
tECCO_sub_dt = toDT(tECCO_sub);
tRAPID_dt    = toDT(tRAPID);

xlim_dt = [datetime(tmin,1,1) datetime(tmax,12,31)];

%% --------------------------------------------------
% 1. Build anomalies (remove study-period mean) and smooth
% All units converted to mm
% --------------------------------------------------

% ----- TOTAL -----
tot_obs    = SSH_NEA_Obs.total * 1000;
tot_obs    = tot_obs - mean(tot_obs(idxObs), 'omitnan');
tot_obs_sm = movmean(tot_obs, 12);

tot_ecco    = SSH_NEA_ECCO.total_anom(idxECCO_sub) * 1000;
tot_ecco    = tot_ecco - mean(tot_ecco, 'omitnan');
tot_ecco_sm = movmean(tot_ecco, 12);

% ----- UPPER STERIC (0–2000 m) -----
ssl2k_ens_obs    = SSH_NEA_Obs.ssl2k_ensemble * 1000;
ssl2k_ens_obs    = ssl2k_ens_obs - mean(ssl2k_ens_obs(idxObs), 'omitnan');
ssl2k_ens_obs_sm = movmean(ssl2k_ens_obs, 12);

ssl2k_BOA   = SSH_NEA_Obs.ssl2k_BOA     * 1000;
ssl2k_IAP   = SSH_NEA_Obs.ssl2k_IAP     * 1000;
ssl2k_GDCSM = SSH_NEA_Obs.ssl2k_GDCSM   * 1000;
ssl2k_JAMS  = SSH_NEA_Obs.ssl2k_JAMSTEC * 1000;
ssl2k_SIO_r = SSH_NEA_Obs.ssl2k_SIO     * 1000;

ssl2k_BOA   = ssl2k_BOA   - mean(ssl2k_BOA(idxObs),   'omitnan');
ssl2k_IAP   = ssl2k_IAP   - mean(ssl2k_IAP(idxObs),   'omitnan');
ssl2k_GDCSM = ssl2k_GDCSM - mean(ssl2k_GDCSM(idxObs), 'omitnan');
ssl2k_JAMS  = ssl2k_JAMS  - mean(ssl2k_JAMS(idxObs),  'omitnan');
ssl2k_SIO_r = ssl2k_SIO_r - mean(ssl2k_SIO_r(idxObs), 'omitnan');

ssl2k_BOA_sm   = movmean(ssl2k_BOA,   12);
ssl2k_IAP_sm   = movmean(ssl2k_IAP,   12);
ssl2k_GDCSM_sm = movmean(ssl2k_GDCSM, 12);
ssl2k_JAMS_sm  = movmean(ssl2k_JAMS,  12);
ssl2k_SIO_sm_r = movmean(ssl2k_SIO_r, 12);

ssl2k_ecco    = SSH_NEA_ECCO.ssl2k_anom(idxECCO_sub) * 1000;
ssl2k_ecco    = ssl2k_ecco - mean(ssl2k_ecco, 'omitnan');
ssl2k_ecco_sm = movmean(ssl2k_ecco, 12);

% ----- OBP -----
obp_interp    = SSH_NEA_Obs.obp_interp * 10;  % your scaling
obp_interp    = obp_interp - mean(obp_interp(idxObs), 'omitnan');
obp_interp_sm = movmean(obp_interp, 12);

obp_raw    = SSH_NEA_Obs.obp * 10;
obp_raw    = obp_raw - mean(obp_raw(idxObs), 'omitnan');
obp_raw_sm = movmean(obp_raw, 1);

obp_ecco    = SSH_NEA_ECCO.obp(idxECCO_sub) * 1000;
obp_ecco    = obp_ecco - mean(obp_ecco, 'omitnan');
obp_ecco_sm = movmean(obp_ecco, 12);

% ----- DEEP STERIC (2000–6000 m) -----
dss_rapid    = SSH_NEA_Obs.dssRAPIDeast;     % assume already mm
idxRAPID     = tRAPID >= tmin & tRAPID <= tmax;
dss_rapid    = dss_rapid - mean(dss_rapid(idxRAPID), 'omitnan');
dss_rapid_sm = movmean(dss_rapid, 12);

ssl2k6k_ecco    = SSH_NEA_ECCO.ssl2k6k(idxECCO_sub) * 1000;
ssl2k6k_ecco    = ssl2k6k_ecco - mean(ssl2k6k_ecco, 'omitnan');
ssl2k6k_ecco_sm = movmean(ssl2k6k_ecco, 12);

%% Differences (Obs - ECCO) over overlap (144 months)
Diff.total   = tot_obs_sm(1:144)       - tot_ecco_sm;
Diff.ssl2k   = ssl2k_ens_obs_sm(1:144) - ssl2k_ecco_sm;
Diff.obp     = obp_interp_sm(1:144)    - obp_ecco_sm;
Diff.ssl2k6k = dss_rapid_sm(1:144)'    - ssl2k6k_ecco_sm;

Diff.OBS_TOTALssl2k = tot_obs_sm(1:144) - ssl2k_ens_obs_sm(1:144);

%% --------------------------------------------------
% Correlation & RMSD
% --------------------------------------------------
[x_tot,y_tot]             = makePair(tot_obs_sm(1:144),        tot_ecco_sm);
[x_ssl2k,y_ssl2k]         = makePair(ssl2k_ens_obs_sm(1:144),  ssl2k_ecco_sm);
[x_obp,y_obp]             = makePair(obp_interp_sm(1:144),     obp_ecco_sm);
[x_ssl2k6k,y_ssl2k6k]     = makePair(dss_rapid_sm(1:144)',     ssl2k6k_ecco_sm);
[x_extra,y_extra]         = makePair(Diff.OBS_TOTALssl2k(1:144), y_obp);

[r_tot,p_tot,N_tot,RMSD_tot]                 = statsPair(x_tot,y_tot);
[r_ssl2k,p_ssl2k,N_ssl2k,RMSD_ssl2k]         = statsPair(x_ssl2k,y_ssl2k);
[r_ssl2k6k,p_ssl2k6k,N_ssl2k6k,RMSD_ssl2k6k] = statsPair(x_ssl2k6k,y_ssl2k6k);
[r_obp,p_obp,N_obp,RMSD_obp]                 = statsPair(x_obp,y_obp);
[r_extra,p_extra,N_extra,RMSD_extra]         = statsPair(x_extra,y_extra);

VarName   = {'total'; 'ssl2k'; 'ssl2k6k'; 'obp'; 'extra_tot_minus_ssl2k_vs_obp'};
r_Pearson = [r_tot; r_ssl2k; r_ssl2k6k; r_obp; r_extra];
p_value   = [p_tot; p_ssl2k; p_ssl2k6k; p_obp; p_extra];
N_used    = [N_tot; N_ssl2k; N_ssl2k6k; N_obp; N_extra];
RMSD      = [RMSD_tot; RMSD_ssl2k; RMSD_ssl2k6k; RMSD_obp; RMSD_extra];
CorrTable = table(VarName, r_Pearson, p_value, N_used, RMSD);
disp('Correlation (r), p-values, N, and RMSD between pairs:')
disp(CorrTable)

%% --------------------------------------------------
% PANEL (a): TOTAL
% --------------------------------------------------
ax1 = subplot(2,2,1); hold(ax1,'on'); box(ax1,'on'); grid(ax1,'on');

% background: global mean TOTAL (GMSL) — same-length output, shifted
y_bgA = winAnomSmooth_keepLen(t_gmsl, y_gmsl, xlim_dt) + SHIFT.bgA;
plot(ax1, t_gmsl, y_bgA, '-', 'Color',bgCol,'LineWidth',bgLW,'HandleVisibility','off');

hb1 = bar(ax1, tECCO_sub_dt, Diff.total, 'FaceColor','k','EdgeColor','none');
hb1.FaceAlpha = 0.45; uistack(hb1,'bottom');

h_tot_obs  = plot(ax1, tObs_dt,      tot_obs_sm,  'k',  'LineWidth',2.2);
h_tot_ecco = plot(ax1, tECCO_sub_dt, tot_ecco_sm, 'k-.','LineWidth',2.0);

xlim(ax1, xlim_dt); ylim(ax1, [-20 30]);
ylabel(ax1,'Total Sea Level anomaly (mm)');
set(ax1,'FontSize',14,'TickDir','out','XTickLabel',[]);
legend(ax1,[h_tot_obs h_tot_ecco], {'Observation Total','ECCO Total'}, ...
    'Location','north','Box','off','FontSize',14);

%% --------------------------------------------------
% PANEL (b): UPPER STERIC (0–2000 m)
% --------------------------------------------------
ax2 = subplot(2,2,2); hold(ax2,'on'); box(ax2,'on'); grid(ax2,'on');

y_bgB = winAnomSmooth_keepLen(t_sio, y_sio, xlim_dt) + SHIFT.bgB;
plot(ax2, t_sio, y_bgB, '-', 'Color',bgCol,'LineWidth',bgLW,'HandleVisibility','off');

hb2 = bar(ax2, tECCO_sub_dt, Diff.ssl2k, 'FaceColor',colors(1,:), 'EdgeColor','none');
hb2.FaceAlpha = 0.45; uistack(hb2,'bottom');

% ensemble spread shading (min–max members)
ens_mat = [ssl2k_BOA_sm(:), ssl2k_IAP_sm(:), ssl2k_GDCSM_sm(:), ssl2k_JAMS_sm(:), ssl2k_SIO_sm_r(:)];
ens_min = min(ens_mat,[],2);
ens_max = max(ens_mat,[],2);
x_fill  = [tObs_dt(:); flipud(tObs_dt(:))];
y_fill  = [ens_min; flipud(ens_max)];
h_fill = fill(ax2, x_fill, y_fill, colors(1,:), 'FaceAlpha',0.20, 'EdgeColor','none');
uistack(h_fill,'bottom');

h_ssl2k_ens  = plot(ax2, tObs_dt,      ssl2k_ens_obs_sm, 'Color',colors(1,:), 'LineWidth',2.2);
h_ssl2k_ecco = plot(ax2, tECCO_sub_dt, ssl2k_ecco_sm,    'b-.','LineWidth',2.0);

xlim(ax2, xlim_dt); ylim(ax2, [-20 30]);
ylabel(ax2,'Upper-ocean Steric Sea Level anomaly (mm)');
set(ax2,'FontSize',14,'TickDir','out','XTickLabel',[]);
legend(ax2,[h_ssl2k_ens h_ssl2k_ecco], ...
    {'Observation Upper-ocean Steric (ensemble)','ECCO Upper-ocean Steric'}, ...
    'Location','north','Box','off','FontSize',14);

%% --------------------------------------------------
% PANEL (c): DEEP STERIC (2000–6000 m)
% --------------------------------------------------
ax3 = subplot(2,2,3); hold(ax3,'on'); box(ax3,'on'); grid(ax3,'on');

y_bgC = winAnomSmooth_keepLen(t_deep, y_deep, xlim_dt) + SHIFT.bgC;
%plot(ax3, t_deep, y_bgC, '-', 'Color',bgCol,'LineWidth',bgLW,'HandleVisibility','off');

hb3 = bar(ax3, tECCO_sub_dt, Diff.ssl2k6k, 'FaceColor',col_purple, 'EdgeColor','none');
hb3.FaceAlpha = 0.55; uistack(hb3,'bottom');

h_rapid   = plot(ax3, tRAPID_dt,    dss_rapid_sm,    'Color',col_purple,'LineWidth',2.2);
h_ssl2k6k = plot(ax3, tECCO_sub_dt, ssl2k6k_ecco_sm, 'LineStyle','-.', 'Color',col_purple,'LineWidth',2.0);

xlim(ax3, xlim_dt); ylim(ax3, [-20 30]);
xlabel(ax3,'Year');
ylabel(ax3,'Deep-ocean Steric Sea Level anomaly (mm)');
set(ax3,'FontSize',14,'TickDir','out');
legend(ax3,[h_rapid h_ssl2k6k], ...
    {'Observation Deep-ocean Steric (RAPIDeast)','ECCO Deep-ocean steric'}, ...
    'Location','north','Box','off','FontSize',14);

%% --------------------------------------------------
% PANEL (d): OBP
% --------------------------------------------------
ax4 = subplot(2,2,4); hold(ax4,'on'); box(ax4,'on'); grid(ax4,'on');

y_bgD = winAnomSmooth_keepLen(t_mass, y_mass, xlim_dt) + SHIFT.bgD;
plot(ax4, t_mass, y_bgD, '-', 'Color',bgCol,'LineWidth',bgLW,'HandleVisibility','off');

hb4 = bar(ax4, tECCO_sub_dt, Diff.obp, 'FaceColor',col_obp, 'EdgeColor','none');
hb4.FaceAlpha = 0.35; uistack(hb4,'bottom');

h_obp_obs  = plot(ax4, tObs_dt,      obp_interp_sm, 'Color',col_obp, 'LineWidth',2.2);
h_obp_raw  = plot(ax4, tObs_dt,      obp_raw_sm,    'Color',col_obp, 'LineWidth',0.5);
set(h_obp_raw,'HandleVisibility','off');

h_obp_ecco = plot(ax4, tECCO_sub_dt, obp_ecco_sm,   'Color',col_obp, 'LineStyle','-.','LineWidth',2.2);


h_diff_obs = plot(ax4, tObs_dt(1:144), Diff.OBS_TOTALssl2k, ...
    'Color', col_resid, 'LineWidth', 2.6);   % slightly thicker helps

              
xlim(ax4, xlim_dt); ylim(ax4, [-20 30]);
xlabel(ax4,'Year');
ylabel(ax4,'Ocean Bottom Pressure anomaly (mm)');
set(ax4,'FontSize',14,'TickDir','out');
legend(ax4,[h_obp_obs h_obp_ecco h_diff_obs], ...
    {'Observation OBP','ECCO OBP','Observation total - Upper-Ocean Steric'}, ...
    'Location','north','Box','off','FontSize',14);

%% Link x-axes
%linkaxes([ax1 ax2 ax3 ax4],'x');
% ---- X axis control (datetime) ----
xlim_dt = [datetime(2005,1,1) datetime(2016,12,31)];
xtk = datetime(2004:2:2016,1,1);   % 2005, 2007, ..., 2017
% Link x-axes
linkaxes([ax1 ax2 ax3 ax4],'x');

% Apply xlim + xticks to all panels
set([ax1 ax2 ax3 ax4], 'XLim', xlim_dt, 'XTick', xtk);
set([ax1 ax2 ax3 ax4], 'XTickLabelMode','auto');
xtickformat(ax1,'yyyy'); xtickformat(ax2,'yyyy'); xtickformat(ax3,'yyyy'); xtickformat(ax4,'yyyy');

% If you still want NO x tick labels on the top row:
set(ax1,'XTickLabel',[]);
set(ax2,'XTickLabel',[]);

%% --------------------------------------------------
% Stats annotations (datetime positions)
% --------------------------------------------------
pStr_tot     = p_label(p_tot);
pStr_ssl2k   = p_label(p_ssl2k);
pStr_ssl2k6k = p_label(p_ssl2k6k);
pStr_obp     = p_label(p_obp);
pStr_extra   = p_label(p_extra);

text(ax1, datetime(2007,1,1), -17.5, mkStatStr(RMSD_tot,r_tot,pStr_tot), ...
     'Color','k','FontSize',16);
text(ax2, datetime(2007,1,1), -17.5, mkStatStr(RMSD_ssl2k,r_ssl2k,pStr_ssl2k), ...
     'Color',colors(1,:),'FontSize',16);
text(ax3, datetime(2007,1,1), -17.5, mkStatStr(RMSD_ssl2k6k,r_ssl2k6k,pStr_ssl2k6k), ...
     'Color',col_purple,'FontSize',16);

text(ax4, datetime(2007,1,1), -12.0, mkStatStr(RMSD_obp,r_obp,pStr_obp), ...
     'Color',col_obp,'FontSize',16);
text(ax4, datetime(2007,1,1), -17.5, mkStatStr(RMSD_extra,r_extra,pStr_extra), ...
     'Color', col_resid, 'FontSize', 16);


%% Layout positions (keep your manual layout)
set(ax1,'position',[0.07 0.53 0.41 0.44])
set(ax2,'position',[0.58  0.53 0.41 0.44])
set(ax3,'position',[0.07 0.05 0.41 0.44])
set(ax4,'position',[0.58  0.05 0.41 0.44])

%% Panel labels (a–d)
add_panel_label(ax1,'a');
add_panel_label(ax2,'b');
add_panel_label(ax3,'c');
add_panel_label(ax4,'d');

%% Save (recommended)
exportgraphics(gcf,'Figure4_SLcomponents_ObsVSECCO_NEA_v6.png','Resolution',1200);

%% ===================== local functions =====================

function dt = toDT(ty)
% decimal year -> datetime (approx; good enough for monthly plotting)
ty = ty(:);
dt = datetime(floor(ty),1,1) + days((ty-floor(ty))*365.25);
end

function s = p_label(p)
    if p < 0.05
        s = 'p < 0.05';
    else
        s = '';
    end
end

function str = mkStatStr(rmsd,r,pStr)
    if isempty(pStr)
        str = sprintf('RMSD = %.1f mm, r = %.2f', rmsd, r);
    else
        str = sprintf('RMSD = %.1f mm, r = %.2f, %s', rmsd, r, pStr);
    end
end

function [x,y] = makePair(x,y)
    x = x(:); y = y(:);
end

function [r,p,N,rmsd] = statsPair(x,y)
    mask = ~isnan(x) & ~isnan(y);
    N = sum(mask);
    if N < 3
        r = NaN; p = NaN; rmsd = NaN; return
    end
    [R,P] = corrcoef(x(mask), y(mask));
    r = R(1,2); p = P(1,2);
    rmsd = sqrt(mean((x(mask)-y(mask)).^2));
end

function yout = winAnomSmooth_keepLen(tdt, y, xlim_dt)
% Return SAME LENGTH as input:
% 1) remove mean over the plotting window (xlim_dt)
% 2) smooth 12-month using movmean but preserve NaNs and original length

tdt = tdt(:);
y   = y(:);

yout = nan(size(y));

good = isfinite(y) & ~isnat(tdt);
if nnz(good) < 3
    return
end

tt = tdt(good);
yy = y(good);

idx = (tt>=xlim_dt(1) & tt<=xlim_dt(2));
if any(idx)
    yy = yy - mean(yy(idx),'omitnan');
else
    yy = yy - mean(yy,'omitnan');
end

% smooth only the valid vector
yy = movmean(yy, 12, 'omitnan');

% put back
yout(good) = yy;
end

function tdec = datetime2tdec(t)
% datetime -> decimal year
t = t(:);
yy  = year(t);
t0  = datetime(yy,1,1);
t1  = datetime(yy+1,1,1);
tdec = yy + days(t - t0) ./ days(t1 - t0);
end

function add_panel_label(ax, letter)
% label a/b/c/d outside axes
fig = ancestor(ax,'figure');
ax.Units = 'normalized';
pos = ax.Position;
x = pos(1) - 0.060;
y = pos(2) + pos(4) + 0.005;
annotation(fig,'textbox',[x y 0.03 0.03], ...
    'String',letter, 'LineStyle','none', ...
    'FontSize',16,'FontWeight','bold', ...
    'HorizontalAlignment','left','VerticalAlignment','top');
end
