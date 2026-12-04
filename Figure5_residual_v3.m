%% Figure 5 (final manual-layout) — NO tiledlayout (so Position works)
% Panel (a): yellow sides, blue only in-basin (below 0), white above 0
%            only text: "Middle Atlantic Ridge" + continental slope arrows
% Panel (b): West/East OBP + global mean ocean mass (JPL) thick grey background
% Panel (c): Transport from (E–W) OBP + RAPID reference
% Trend/CI: dof = (n-2)/9  (9-month smoothing)

clc; clear; close all;

RECOMPUTE_TREND = true;   % <- set true whenever you want CI to update

%% ===================== Figure + MANUAL axes =====================
fig = figure;
set(fig,'Units','inches','Position',[0,0, 12, 12],'Color','w');

% --------- MANUAL LAYOUT (YOU EDIT THESE) ----------
ax1 = axes('Parent',fig,'Units','normalized','Position',[0.07 0.58 0.91 0.40]);  % (a)
ax2 = axes('Parent',fig,'Units','normalized','Position',[0.07 0.05 0.41 0.44]);  % (b)
ax3 = axes('Parent',fig,'Units','normalized','Position',[0.57 0.05 0.41 0.44]);  % (c)
% --------------------------------------------------

%% ========================================================================
%% (a) Bathymetry
%% ========================================================================
axes(ax1); hold(ax1,'on'); box(ax1,'on'); grid(ax1,'on');
set(ax1,'FontSize',14,'Layer','top');

S = load('RAPID_26N5_bathy_60s_ready.mat');
lon = S.lon_sel(:);
z   = S.z_line(:);

% Colors
waterBlue    = [0.82 0.92 0.97];
bottomYellow = [0.95 0.86 0.66];
outlineCol   = [0.25 0.25 0.25];

xlim(ax1,[283.008 346.058]);
ylim(ax1,[-7000 300]);
xlabel(ax1,'Longitude (°E)');
ylabel(ax1,'Depth (m)');
title(ax1,'North Atlantic Cross-Basin Bathymetry at 26.5°N','FontWeight','normal');

% White background so y>0 is white
set(ax1,'Color',[1 1 1]);

% -------- robust coastlines where z crosses 0 (finite-only) --------
ok = isfinite(lon) & isfinite(z);
lonf = lon(ok);
zf   = z(ok);

sgn = sign(zf); sgn(sgn==0) = 1;
crossIdx = find(sgn(1:end-1).*sgn(2:end) < 0);

xL   = ax1.XLim;
ybot = ax1.YLim(1);

if numel(crossIdx) >= 2
    i1 = crossIdx(1);
    i2 = crossIdx(end);

    lonW0 = lonf(i1) + (0 - zf(i1)) * (lonf(i1+1)-lonf(i1)) / (zf(i1+1)-zf(i1));
    lonE0 = lonf(i2) + (0 - zf(i2)) * (lonf(i2+1)-lonf(i2)) / (zf(i2+1)-zf(i2));
else
    lonW0 = xL(1);
    lonE0 = xL(2);
end

% -------- Fill below sea level (NO black 0 line) --------
% Left side (outside basin) — yellowish
patch(ax1,[xL(1) lonW0 lonW0 xL(1)], [ybot ybot 0 0], ...
    bottomYellow,'EdgeColor','none','HandleVisibility','off');
% Basin water — blue
patch(ax1,[lonW0 lonE0 lonE0 lonW0], [ybot ybot 0 0], ...
    waterBlue,'EdgeColor','none','HandleVisibility','off');
% Right side (outside basin) — yellowish
patch(ax1,[lonE0 xL(2) xL(2) lonE0], [ybot ybot 0 0], ...
    bottomYellow,'EdgeColor','none','HandleVisibility','off');

% Seabed fill + outline
hfill = area(ax1, lon, z);
set(hfill,'BaseValue',ybot,'FaceColor',bottomYellow,'FaceAlpha',1.0,'EdgeColor','none');
plot(ax1, lon, z, 'Color',outlineCol, 'LineWidth',1.6);

% Highlight segments (optional)
if isfield(S,'seg_idx')
    if isfield(S.seg_idx,'W')
        plot(ax1, lon(S.seg_idx.W), z(S.seg_idx.W), 'k', 'LineWidth',4.2);
    end
    if isfield(S.seg_idx,'E')
        plot(ax1, lon(S.seg_idx.E), z(S.seg_idx.E), 'b', 'LineWidth',4.2);
    end
end

% Only text label requested
text(ax1, 315, -6100, 'Middle Atlantic Ridge', ...
    'FontSize',16,'FontWeight','normal','HorizontalAlignment','center');

% Big panel letter "a" (outside axes, like screenshot)
annotation(fig,'textbox',[0.01 0.98 0.03 0.03],'String','a', ...
    'LineStyle','none','FontSize',18,'FontWeight','bold','Color','k');

% --- continental slope arrows (annotation in normalized figure coords) ---
% target points (EDIT if needed)
xW = 284.3; yW = -4800;
xE = 345.0; yE = -3200;

% tail points where label sits (EDIT if needed)
xWt = 291.0; yWt = -3800;
xEt = 341.0; yEt = -1700;

[xWn,yWn]   = ax2norm(ax1, xW,  yW);
[xEn,yEn]   = ax2norm(ax1, xE,  yE);
[xWtn,yWtn] = ax2norm(ax1, xWt, yWt);
[xEtn,yEtn] = ax2norm(ax1, xEt, yEt);
% 
% annotation(fig,'textarrow',[xWtn xWn],[yWtn yWn], ...
%     'String','continental slope','FontSize',13,'FontWeight','bold', ...
%     'Color',[0.10 0.35 0.45],'LineWidth',2, 'TextRotation',90);
% 
% annotation(fig,'textarrow',[xEtn xEn],[yEtn yEn], ...
%     'String','continental slope','FontSize',13,'FontWeight','bold', ...
%     'Color',[0.10 0.35 0.45],'LineWidth',2, 'TextRotation',90);

%% ========================================================================
%% (b) OBP — West/East only + global mean mass background
%% ========================================================================
axes(ax2); hold(ax2,'on'); box(ax2,'on'); grid(ax2,'on');
set(ax2,'FontSize',14,'Layer','top');

S2  = load('RAPID_GRACE_W_E_OBPmm_200501_202212.mat','OBP_200501_202212');
OBP = S2.OBP_200501_202212;

tP = OBP.time(:);
yW = OBP.WMW_mm(:);
yE = OBP.MEE_mm(:);
yD = OBP.EminusW_mm(:);   % used later for panel (c)

% Global mean ocean mass (JPL; cm->mm; datetime)
MASS = load('JPL_GlobalOceanMean_AllOceans_monthlyFull_CI95yearwise_STRICTgaps.mat', ...
            'JPL_tdt','JPL_gm_ocean_anom_climRemoved');
t_mass = MASS.JPL_tdt(:);
y_mass = MASS.JPL_gm_ocean_anom_climRemoved(:) * 10;   % cm -> mm

% Convert mass time to decimal year if needed (OBP time is numeric)
if isdatetime(t_mass) && ~isdatetime(tP)
    t_mass_num = datetime_to_decyear(t_mass);
else
    t_mass_num = t_mass;
end

plot(ax2, t_mass_num, y_mass, '-', 'Color',[0.75 0.75 0.75], ...
    'LineWidth',4, 'HandleVisibility','off');

pW = plot(ax2, tP, yW, 'k-', 'LineWidth',2);
pE = plot(ax2, tP, yE, 'b-', 'LineWidth',2);

% Trends (use stored if available; else compute)
if ~RECOMPUTE_TREND && isfield(OBP,'trend') && isfield(OBP.trend,'WMW_mm_per_yr')
    tW_slope = OBP.trend.WMW_mm_per_yr;  tW_CI95 = OBP.trend.WMW_CI95_mm_per_yr;
    tE_slope = OBP.trend.MEE_mm_per_yr;  tE_CI95 = OBP.trend.MEE_CI95_mm_per_yr;
else
    [tW_slope,tW_CI95] = lintrend_ci(tP,yW);
    [tE_slope,tE_CI95] = lintrend_ci(tP,yE);
end


[~, yW_fit] = fitLine_fromSlope(tP, yW, tW_slope);
[~, yE_fit] = fitLine_fromSlope(tP, yE, tE_slope);
plot(ax2, tP, yW_fit, 'k--', 'LineWidth',1.6, 'HandleVisibility','off');
plot(ax2, tP, yE_fit, 'b--', 'LineWidth',1.6, 'HandleVisibility','off');

xlabel(ax2,'Year');
ylabel(ax2,'Ocean Bottom Pressure anomaly (mm)');
xlim(ax2,[2005 2023]); ylim(ax2,[-25 25]);

pW.DisplayName = sprintf('West: %.2f\\pm%.2f mm/year', tW_slope, tW_CI95);
pE.DisplayName = sprintf('East: %.2f\\pm%.2f mm/year', tE_slope, tE_CI95);
legend(ax2,'Location','northwest');

annotation(fig,'textbox',[0.01 0.505 0.03 0.03],'String','b', ...
    'LineStyle','none','FontSize',18,'FontWeight','bold','Color','k');

%% ========================================================================
%% (c) Transport — OBP-based (E–W) + RAPID reference
%% ========================================================================
axes(ax3); hold(ax3,'on'); box(ax3,'on'); grid(ax3,'on');
set(ax3,'FontSize',14,'Layer','top');

% Trend for E–W (use stored if exists, else compute)
if ~RECOMPUTE_TREND && isfield(OBP,'trend') && isfield(OBP.trend,'EminusW_mm_per_yr')
    tD_slope = OBP.trend.EminusW_mm_per_yr;
    tD_CI95  = OBP.trend.EminusW_CI95_mm_per_yr;
else
    [tD_slope,tD_CI95] = lintrend_ci(tP,yD);
end

% Transport conversion
H    = 2000;
rho0 = 1027;
phi  = deg2rad(26.5);
f    = 2*7.2921159e-5*sin(phi);
Pa_per_cm = rho0*9.81*0.01;

dp_ts = (yD/10) * Pa_per_cm;   % mm -> cm -> Pa
T_Sv  = (H * dp_ts) / (rho0 * f) / 1e6;

[~, yD_fit_mm] = fitLine_fromSlope(tP, yD, tD_slope);
dp_fit  = (yD_fit_mm/10) * Pa_per_cm;
Tfit_Sv = (H * dp_fit) / (rho0 * f) / 1e6;

K = (H * Pa_per_cm) / (rho0 * f) / 1e6 / 10; % Sv per mm
T_slope_Svyr = tD_slope * K;
T_CI95_Svyr  = tD_CI95  * K;

pT = plot(ax3, tP, T_Sv, 'r-', 'LineWidth',2);
plot(ax3, tP, Tfit_Sv, 'r--', 'LineWidth',1.6, 'HandleVisibility','off');
pT.DisplayName = sprintf('OBP-based: %.2f \\pm %.2f Sv/year', T_slope_Svyr, T_CI95_Svyr);

load('RAPID_LNADW_transport.mat');
pR = plot(ax3, RAPID_LNADW.time, RAPID_LNADW.transport_lowess - mean(RAPID_LNADW.transport_lowess), ...
    'LineWidth',2,'Color',[0.60 0.85 0.60]);
pR.DisplayName = 'RAPID';

xlabel(ax3,'Year');
ylabel(ax3,'lower-limb AMOC Transport anomaly (Sv)');
xlim(ax3,[2005 2023]); ylim(ax3,[-8 8]);
legend(ax3,'Location','southwest');

annotation(fig,'textbox',[0.525 0.505 0.03 0.03],'String','c', ...
    'LineStyle','none','FontSize',18,'FontWeight','bold','Color','k');

%% ========================================================================
%% Save
%% ========================================================================
% ---- WYSIWYG export: prevent weird cropping/packing ----
set(fig,'InvertHardcopy','off');                 % keep colors as shown
set(fig,'PaperPositionMode','auto');             % match on-screen layout
drawnow;                                         % force layout update
exportgraphics(fig,'Figure5_GRL_residual_manualLayout_v3.png', ...
    'Resolution',1200,'BackgroundColor','white');

%% ========================================================================
%% Helper functions
%% ========================================================================
function [slope, CI95] = lintrend_ci(t, y)
    % Linear trend + 95% CI; dof=(n-2)/12 for 12-month smoothing
    t = t(:); y = y(:);
    if isdatetime(t), t = datetime_to_decyear(t); end
    ok = isfinite(t) & isfinite(y);
    t  = t(ok); y = y(ok);

    n = numel(y);
    if n < 3
        slope = nan; CI95 = nan; return;
    end

    X    = [ones(n,1), t];
    beta = X \ y;
    r    = y - X*beta;

    dof = (n - 2)/9;
    if dof < 1, dof = 1; end

    MSE = sum(r.^2) / dof;
    Sxx = sum((t - mean(t)).^2);
    SEb = sqrt(MSE / Sxx);

    slope = beta(2);
    CI95  = tinv(0.975, dof) * SEb;
end

function [a, yfit] = fitLine_fromSlope(t, y, b)
    t = t(:); y = y(:);
    if isdatetime(t), t = datetime_to_decyear(t); end
    ok = isfinite(t) & isfinite(y);
    if nnz(ok) < 2
        a = nan; yfit = nan(size(t)); return;
    end
    a    = mean(y(ok)) - b*mean(t(ok));
    yfit = a + b*t;
end

function ty = datetime_to_decyear(tdt)
    tdt = tdt(:);
    yy  = year(tdt);
    y0  = datetime(yy,1,1);
    y1  = datetime(yy+1,1,1);
    ty  = yy + days(tdt - y0) ./ days(y1 - y0);
end

function [xn,yn] = ax2norm(ax, x, y)
    % Convert axes data coords -> figure normalized coords (for annotation)
    axu = get(ax,'Units');
    set(ax,'Units','normalized');
    axpos = get(ax,'Position');
    set(ax,'Units',axu);

    xl = get(ax,'XLim'); yl = get(ax,'YLim');
    xn = axpos(1) + (x - xl(1)) / (xl(2)-xl(1)) * axpos(3);
    yn = axpos(2) + (y - yl(1)) / (yl(2)-yl(1)) * axpos(4);
end
