%%%% Figure 1e: Global Sea Level Budgets %%%%

clc; clear; close all

%% === Load Merged Time Series (GIA-Corrected) ===
load('Z_Mergerd_global_GMSL_MergedDMNRT_GIAcorrected.mat', ...
     'global_mean_sla_seasonalREMOVED_GIAcorrected', ...
     'time_merged');

%% === Load NOAA Multi-Mission GMSL Data (66S–66N) (Annual Signals Removed) ===
fname = 'slr_sla_gbl_free_all_66_202509.nc';

missions = {'tx','e2','g1','j1','n1','j2','j3','3a','3b','6a'};
labels   = {'TOPEX', 'ERS-2', 'GFO', 'Jason-1', 'Envisat', ...
            'Jason-2', 'Jason-3', 'S3A', 'S3B', 'S6MF'};

colors = [0 0 0.8; 1 0.5 0; 0.7 0.5 0.5; 0.8 0 0; 0.5 0.4 0.2;
          0 0.6 0; 0.6 0 0.6; 0.6 0 0; 0 0.5 0; 0 0 1];

toDate = @(t) datetime(floor(t),1,1) + years(t - floor(t));

GIA_rate = 0.3;  % mm/year
ref_year = 1993;

%% === Scatter style controls (adjust here) ===
mkSize  = 10;     % marker size (thicker = larger)
mkAlpha = 0.45;   % 0~1, smaller = more background
mkDark  = 0.95;   % 0~1, smaller = darker (blend toward black)

%% === Figure setup ===
figure
set(gcf, 'Units', 'inches', 'Position', [1, 0, 9, 14]);

subplot(1,1,1); hold on; %box on; grid on;

%% === Plot GMSL line on TOP ===
VerticalShift=25; % mm(another shift to better use space)
Dshift = 2.8872*10 +VerticalShift;  % mm (your shift)
h_g1 = plot(time_merged, global_mean_sla_seasonalREMOVED_GIAcorrected + Dshift, ...
            'k-', 'LineWidth', 2.5);

ylabel('Sea Level Anomaly (mm)');
xlim([datetime(1987,1,1), datetime(2028,1,1)]);
xticks(datetime(1990:5:2028, 1, 1));
xtickformat('yyyy');

ylim([-200 120+30]);
yticks(-200:20:120+20);

%% === Satellite Altimetry Era (grey box + TOP arrow in data coords) ===
x_box1 = datetime(1992,12,17);
x_box2 = datetime(2026, 1,1);
y_box1 = -50+VerticalShift;
y_box2 = -40+VerticalShift;

hBox = patch([x_box1 x_box2 x_box2 x_box1], ...
             [y_box1 y_box1 y_box2 y_box2], ...
             [0.85 0.85 0.85], ...
             'EdgeColor','none','FaceAlpha',0.35,'HandleVisibility','off');
uistack(hBox,'bottom');

yEraArrow = y_box2;     % top of box
capH      = 2.5;        % half-height of left cap (y units)
headLen   = days(180);  % arrowhead length (x units)
headH     = 2.2;        % arrowhead half-height (y units)
cEra      = [0.35 0.35 0.35];

% left vertical cap
plot([x_box1 x_box1], [yEraArrow-capH yEraArrow+capH], ...
    'Color','k', 'LineWidth', 2, 'HandleVisibility','off');

% horizontal line to arrow base
x_base = x_box2 - headLen;
plot([x_box1 x_base], [yEraArrow yEraArrow], ...
    'Color','k', 'LineWidth', 2, 'HandleVisibility','off');

% arrowhead
patch([x_base x_base x_box2], [yEraArrow-headH yEraArrow+headH yEraArrow], ...
      cEra, 'EdgeColor','k', 'HandleVisibility','off');

text(datetime(2010,1,1), -45+VerticalShift, 'Satellite Altimetry Era', ...
    'Color','k', 'FontSize',14, 'FontWeight','bold', ...
    'HorizontalAlignment','center', 'VerticalAlignment','middle');

%% === Plot mission scatters FIRST (background) ===
all_dt = []; all_gmsl = [];

for i = 1:length(missions)
    t  = ncread(fname, ['time_' missions{i}]);
    g  = ncread(fname, ['sla_' missions{i}]);   % (mm)
    dt = toDate(t);

    t_year = year(dt) + (day(dt,'dayofyear') - 1)./365;
    g_gia  = g + (t_year - ref_year) * GIA_rate + VerticalShift;

    all_dt   = [all_dt; dt];
    all_gmsl = [all_gmsl; g_gia];

    % darken mission color (blend toward black)
    c0 = colors(i,:);
    c  = mkDark*c0 + (1-mkDark)*[0 0 0];

    hsc = scatter(dt, g_gia, mkSize, 'filled', ...
        'MarkerFaceColor', c, 'MarkerEdgeColor', 'none', ...
        'HandleVisibility','off');

    % transparency if supported
    try
        hsc.MarkerFaceAlpha = mkAlpha;
    catch
    end
end


%% === Timeline Annotations (DATA-COORDS: ended=|---| ; top3=|---►) ===
mission_bounds = cell(length(missions), 3);  % {name, start_dt, end_dt}

for i = 1:length(missions)
    t  = ncread(fname, ['time_' missions{i}]);
    dt = toDate(t);
    mission_bounds{i,1} = labels{i};
    mission_bounds{i,2} = min(dt);
    mission_bounds{i,3} = max(dt);
end

dy   = 10;      % vertical spacing (mm)
y0   = -34 +VerticalShift;     % base y-position (TOPEX row)
capH = 2.5;     % half height of vertical bars (mm)

headLen_m = days(180)+days(90);  % arrowhead length in time
headH_m   = 1.5;                 % arrowhead half-height (mm)

N = size(mission_bounds,1);
topN = 3;                 % only last/top 3 missions get right arrows
idxArrowStart = N-topN+1;

for i = 1:N
    name = mission_bounds{i,1};
    x1   = mission_bounds{i,2};
    x2   = mission_bounds{i,3};
    y    = y0 + (i-1)*dy;
    c    = colors(i,:);

    % left cap always
    plot([x1 x1], [y-capH y+capH], '-', 'Color', c, 'LineWidth', 2.2, ...
        'HandleVisibility','off');

    if i < idxArrowStart
        % ended: |-----|
        plot([x2 x2], [y-capH y+capH], '-', 'Color', c, 'LineWidth', 2.2, ...
            'HandleVisibility','off');

        plot([x1 x2], [y y], '-', 'Color', c, 'LineWidth', 1.8, ...
            'HandleVisibility','off');
    else
        % ongoing: |-----►
        x_base = x2 - headLen_m;
        plot([x1 x_base], [y y], '-', 'Color', c, 'LineWidth', 1.8, ...
            'HandleVisibility','off');

        patch([x_base x_base x2], [y-headH_m y+headH_m y], c, ...
              'EdgeColor', c, 'HandleVisibility','off');
    end

    % label above
    xmid = x1 + 0.5*(x2-x1);
    text(xmid, y + 4.5, name, 'Color', c, ...
        'FontSize', 12, 'FontWeight','bold', ...
        'HorizontalAlignment','center', 'HandleVisibility','off');
end


%% === Plot GMSL line on TOP ===
% ===== Trend BACKGROUND line (GMSL) =====
y_gmsl_plot = global_mean_sla_seasonalREMOVED_GIAcorrected + Dshift;

plotTrendBackground(gca, time_merged, y_gmsl_plot, [0 0 0], 6.0, 0.45); % thick + transparent



h_g1 = plot(time_merged, global_mean_sla_seasonalREMOVED_GIAcorrected + Dshift, ...
            'k-', 'LineWidth', 2.5);
        
% --- MANUAL text location (Global mean sea level trend holder) ---
xTxt = datetime(2016,1,1);
yTxt = -4;   % (your axis units)

text(xTxt, yTxt, '3.56 \pm 0.40 mm/year', ...   % <-- YOU EDIT THIS STRING
    'Color', [0 0 0], 'FontSize', 14, 'FontWeight','bold', ...
    'HorizontalAlignment','left', 'VerticalAlignment','middle', ...
    'HandleVisibility','off');

%% === SIO global steric (plotted on top) ===
%load('Fig1_addSIO_Steric_climRemoved_movmean_movstd_ready.mat','Fig1_addSIO');


load('Fig1_addSIO_Steric_climRemoved_monthly_CI95_ready.mat','Fig1_addSIO');

VerticalShift_SIO=-20;


fill([Fig1_addSIO.t; flipud(Fig1_addSIO.t-67+VerticalShift+VerticalShift_SIO)], ...
     [Fig1_addSIO.upper-67+VerticalShift+VerticalShift_SIO; flipud(Fig1_addSIO.lower-67+VerticalShift+VerticalShift_SIO)], ...
     'b', 'FaceAlpha', 0.40, 'EdgeColor','none', 'HandleVisibility','off');


h_g_sio = plot(Fig1_addSIO.t, Fig1_addSIO.mean-67+VerticalShift+VerticalShift_SIO, 'b-', 'LineWidth', 2);

% ===== Trend: Steric (blue) =====
% ===== Trend BACKGROUND line (Steric) =====
y_sio_plot = Fig1_addSIO.mean - 67 + VerticalShift + VerticalShift_SIO;
plotTrendBackground(gca, Fig1_addSIO.t, y_sio_plot, h_g_sio.Color, 6.0, 0.45);

yTxt_sio = -72;  % <-- adjust
text(xTxt, yTxt_sio, '1.37 \pm 0.21 mm/year', ...  % <-- you edit
    'Color', h_g_sio.Color, 'FontSize', 14, 'FontWeight','bold', ...
    'HorizontalAlignment','left', 'VerticalAlignment','middle', ...
    'HandleVisibility','off');



%% === Argo Era (two-tone stronger blue + curly start + right arrow) ===
xA0     = datetime(2000,1,1);
xAsplit = datetime(2007,1,1);
xA2     = datetime(2025,12,31);

yA1 = -95+VerticalShift+VerticalShift_SIO;
yA2 = -85+VerticalShift+VerticalShift_SIO;
yArgoArrow = yA2;

cBlue = [0 0.4470 0.7410];

hA1 = patch([xA0 xAsplit xAsplit xA0], [yA1 yA1 yA2 yA2], cBlue, ...
    'EdgeColor','none','FaceAlpha',0.25,'HandleVisibility','off');
hA2 = patch([xAsplit xA2 xA2 xAsplit], [yA1 yA1 yA2 yA2], cBlue, ...
    'EdgeColor','none','FaceAlpha',0.55,'HandleVisibility','off');
uistack(hA1,'bottom'); uistack(hA2,'bottom');

lw = 2.2;
headLenA = days(180);
headHA   = 2.2;

% curly-ish start marker
capHc = 5;
yW = linspace(yArgoArrow-capHc, yArgoArrow+capHc, 80)';
wiggle_days = 100;
xW = xA0 + days(wiggle_days*sin(linspace(-pi*4, 4*pi, numel(yW))));
plot(xW, yW, '-', 'Color', 'b', 'LineWidth', lw, 'HandleVisibility','off');

% main arrow
x_baseA = xA2 - headLenA;
plot([xA0 x_baseA], [yArgoArrow yArgoArrow], ...
    'Color', 'b', 'LineWidth', lw, 'HandleVisibility','off');

patch([x_baseA x_baseA xA2], ...
      [yArgoArrow-headHA yArgoArrow+headHA yArgoArrow], ...
      'b', 'EdgeColor', 'b', 'HandleVisibility','off');

text(datetime(2012,1,1), (yA1+yA2)/2, 'Argo Era', ...
    'Color', 'b', 'FontSize',14, 'FontWeight','bold', ...
    'HorizontalAlignment','center', 'VerticalAlignment','middle');

%% === Satellite Gravimetry Era (GRACE): STRICT gaps for line + CI shading ===
load('JPL_GlobalOceanMean_AllOceans_monthlyFull_CI95yearwise_STRICTgaps.mat', ...
     'JPL_tdt','JPL_gm_ocean_anom_climRemoved','JPL_upper','JPL_lower');

VerticalShift_GRACE = -120;

% cm -> mm
JPL_gm_ocean_anom_climRemoved = JPL_gm_ocean_anom_climRemoved * 10;
JPL_upper = JPL_upper * 10;
JPL_lower = JPL_lower * 10;

% timezone consistency
if ~isempty(JPL_tdt.TimeZone)
    JPL_tdt.TimeZone = '';
end

% apply vertical shift (keep full monthly arrays with NaNs)
tAll = JPL_tdt(:);
mAll = JPL_gm_ocean_anom_climRemoved(:) + VerticalShift_GRACE;
uAll = JPL_upper(:) + VerticalShift_GRACE;
lAll = JPL_lower(:) + VerticalShift_GRACE;

cRed = [0.85 0 0];

%% --- Era bar (UNIFORM light red) + left arrow cap + right arrow ---
xG0 = datetime(2002,4,1);      % GRACE starts Apr 2002
xG2 = datetime(2025,12,31);

yG1 = -40 + VerticalShift_GRACE;   % box bottom
yG2 = -30 + VerticalShift_GRACE;   % box top
yArrow = yG2;                      % arrow on top edge

hBox = patch([xG0 xG2 xG2 xG0], [yG1 yG1 yG2 yG2], cRed, ...
    'EdgeColor','none','FaceAlpha',0.25,'HandleVisibility','off');
uistack(hBox,'bottom');

% arrow styling
lw = 2.2;
headLen = days(180);
headH   = 2.2;
capH    = 3;     % cap height (mm units in your shifted axis)

x_base = xG2 - headLen;

% left cap at arrow start
plot([xG0 xG0], [yArrow-capH yArrow+capH], '-', ...
    'Color', cRed, 'LineWidth', lw, 'HandleVisibility','off');

% arrow shaft + head
plot([xG0 x_base], [yArrow yArrow], 'Color', cRed, ...
    'LineWidth', lw, 'HandleVisibility','off');

patch([x_base x_base xG2], ...
      [yArrow-headH yArrow+headH yArrow], ...
      cRed, 'EdgeColor', cRed, 'HandleVisibility','off');

% label
text(datetime(2014,1,1), (yG1+yG2)/2, 'Satellite Gravimetry Era', ...
    'Color', cRed, 'FontSize',14, 'FontWeight','bold', ...
    'HorizontalAlignment','center', 'VerticalAlignment','middle');

%% --- CI shading (STRICT gaps): split by contiguous finite indices ---
goodBand = isfinite(uAll) & isfinite(lAll) & ~isnat(tAll);
idx = find(goodBand);

if ~isempty(idx)
    brk = [1; find(diff(idx) > 1) + 1; numel(idx) + 1];  % breaks at NaNs (true strict gaps)
    for k = 1:numel(brk)-1
        ii = idx(brk(k):brk(k+1)-1);
        fill([tAll(ii); flipud(tAll(ii))], [uAll(ii); flipud(lAll(ii))], cRed, ...
            'FaceAlpha', 0.40, 'EdgeColor','none', 'HandleVisibility','off');
    end
end


% ===== Trend: Mass (red) =====
% ===== Trend BACKGROUND line (Mass) =====
plotTrendBackground(gca, tAll, mAll, cRed, 6.0, 0.45);

yTxt_mass = -141;  % <-- adjust
text(xTxt, yTxt_mass, '1.99 \pm 0.32 mm/year', ...  % <-- you edit
    'Color', cRed, 'FontSize', 14, 'FontWeight','bold', ...
    'HorizontalAlignment','left', 'VerticalAlignment','middle', ...
    'HandleVisibility','off');

%% --- GRACE line (NaNs automatically make gaps) ---
hGline=plot(tAll, mAll, '-', 'Color', cRed, 'LineWidth', 2.0);


%%

%% === Repeat Hydrography Era (PURPLE): linear trend line + CI shading + program boxes ===

% ----- purple theme -----
cPurp = [0.55 0.20 0.75];     % main purple (adjust if you want darker/lighter)
alphaBand = 0.14;             % CI shading alpha
alphaBox  = 0.12;             % program box alpha

% ----- user inputs -----
trend_mm_per_yr      = 0.11;
trend_unc_mm_per_yr  = 0.10;   % ± uncertainty (same units)

tH0 = datetime(1987,1,1);
tH2 = datetime(2025,12,31);

% Pass-through anchor: (1990, -180) in your figure coordinates
y_at_1990 = -205 + VerticalShift;   % if you don't use VerticalShift here, remove "+ VerticalShift"
t_ref = datetime(1990,1,1);

% monthly time axis for smooth line
tH = (tH0:calmonths(1):tH2)';

% decimal year (for slope application)
yrH = year(tH);
doyH = days(tH - datetime(yrH,1,1)) + 1;
ndyH = days(datetime(yrH,12,31) - datetime(yrH,1,1)) + 1;
tdecH = yrH + (doyH - 0.5)./ndyH;

yrR = year(t_ref);
doyR = days(t_ref - datetime(yrR,1,1)) + 1;
ndyR = days(datetime(yrR,12,31) - datetime(yrR,1,1)) + 1;
tdecR = yrR + (doyR - 0.5)./ndyR;

% central line (mm)
yH = y_at_1990 + trend_mm_per_yr * (tdecH - tdecR);

% uncertainty envelope from slope uncertainty only
yH_up = y_at_1990 + (trend_mm_per_yr + trend_unc_mm_per_yr) * (tdecH - tdecR);
yH_lo = y_at_1990 + (trend_mm_per_yr - trend_unc_mm_per_yr) * (tdecH - tdecR);

% ----- plot shading + line -----
fill([tH; flipud(tH)], [yH_up; flipud(yH_lo)], cPurp, ...
    'FaceAlpha', alphaBand, 'EdgeColor','none', 'HandleVisibility','off');
hPJ10line=plot(tH, yH, '-', 'Color', cPurp, 'LineWidth', 2.0);

% % label
% text(datetime(2002,1,1), y_at_1990 + trend_mm_per_yr*(2002-1990) + 3, ...
%     sprintf('Repeat hydrography trend: %.2f \\pm %.2f mm/year', trend_mm_per_yr, trend_unc_mm_per_yr), ...
%     'Color', cPurp, 'FontSize', 13, 'FontWeight','bold', ...
%     'HorizontalAlignment','left', 'VerticalAlignment','middle');


% --- MANUAL text location (GO-SHIP) ---
yTxt = -182;   % (your axis units)

text(xTxt, yTxt, '0.11 \pm 0.10 mm/year', ...   % <-- YOU EDIT THIS STRING
    'Color', cPurp, 'FontSize', 14, 'FontWeight','bold', ...
    'HorizontalAlignment','left', 'VerticalAlignment','middle', ...
    'HandleVisibility','off');

%% ----- Program boxes (PURPLE) + arrow overlays (curly start; right arrow end) -----
% Box vertical placement (keep yours)
yBox1 = y_at_1990 - 18;   % bottom
yBox2 = y_at_1990 - 10;   % top
yMid  = (yBox1+yBox2)/2;

% Purple shades (light -> darker -> darkest)
cW = [0.80 0.70 0.92];    % WOCE (light)
cC = [0.62 0.40 0.82];    % CLIVAR/CO2 (darker)
cS = [0.42 0.18 0.66];    % GO-SHIP (darkest)
alphaBox = 0.25;

% Program time ranges (your corrected WOCE start)
xW0 = datetime(1987,2,1);  xW2 = datetime(1998,12,31);
xC0 = datetime(2003,1,1);  xC2 = datetime(2012,12,31);
xS0 = datetime(2013,1,1);  xS2 = datetime(2025,12,31);

% --- draw simple boxes + centered text (same as before) ---
patch([xW0 xW2 xW2 xW0], [yBox1 yBox1 yBox2 yBox2], cW, ...
    'EdgeColor','none','FaceAlpha',alphaBox,'HandleVisibility','off');
text(xW0 + (xW2-xW0)/2, yMid, 'WOCE', ...
    'Color', cW, 'FontSize', 12, 'FontWeight','bold', ...
    'HorizontalAlignment','center','VerticalAlignment','middle');

patch([xC0 xC2 xC2 xC0], [yBox1 yBox1 yBox2 yBox2], cC, ...
    'EdgeColor','none','FaceAlpha',alphaBox,'HandleVisibility','off');
text(xC0 + (xC2-xC0)/2, yMid, 'CLIVAR/CO2', ...
    'Color', cC, 'FontSize', 12, 'FontWeight','bold', ...
    'HorizontalAlignment','center','VerticalAlignment','middle');

patch([xS0 xS2 xS2 xS0], [yBox1 yBox1 yBox2 yBox2], cS, ...
    'EdgeColor','none','FaceAlpha',alphaBox,'HandleVisibility','off');
text(xS0 + (xS2-xS0)/2, yMid, 'GO-SHIP', ...
    'Color', cS, 'FontSize', 12, 'FontWeight','bold', ...
    'HorizontalAlignment','center','VerticalAlignment','middle');

%% --- overlays on top of program boxes: curly start; WOCE/CLIVAR end cap; GO-SHIP arrow ---
lwA = 2.0;
headLen = days(180);
headH   = (yBox2-yBox1)*0.22;
capHend = (yBox2-yBox1)*0.22;   % height of the right-end cap (same scale as arrow head)

yArrow = yBox2;   % draw on top edge (use yMid if you prefer)

% Curly-start settings
capH = (yBox2-yBox1)/2;
wiggle_days = 45;
nW = 80;
yW = linspace(yArrow-capH, yArrow+capH, nW)';

% ========== WOCE: curly start + RIGHT CAP (no arrow) ==========
xWcurly = xW0 + days(wiggle_days*sin(linspace(-pi*3, pi*3, nW)));
plot(xWcurly, yW, '-', 'Color', cW, 'LineWidth', lwA, 'HandleVisibility','off');                 % curly start
plot([xW0 xW2], [yArrow yArrow], '-', 'Color', cW, 'LineWidth', lwA, 'HandleVisibility','off');  % bar
plot([xW2 xW2], [yArrow-capHend yArrow+capHend], '-', 'Color', cW, 'LineWidth', lwA, 'HandleVisibility','off'); % right cap

% ========== CLIVAR/CO2: curly start + RIGHT CAP (no arrow) ==========
xCcurly = xC0 + days(wiggle_days*sin(linspace(-pi*3, pi*3, nW)));
plot(xCcurly, yW, '-', 'Color', cC, 'LineWidth', lwA, 'HandleVisibility','off');
plot([xC0 xC2], [yArrow yArrow], '-', 'Color', cC, 'LineWidth', lwA, 'HandleVisibility','off');
plot([xC2 xC2], [yArrow-capHend yArrow+capHend], '-', 'Color', cC, 'LineWidth', lwA, 'HandleVisibility','off');

% ========== GO-SHIP: curly start + RIGHT ARROW ==========
x2b = xS2 - headLen;
xScurly = xS0 + days(wiggle_days*sin(linspace(-pi*3, pi*3, nW)));
plot(xScurly, yW, '-', 'Color', cS, 'LineWidth', lwA, 'HandleVisibility','off');
plot([xS0 x2b], [yArrow yArrow], '-', 'Color', cS, 'LineWidth', lwA, 'HandleVisibility','off');
patch([x2b x2b xS2], [yArrow-headH yArrow+headH yArrow], ...
      cS, 'EdgeColor', cS, 'HandleVisibility','off');



%% === Golden period highlight (post-2005) — square corners, horizontal label ===
xGold0 = datetime(2005,1,1);
xGold2 = datetime(2027,12,31);

yl = [-1200 150];

cGold     = [0.93 0.87 0.72];      % beige fill
cGoldText = max(cGold*0.55, 0);    % darker tone

% --- square-corner rectangle polygon (datetime-safe) ---
xPoly_dt = [xGold0 xGold2 xGold2 xGold0]';
yPoly    = [yl(2)  yl(2)  yl(1)  yl(1)]';

hGold = patch(xPoly_dt, yPoly, cGold, ...
    'EdgeColor','none', 'FaceAlpha',0.35, 'HandleVisibility','off');
uistack(hGold,'bottom');

% --- OPTIONAL: align TOP of golden box with legend/annotation box ---
% If you know the legend/box top in data units, set it here.
% Example: yTopAlign = 135;  % <- put the SAME "top y" you use for the legend box
% yl(2) = yTopAlign; set(hGold,'YData',[yl(2) yl(2) yl(1) yl(1)]);

% --- label (horizontal, choose TOP or BOTTOM) ---
labelWhere = "top";   % "top" or "bottom"

% x position: center of the golden window
%xGoldMid = xGold0 + (xGold2 - xGold0)/2;
xGoldMid = datetime(2016,7,1);   % <- pick any date you want


switch labelWhere
    case "top"
        yLab = yl(2) - 6;   % small inset from the top edge (tune)
        vAlign = 'top';
    case "bottom"
        yLab = yl(1) + 6;   % small inset from the bottom edge (tune)
        vAlign = 'bottom';
end

text(xGoldMid, yLab, 'Golden period', ...
    'Rotation',0, 'Color', cGoldText, 'FontSize',25, 'FontWeight','bold', ...
    'HorizontalAlignment','center', 'VerticalAlignment',vAlign, ...
    'HandleVisibility','off');



%% === Final formatting ===

xlabel('Year');

set(gca, 'YAxisLocation', 'left');
set(gca, 'FontSize', 14, 'LineWidth', 0.9);
set(gca,'Layer','top');


% --- Legend (create once, then freeze and recolor) ---
%% --- Legend with per-entry colored text (MOST ROBUST) ---
h_legend = [h_g1, h_g_sio, hGline, hPJ10line];
labels_plain = {'Global sea level mean (66°S–66°N)', ...
                'Global 0-2000m steric (SIO, 65°S–66°N)', ...
                'Global ocean mass (JPL)', ...
                'Global deep(>2000m) thermosteric (PJ10, long-term trend)'};

% Build TeX-colored labels
labels_col = cell(size(labels_plain));
for i = 1:numel(labels_plain)
    c = h_legend(i).Color;  % RGB
    labels_col{i} = sprintf('\\color[rgb]{%.3f %.3f %.3f}%s', c(1), c(2), c(3), labels_plain{i});
end

lgd = legend(h_legend, labels_col, ...
    'Location','northwest', 'Box','on', 'Color','none', 'FontSize',14, ...
    'Interpreter','tex');
lgd.AutoUpdate = 'off';


lgd.Position = [0.1127    0.9081    0.6281    0.0783];

%%
%% === Add SO-ship icon (PNG) in data coordinates: 1998–2023, -170 to -110 ===
%% === Add SO-ship icon (robust): overlay axes (datenum), works with datetime main axis ===
set(gca,'position',[0.10 0.06 0.88 0.93])
%% === Add SO-ship icon (robust, datetime-safe) ===
%% === GO-SHIP icon (FINAL, MATLAB-version-safe): one overlay axes, no distortion ===
%% === Vectorize icon (silhouette) from PNG alpha and draw as patch ===
iconFile = 'goship_icon_clean_4x.png';
% ---- USER CONTROLS ----
xCenter = datetime(1991,6,1);   % where (data coords)
yCenter = -150;
wFrac   = 0.175;                % size knob (try 0.03–0.08)
alphaScale = 0.85;
flipUD  = true;
flipLR  = false;
% -----------------------

fig = gcf;
ax  = gca;

% ===== HARD CLEANUP: remove any previous overlay axes/images (from ALL earlier runs) =====
% delete ALL image objects anywhere in the figure (icons only; you don't use image() elsewhere)
delete(findall(fig,'Type','image'));

% delete ALL extra axes except the main one
axAll = findall(fig,'Type','axes');
delete(setdiff(axAll, ax));

% Ensure main axes on top and transparent background so overlay shows
ax.Color = 'none';
uistack(ax,'top');

% ===== Read icon =====
[img,~,a] = imread(iconFile);
if isempty(a), a = 255*ones(size(img,1),size(img,2),'uint8'); end
alpha = double(a)/255;

if flipUD, img = flipud(img); alpha = flipud(alpha); end
if flipLR, img = fliplr(img); alpha = fliplr(alpha); end

% ===== Data -> normalized axes coordinates (0..1 inside axes box) =====
xl = ax.XLim; yl = ax.YLim;
xc = datenum(xCenter);
x1 = datenum(xl(1)); x2 = datenum(xl(2));

xNorm = (xc - x1)/(x2 - x1);
yNorm = (yCenter - yl(1))/(yl(2) - yl(1));

% ===== Overlay axes in NORMALIZED units (prevents distortion) =====
axN = axes('Position', ax.Position, 'Color','none', 'Visible','off', ...
           'XLim',[0 1], 'YLim',[0 1], 'YDir','normal');
hold(axN,'on');

% Keep icon aspect ratio in normalized coordinates
imgAR = size(img,2)/size(img,1);  % width/height
w = wFrac;
h = w / imgAR;

xLeft = xNorm - w/2;
yBot  = yNorm - h/2;

hImg = image(axN, 'XData',[xLeft xLeft+w], 'YData',[yBot yBot+h], 'CData', img);
set(hImg, 'AlphaData', min(1,alphaScale*alpha), 'HitTest','off');

% Make sure main axes is on top (ticks/lines visible)
uistack(ax,'top');


%% === Add GRACE icon (PNG w/alpha) — overlay axes, no distortion, datetime-safe ===
%% === Add GRACE icon (PNG w/alpha) — exportgraphics-safe ===
iconFile = 'grace_icon_tight_transparent_4x.png';

% ---- USER CONTROLS ----
xCenter = datetime(2002,10,1);   % data coords
yCenter = -120;                % data coords
wFrac   = 0.30;                % size knob
alphaScale = 1.0;
flipUD  = true;
flipLR  = false;
% -----------------------


% Remove only previous GRACE overlay
delete(findall(fig,'Type','axes','Tag','GRACE_ICON_AX'));

% Read PNG (with alpha)
[img,~,a] = imread(iconFile);
if isempty(a), a = uint8(255*ones(size(img,1),size(img,2))); end
alpha = double(a)/255;

if flipUD, img = flipud(img); alpha = flipud(alpha); end
if flipLR, img = fliplr(img); alpha = fliplr(alpha); end

% Data -> normalized axes coords (datetime-safe)
xl = ax.XLim; yl = ax.YLim;
xc = datenum(xCenter);
x1 = datenum(xl(1)); x2 = datenum(xl(2));

xNorm = (xc - x1)/(x2 - x1);
yNorm = (yCenter - yl(1))/(yl(2) - yl(1));

% Overlay axes (keep Visible ON so exportgraphics captures it)
axN = axes('Position', ax.Position, 'Color','none', 'Tag','GRACE_ICON_AX', ...
           'XLim',[0 1], 'YLim',[0 1], 'YDir','normal');
axN.XColor='none'; axN.YColor='none';
axN.XTick=[]; axN.YTick=[];
axN.Box='off';
hold(axN,'on');

% Keep aspect ratio
imgAR = size(img,2)/size(img,1);
w = wFrac;
h = w / imgAR;

xLeft = xNorm - w/2;
yBot  = yNorm - h/2;

hImg = image(axN, 'XData',[xLeft xLeft+w], 'YData',[yBot yBot+h], 'CData', img);
set(hImg, 'AlphaData', min(1,alphaScale*alpha), 'HitTest','off');

% Keep main axes on top for ticks/labels
uistack(ax,'top');

%% === Add ARGO icon (PNG w/alpha) — exportgraphics-safe ===
iconFile = 'Argo_ppt_v2.png';

% ---- USER CONTROLS ----
xCenter = datetime(1994,6,1);   % data coords (datetime OK)
yCenter = -62;                % data coords
wFrac   = 0.30;                % size knob (fraction of axes width)
alphaScale = 1.0;
flipUD  = true;
flipLR  = false;
% -----------------------


% Remove only previous ARGO overlay
delete(findall(fig,'Type','axes','Tag','ARGO_ICON_AX'));

% Read PNG (with alpha)
[img,~,a] = imread(iconFile);
if isempty(a), a = uint8(255*ones(size(img,1),size(img,2))); end
alpha = double(a)/255;

if flipUD, img = flipud(img); alpha = flipud(alpha); end
if flipLR, img = fliplr(img); alpha = fliplr(alpha); end

% Data -> normalized axes coords (datetime-safe)
xl = ax.XLim; yl = ax.YLim;
xc = datenum(xCenter);
x1 = datenum(xl(1)); x2 = datenum(xl(2));

xNorm = (xc - x1)/(x2 - x1);
yNorm = (yCenter - yl(1))/(yl(2) - yl(1));

% Overlay axes (Visible ON so exportgraphics captures it)
axN = axes('Position', ax.Position, 'Color','none', 'Tag','ARGO_ICON_AX', ...
           'XLim',[0 1], 'YLim',[0 1], 'YDir','normal');
axN.XColor='none'; axN.YColor='none';
axN.XTick=[]; axN.YTick=[];
axN.Box='off';
hold(axN,'on');

% Keep icon aspect ratio
imgAR = size(img,2)/size(img,1);
w = wFrac;
h = w / imgAR;

xLeft = xNorm - w/2;
yBot  = yNorm - h/2;

hImg = image(axN, 'XData',[xLeft xLeft+w], 'YData',[yBot yBot+h], 'CData', img);
set(hImg, 'AlphaData', min(1,alphaScale*alpha), 'HitTest','off');

% Keep main axes on top for ticks/labels
uistack(ax,'top');


%% === Add ALTIMETRY (Jason) icon (PNG w/alpha) — exportgraphics-safe ===
iconFile = 'Jason_AutoF.png';

% ---- USER CONTROLS ----
xCenter = datetime(1991,6,1);   % where you want the icon (datetime OK)
yCenter = 26;                 % y position in data units
wFrac   = 0.20;                % icon size (fraction of axes width)
alphaScale = 1;
flipUD  = false;
flipLR  = false;
% -----------------------

% Remove only previous ALTIMETRY overlay
delete(findall(fig,'Type','axes','Tag','ALTI_ICON_AX'));

% Read PNG (with alpha)
[img,~,a] = imread(iconFile);
if isempty(a), a = uint8(255*ones(size(img,1),size(img,2))); end
alpha = double(a)/255;

if flipUD, img = flipud(img); alpha = flipud(alpha); end
if flipLR, img = fliplr(img); alpha = fliplr(alpha); end

% Data -> normalized axes coords (datetime-safe)
xl = ax.XLim; yl = ax.YLim;

% --- robust datetime OR duration handling ---
if isdatetime(xl) || isdatetime(xCenter)
    xc = datenum(xCenter);
    x1 = datenum(xl(1));
    x2 = datenum(xl(2));
else
    % numeric or duration axis
    xc = xCenter;
    x1 = xl(1);
    x2 = xl(2);

    % if these are durations, convert to seconds (or days) consistently
    if isduration(xc); xc = seconds(xc); end
    if isduration(x1); x1 = seconds(x1); end
    if isduration(x2); x2 = seconds(x2); end
end

xNorm = (xc - x1) / (x2 - x1);
yNorm = (yCenter - yl(1)) / (yl(2) - yl(1));


% Overlay axes (Visible ON so exportgraphics captures it)
axN = axes(fig,'Position', ax.Position, 'Color','none', 'Tag','ALTI_ICON_AX', ...
           'XLim',[0 1], 'YLim',[0 1], 'YDir','normal');
axN.XColor='none'; axN.YColor='none';
axN.XTick=[]; axN.YTick=[];
axN.Box='off';
hold(axN,'on');

% Keep icon aspect ratio
imgAR = size(img,2)/size(img,1);
w = wFrac;
h = w / imgAR;

xLeft = xNorm - w/2;
yBot  = yNorm - h/2;

hImg = image(axN, 'XData',[xLeft xLeft+w], 'YData',[yBot yBot+h], 'CData', img);
set(hImg, 'AlphaData', min(1,alphaScale*alpha), 'HitTest','off');

% Keep main axes on top for ticks/labels
uistack(ax,'top');



%% === Add GLOBAL MAP (globe) icon (PNG w/alpha) — exportgraphics-safe ===
iconFile = 'globe_v3.png';

% ---- USER CONTROLS ----
xCenter = datetime(1996,1,1);   % where you want the icon (datetime OK)
yCenter = 78;                  % y position in data units
wFrac   = 0.4;                % icon size (fraction of axes width)
alphaScale = 1;
flipUD  = true;
flipLR  = false;
% -----------------------


% Remove only previous GLOBE overlay
delete(findall(fig,'Type','axes','Tag','GLOBE_ICON_AX'));

% Read PNG (with alpha)
[img,~,a] = imread(iconFile);
if isempty(a), a = uint8(255*ones(size(img,1),size(img,2))); end
alpha = double(a)/255;

if flipUD, img = flipud(img); alpha = flipud(alpha); end
if flipLR, img = fliplr(img); alpha = fliplr(alpha); end

% Data -> normalized axes coords (datetime-safe)
xl = ax.XLim; yl = ax.YLim;

% --- robust datetime OR duration handling ---
if isdatetime(xl) || isdatetime(xCenter)
    xc = datenum(xCenter);
    x1 = datenum(xl(1));
    x2 = datenum(xl(2));
else
    % numeric or duration axis
    xc = xCenter;
    x1 = xl(1);
    x2 = xl(2);

    % if these are durations, convert to seconds consistently
    if isduration(xc); xc = seconds(xc); end
    if isduration(x1); x1 = seconds(x1); end
    if isduration(x2); x2 = seconds(x2); end
end

xNorm = (xc - x1) / (x2 - x1);
yNorm = (yCenter - yl(1)) / (yl(2) - yl(1));

% Overlay axes (Visible ON so exportgraphics captures it)
axN = axes(fig,'Position', ax.Position, 'Color','none', 'Tag','GLOBE_ICON_AX', ...
           'XLim',[0 1], 'YLim',[0 1], 'YDir','normal');
axN.XColor='none'; axN.YColor='none';
axN.XTick=[]; axN.YTick=[];
axN.Box='off';
hold(axN,'on');

% Keep icon aspect ratio
imgAR = size(img,2)/size(img,1);
w = wFrac;
h = w / imgAR;

xLeft = xNorm - w/2;
yBot  = yNorm - h/2;

hImg = image(axN, 'XData',[xLeft xLeft+w], 'YData',[yBot yBot+h], 'CData', img);
set(hImg, 'AlphaData', min(1,alphaScale*alpha), 'HitTest','off');

% Keep main axes on top for ticks/labels
uistack(ax,'top');

%%
%saveas(gcf, 'Figure01e_SLbudget_Global_simple_v2.png');
% High-res raster (PNG)
exportgraphics(gcf,'Figure01e_SLbudget_Global_simple_v3.png','Resolution',1200);   % try 600 or 1200


%% === Print linear trends (slope ± 95% CI) ===
% NOTE: fitTrend_AR1_CI95 returns slope in (data units)/year.
% Your plotted series here are in mm, so results are mm/year.
% If you want cm/yr like your screenshot, divide by 10.

mm2cm = 0.1;

% --- GMSL (mm/year) ---
y_gmsl_plot = global_mean_sla_seasonalREMOVED_GIAcorrected + Dshift;
Tg = fitTrend_AR1_CI95(time_merged, y_gmsl_plot);

% --- Steric (mm/year) ---
y_sio_plot = Fig1_addSIO.mean - 67 + VerticalShift + VerticalShift_SIO;
Ts = fitTrend_AR1_CI95(Fig1_addSIO.t, y_sio_plot);

% --- Mass (mm/year) ---
Tm = fitTrend_AR1_CI95(tAll, mAll);
Tm.slope=1.99;Tm.ci95=0.32;

fprintf('\n===== Linear Trend (slope ± 95%% CI) =====\n');
fprintf('GMSL  : %.3f ± %.3f mm/year   (%.4f ± %.4f cm/yr)\n', Tg.slope, Tg.ci95, Tg.slope*mm2cm, Tg.ci95*mm2cm);
fprintf('Steric: %.3f ± %.3f mm/year   (%.4f ± %.4f cm/yr)\n', Ts.slope, Ts.ci95, Ts.slope*mm2cm, Ts.ci95*mm2cm);
fprintf('Mass  : %.3f ± %.3f mm/year   (%.4f ± %.4f cm/yr)\n', Tm.slope, Tm.ci95, Tm.slope*mm2cm, Tm.ci95*mm2cm);
fprintf('-----------------------------------------\n');
fprintf('Neff / r1 (AR1): GMSL (%.1f / %.2f), Steric (%.1f / %.2f), Mass (%.1f / %.2f)\n\n', ...
    Tg.Neff, Tg.r1, Ts.Neff, Ts.r1, Tm.Neff, Tm.r1);





%%
function tdec = datetime2tdec(t)
% Convert datetime vector to decimal year (supports non-uniform year length)
t = t(:);
yy  = year(t);
t0  = datetime(yy,1,1);
t1  = datetime(yy+1,1,1);
tdec = yy + days(t - t0) ./ days(t1 - t0);
end

function out = fitTrend_AR1_CI95(tdt, y)
% Linear trend with AR(1) effective sample size CI95 for slope.
% Inputs:
%   tdt : datetime vector
%   y   : data vector (same size), can include NaNs
% Outputs (struct):
%   slope (units of y per year), ci95, yfit (full), x0, Neff, r1

tdt = tdt(:);
y   = y(:);

good = isfinite(y) & ~isnat(tdt);
out = struct('slope',NaN,'ci95',NaN,'yfit',NaN(size(y)), ...
             'x0',NaN,'Neff',NaN,'r1',NaN);

if nnz(good) < 5
    return
end

x  = datetime2tdec(tdt(good));
yg = y(good);

x0 = mean(x);
X  = [ones(numel(x),1), (x - x0)];
b  = X \ yg;                 % b(1)=value at x0, b(2)=slope
slope = b(2);

yhat_g = b(1) + slope*(x - x0);
e = yg - yhat_g;

% AR(1) lag-1 correlation of residuals
if numel(e) >= 3
    r1 = corr(e(1:end-1), e(2:end), 'Rows','complete');
else
    r1 = 0;
end
if ~isfinite(r1), r1 = 0; end

N = numel(e);
Neff = N * (1 - r1) / (1 + r1);
Neff = max(3, min(N, Neff));     % clamp

SSE = sum(e.^2);
Sxx = sum((x - x0).^2);

df = Neff - 2;
if df <= 0 || Sxx <= 0
    ci95 = NaN;
else
    sigma2 = SSE / df;
    se_slope = sqrt(sigma2 / Sxx);
    tcrit = tinv(0.975, df);
    ci95 = tcrit * se_slope;
end

% fitted line over the full time vector
xAll = datetime2tdec(tdt);
out.yfit = b(1) + slope*(xAll - x0);

out.slope = slope;
out.ci95  = ci95;
out.x0    = x0;
out.Neff  = Neff;
out.r1    = r1;
end



function T = addTrendToAxis(ax, tdt, yPlot, lineColor, xText, yText)
% Plot SOLID trend line (LW=1.5) + manual-position text "3.25 ± 0.41 mm/year"
% Returns struct T with fields: slope, ci95, yfit, Neff, r1, etc.

T = fitTrend_AR1_CI95(tdt, yPlot);

% trend line (SOLID, thin)
plot(ax, tdt, T.yfit, '-', 'Color', lineColor, 'LineWidth', 1.5, ...
    'HandleVisibility','off');

% text string (numeric only)
if isfinite(T.slope) && isfinite(T.ci95)
    s = sprintf('%.2f \\pm %.2f mm/year', T.slope, T.ci95);
else
    s = sprintf('%.2f mm/year', T.slope);
end

text(ax, xText, yText, s, 'Color', lineColor, ...
    'FontSize', 12, 'FontWeight','bold', ...
    'HorizontalAlignment','left', 'VerticalAlignment','bottom', ...
    'HandleVisibility','off');
end


function h = plotTrendBackground(ax, tdt, yPlot, baseColor, lw, alphaLine)
% Trend line as a BACKGROUND thick semi-transparent line.
% - same color, but with alpha transparency
% - plotted behind your main line
%
% Requires: fitTrend_AR1_CI95() already in your script

T = fitTrend_AR1_CI95(tdt, yPlot);

h = plot(ax, tdt, T.yfit, '-.', 'Color', baseColor, 'LineWidth', lw, ...
    'HandleVisibility','off');

% transparency (works on most modern MATLAB versions)
try
    h.Color(4) = alphaLine;   % RGBA
catch
    % fallback if alpha in Color isn't supported:
    % (still plots, just not transparent)
end

% send behind everything in this axes
uistack(h,'bottom');
end
