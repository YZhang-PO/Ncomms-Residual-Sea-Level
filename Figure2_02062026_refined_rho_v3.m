%% Figure 2. Site locations, time series and trends
clc;clear;close all

load('Figure2_3x3_7Locations_Components_20250219.mat')
load('ArgoProfiles_7LOCATIONS.mat')
load('ResidualTrendsWithErrors_20250219.mat')
load('DeepStericSeaLevel_Trends_Error.mat','Trend_DSSL','Error_DSSL')

load('FN_UniformGrid1x1_Residual_ARGOensemble_05_22.mat','TIME_ALL','TIME_ALL_nonan')

TREND(:,1)=Trends_R_E;

TREND(:,2)=Trend_DSSL;

ERROR(:,1)=Errors_R_E;
ERROR(:,2)=Error_DSSL;

load('Z_SSL_MOVE1_rho.mat')
load('Z_SSL_MOVE3_rho.mat')
load('Z_SSL_RAPIDwest_rho.mat')
load('Z_SSL_RAPIDmarwest_rho.mat')
load('Z_SSL_RAPIDeast_rho.mat')
load('Z_SSL_BATS_rho.mat')
load('Z_SSL_HOTS_rho.mat')

figure
set(gcf,'Units','inches')
set(gcf,'position',[0,0, 9 15])

% Define color scheme for lines
colors = [
    0, 0, 1;   % Blue
    0.8500, 0.3250, 0.0980; % Orange
    0.9290, 0.6940, 0.1250; % Yellow
    0.4940, 0.1840, 0.5560; % Purple
    0.4660, 0.6740, 0.1880; % Green
    0.3010, 0.7450, 0.9330; % Light Blue
    0, 0, 0            % Black
];

subp00=subplot(5,2,1);

m_proj('miller','lon',[-180 180],'lat',[-60 60]);

m_coast('patch',[.8 .8 .8],'edgecolor','none');
hold on

m_grid('tickdir','out','linewi',1.5, ...
       'ytick',[ -50 -25 0 25 50], ...
       'xtick',[-120 -60 0 60 120], ...
       'fontsize',12,'linestyle','none');

m_plot(-158,22.75,'ks','MarkerSize',6,'MarkerFaceColor','k')

m_plot(-64.17,31.67,'kd','MarkerSize',6,'MarkerFaceColor','k')

% RAPIDwest
m_plot(-76.50,26.50,'k^','MarkerSize',6,'MarkerFaceColor','k')
% RAPIDeast
m_plot(-23.23,26.99,'k^','MarkerSize',6,'MarkerFaceColor','k')
% RAPIDmarwest
m_plot(-50.57,24.52,'k^','MarkerSize',6,'MarkerFaceColor','k')

% MOVE1
m_plot(-51.52,15.45,'kv','MarkerSize',6,'MarkerFaceColor','k')
% MOVE3
m_plot(-60.51,16.34,'kv','MarkerSize',6,'MarkerFaceColor','k')

% %%
m_plot(-170,-25,'ks','MarkerSize',6,'MarkerFaceColor','k')
m_text(-170+3,-25,'Hawaii Ocean Time-series (HOT)', 'Color','k', 'fontsize',12)

m_plot(-170,-35,'kd','MarkerSize',6,'MarkerFaceColor','k')
m_text(-170+3,-35,'Bermuda Atlantic Time-series Study (BATS)', 'Color','k','fontsize',12)

 m_plot(-170,-45,'k^','MarkerSize',6,'MarkerFaceColor','k')
 m_text(-170+3,-45,'RAPID/MOCHA/WBTS (RAPID) AMOC Transport Mooring Arrays', 'Color','k','fontsize',12)

 m_plot(-170,-55,'kv','MarkerSize',6,'MarkerFaceColor','k')
 m_text(-170+3,-55,'Meridional Overturning Variability Experiment (MOVE) Transport Mooring Arrays', 'Color','k','fontsize',12')

% --- Common text style ---
txtFS = 12;
txtFN = 'Arial';
arrLW = 1;

% ---- HOT (simple text, no arrow) ----
m_text(-165, 29, 'HOT', 'FontName',txtFN,'FontSize',txtFS,'FontWeight','normal', ...
    'HorizontalAlignment','left','VerticalAlignment','middle','Color','k');

% ---- BATS (simple text, no arrow) ----
m_text(-62,  36, 'BATS', 'FontName',txtFN,'FontSize',txtFS,'FontWeight','normal', ...
    'HorizontalAlignment','center','VerticalAlignment','bottom','Color','k');

% RAPID labels and directional arrows
% RAPIDwest
label_arrow(-105, 33, -82.50, 27.50, 'RAPIDwest', 'k', txtFS, txtFN, arrLW, 'center','bottom', 0.8);

% RAPIDmarwest
label_arrow(-30, 50, -42.00, 28.50, 'RAPIDmarwest', 'k', txtFS, txtFN, arrLW, 'center','bottom', 0.8);

% RAPIDeast
label_arrow(  10, 34, -16.23, 27.99, 'RAPIDeast', 'k', txtFS, txtFN, arrLW, 'center','bottom', 0.8);

% ---- MOVE labels (black text + short arrow) ----
label_arrow(-87,  0, -62.00, 16.00, 'MOVE3', 'k', txtFS, txtFN, arrLW, 'center','top', 0.8);
label_arrow(-25,  -5, -49.52, 15.00, 'MOVE1', 'k', txtFS, txtFN, arrLW, 'center','top', 0.8);

% Subplot 1 (BATS)
subp11=subplot(5,2,3);
hold on; grid on; box on;

% Plot residuals for BATS
yyaxis left
plot(TIME_ALL, movmean(Residual_ensemble.BATS - nanmean(Residual_ensemble.BATS), 12), '-', 'LineWidth', 2, 'Color', colors(1, :));
plot(TIME_ALL, movmean(Residual_BOA.BATS - nanmean(Residual_BOA.BATS), 12), '-', 'LineWidth', 1, 'Color', colors(2, :));
plot(TIME_ALL, movmean(Residual_IAP.BATS - nanmean(Residual_IAP.BATS), 12), '-', 'LineWidth', 1, 'Color', colors(3, :));
plot(TIME_ALL, movmean(Residual_GDCSM.BATS - nanmean(Residual_GDCSM.BATS), 12), '-', 'LineWidth', 1, 'Color', colors(4, :));
plot(TIME_ALL, movmean(Residual_JAMSTEC.BATS - nanmean(Residual_JAMSTEC.BATS), 12), '-', 'LineWidth', 1, 'Color', colors(5, :));
plot(TIME_ALL, movmean(Residual_SIO.BATS - nanmean(Residual_SIO.BATS), 12), '-', 'LineWidth', 1, 'Color', colors(6, :));
plot(TIME_BATS, movmean(SSLa_BATS, 12), '-', 'LineWidth', 2, 'Color', colors(7, :));

xlim([2005 2023])
ylim([-60 60])
yticks(-50:20:50)
ylabel('DSSLa (mm)', 'FontSize', 12)
xticks(2005:5:2022)
xticklabels({});
ax = gca;
ax.YColor = 'k';

title('BATS (2000–4250m)', 'FontSize', 12, 'FontWeight', 'normal' );

% Right y-axis for Argo Profile Number
yyaxis right
bar(TIME_ALL, ArgoProfiles_7LOCATIONS(:, 1), 'FaceColor', [0.7 0.7 0.7], 'EdgeColor', 'none')

ylim([0 40])
yticks(0:20:40)
yticklabels({});
ax = gca;
ax.YColor = 'k';
% Legend
set(gca,'fontsize',12);

% Subplot 2 (HOT)
subp12=subplot(5,2,4);
hold on; grid on; box on;

yyaxis left
plot(TIME_ALL, movmean(Residual_ensemble.HOT - nanmean(Residual_ensemble.HOT), 12), '-', 'LineWidth', 2, 'Color', colors(1, :));
plot(TIME_ALL, movmean(Residual_BOA.HOT - nanmean(Residual_BOA.HOT), 12), '-', 'LineWidth', 1, 'Color', colors(2, :));
plot(TIME_ALL, movmean(Residual_IAP.HOT - nanmean(Residual_IAP.HOT), 12), '-', 'LineWidth', 1, 'Color', colors(3, :));
plot(TIME_ALL, movmean(Residual_GDCSM.HOT - nanmean(Residual_GDCSM.HOT), 12), '-', 'LineWidth', 1, 'Color', colors(4, :));
plot(TIME_ALL, movmean(Residual_JAMSTEC.HOT - nanmean(Residual_JAMSTEC.HOT), 12), '-', 'LineWidth', 1, 'Color', colors(5, :));
plot(TIME_ALL, movmean(Residual_SIO.HOT - nanmean(Residual_SIO.HOT), 12), '-', 'LineWidth', 1, 'Color', colors(6, :));
plot(TIME_HOTS, movmean(SSLa_HOTS, 12), '-', 'LineWidth', 2, 'Color', colors(7, :));

xlim([2005 2023])
ylim([-60 60])
yticklabels({});
yticks(-50:20:50)

xticks(2005:5:2022)
xticklabels({});

ax = gca;
ax.YColor = 'k';

title('HOT (2000–4550m)', 'FontSize', 12, 'FontWeight', 'normal' );

yyaxis right
bar(TIME_ALL, ArgoProfiles_7LOCATIONS(:, 2), 'FaceColor', [0.7 0.7 0.7], 'EdgeColor', 'none')
ylabel('Argo Profile #', 'FontSize', 12)
ylim([0 40])
yticks(0:20:40)
ax = gca;
ax.YColor = 'k';
set(gca,'fontsize',12);

% Subplot 3 (RAPIDwest)
subp21=subplot(5,2,5);
hold on; grid on; box on;

yyaxis left
plot(TIME_ALL, movmean(Residual_ensemble.RAPIDwest - nanmean(Residual_ensemble.RAPIDwest), 12), '-', 'LineWidth', 2, 'Color', colors(1, :));
plot(TIME_ALL, movmean(Residual_BOA.RAPIDwest - nanmean(Residual_BOA.RAPIDwest), 12), '-', 'LineWidth', 1, 'Color', colors(2, :));
plot(TIME_ALL, movmean(Residual_IAP.RAPIDwest - nanmean(Residual_IAP.RAPIDwest), 12), '-', 'LineWidth', 1, 'Color', colors(3, :));
plot(TIME_ALL, movmean(Residual_GDCSM.RAPIDwest - nanmean(Residual_GDCSM.RAPIDwest), 12), '-', 'LineWidth', 1, 'Color', colors(4, :));
plot(TIME_ALL, movmean(Residual_JAMSTEC.RAPIDwest - nanmean(Residual_JAMSTEC.RAPIDwest), 12), '-', 'LineWidth', 1, 'Color', colors(5, :));
plot(TIME_ALL, movmean(Residual_SIO.RAPIDwest - nanmean(Residual_SIO.RAPIDwest), 12), '-', 'LineWidth', 1, 'Color', colors(6, :));
plot(TIME_RAPID, movmean(SSLa_RAPIDwest, 12), '-', 'LineWidth', 2, 'Color', colors(7, :));

xlim([2005 2023])
ylim([-60 60])
yticks(-50:20:50)
ylabel('DSSLa (mm)', 'FontSize', 12)
xticks(2005:5:2022)
xticklabels({});

ax = gca;
ax.YColor = 'k';

title('RAPIDwest (2000–4820m)', 'FontSize', 12, 'FontWeight', 'normal' );

yyaxis right
bar(TIME_ALL, ArgoProfiles_7LOCATIONS(:, 3), 'FaceColor', [0.7 0.7 0.7], 'EdgeColor', 'none')

ylim([0 40])
yticks(0:20:40)
yticklabels({});
ax = gca;
ax.YColor = 'k';
set(gca,'fontsize',12);

% Subplot 4 (RAPIDmarwest)
subp22=subplot(5,2,6);
hold on; grid on; box on;

yyaxis left
plot(TIME_ALL, movmean(Residual_ensemble.RAPIDmarwest - nanmean(Residual_ensemble.RAPIDmarwest), 12), '-', 'LineWidth', 2, 'Color', colors(1, :));
plot(TIME_ALL, movmean(Residual_BOA.RAPIDmarwest - nanmean(Residual_BOA.RAPIDmarwest), 12), '-', 'LineWidth', 1, 'Color', colors(2, :));
plot(TIME_ALL, movmean(Residual_IAP.RAPIDmarwest - nanmean(Residual_IAP.RAPIDmarwest), 12), '-', 'LineWidth', 1, 'Color', colors(3, :));
plot(TIME_ALL, movmean(Residual_GDCSM.RAPIDmarwest - nanmean(Residual_GDCSM.RAPIDmarwest), 12), '-', 'LineWidth', 1, 'Color', colors(4, :));
plot(TIME_ALL, movmean(Residual_JAMSTEC.RAPIDmarwest - nanmean(Residual_JAMSTEC.RAPIDmarwest), 12), '-', 'LineWidth', 1, 'Color', colors(5, :));
plot(TIME_ALL, movmean(Residual_SIO.RAPIDmarwest - nanmean(Residual_SIO.RAPIDmarwest), 12), '-', 'LineWidth', 1, 'Color', colors(6, :));
plot(TIME_RAPID(1:196), movmean(SSLa_RAPIDmarwest(1:196) , 12), '-', 'LineWidth', 2, 'Color', colors(7, :));

xlim([2005 2023])
ylim([-60 60])
yticks(-50:20:50)
yticklabels({});

xticks(2005:5:2022)
xticklabels({});

ax = gca;
ax.YColor = 'k';

title('RAPIDmarwest (2000–4820m)', 'FontSize', 12, 'FontWeight', 'normal' );

yyaxis right
bar(TIME_ALL, ArgoProfiles_7LOCATIONS(:, 4), 'FaceColor', [0.7 0.7 0.7], 'EdgeColor', 'none')
ylabel('Argo Profile #', 'FontSize', 12)
ylim([0 40])
yticks(0:20:40)
ax = gca;
ax.YColor = 'k';
set(gca,'fontsize',12);

% Subplot 5 (RAPIDeast)
subp31=subplot(5,2,7);
hold on; grid on; box on;

yyaxis left
plot(TIME_ALL, movmean(Residual_ensemble.RAPIDeast - nanmean(Residual_ensemble.RAPIDeast), 12), '-', 'LineWidth', 2, 'Color', colors(1, :));
plot(TIME_ALL, movmean(Residual_BOA.RAPIDeast - nanmean(Residual_BOA.RAPIDeast), 12), '-', 'LineWidth', 1, 'Color', colors(2, :));
plot(TIME_ALL, movmean(Residual_IAP.RAPIDeast - nanmean(Residual_IAP.RAPIDeast), 12), '-', 'LineWidth', 1, 'Color', colors(3, :));
plot(TIME_ALL, movmean(Residual_GDCSM.RAPIDeast - nanmean(Residual_GDCSM.RAPIDeast), 12), '-', 'LineWidth', 1, 'Color', colors(4, :));
plot(TIME_ALL, movmean(Residual_JAMSTEC.RAPIDeast - nanmean(Residual_JAMSTEC.RAPIDeast), 12), '-', 'LineWidth', 1, 'Color', colors(5, :));
plot(TIME_ALL, movmean(Residual_SIO.RAPIDeast - nanmean(Residual_SIO.RAPIDeast), 12), '-', 'LineWidth', 1, 'Color', colors(6, :));
plot(TIME_RAPID, movmean(SSLa_RAPIDeast, 12), '-', 'LineWidth', 2, 'Color', colors(7, :));

xlim([2005 2023])
ylim([-60 60])
yticks(-50:20:50)
ylabel('DSSLa (mm)', 'FontSize', 12)
xticks(2005:5:2022)
xticklabels({});

ax = gca;
ax.YColor = 'k';

title('RAPIDeast (2000-4820m)', 'FontSize', 12, 'FontWeight', 'normal' );

yyaxis right
bar(TIME_ALL, ArgoProfiles_7LOCATIONS(:, 5), 'FaceColor', [0.7 0.7 0.7], 'EdgeColor', 'none')

ylim([0 40])
yticks(0:20:40)
yticklabels({});
ax = gca;
ax.YColor = 'k';
set(gca,'fontsize',12);

% Subplot 6 (MOVE1)
subp32=subplot(5,2,8);
hold on; grid on; box on;

yyaxis left
plot(TIME_ALL, movmean(Residual_ensemble.MOVE1 - nanmean(Residual_ensemble.MOVE1), 12), '-', 'LineWidth', 2, 'Color', colors(1, :));
plot(TIME_ALL, movmean(Residual_BOA.MOVE1 - nanmean(Residual_BOA.MOVE1), 12), '-', 'LineWidth', 1, 'Color', colors(2, :));
plot(TIME_ALL, movmean(Residual_IAP.MOVE1 - nanmean(Residual_IAP.MOVE1), 12), '-', 'LineWidth', 1, 'Color', colors(3, :));
plot(TIME_ALL, movmean(Residual_GDCSM.MOVE1 - nanmean(Residual_GDCSM.MOVE1), 12), '-', 'LineWidth', 1, 'Color', colors(4, :));
plot(TIME_ALL, movmean(Residual_JAMSTEC.MOVE1 - nanmean(Residual_JAMSTEC.MOVE1), 12), '-', 'LineWidth', 1, 'Color', colors(5, :));
plot(TIME_ALL, movmean(Residual_SIO.MOVE1 - nanmean(Residual_SIO.MOVE1), 12), '-', 'LineWidth', 1, 'Color', colors(6, :));
plot(TIME_MOVE, movmean(SSLa_MOVE1, 12), '-', 'LineWidth', 2, 'Color', colors(7, :));

xlim([2005 2023])
ylim([-60 60])
yticks(-50:20:50)
yticklabels({});

xticks(2005:5:2022)

ax = gca;
ax.YColor = 'k';

title('MOVE1 (2000-4950m)', 'FontSize', 12, 'FontWeight', 'normal' );

yyaxis right
bar(TIME_ALL, ArgoProfiles_7LOCATIONS(:, 6), 'FaceColor', [0.7 0.7 0.7], 'EdgeColor', 'none')
ylabel('Argo Profile #', 'FontSize', 12)
ylim([0 40])
yticks(0:20:40)
ax.YColor = 'k';
set(gca,'fontsize',12);

% Subplot 7 (MOVE3)
subp41=subplot(5,2,9);
hold on; grid on; box on;

yyaxis left
plot(TIME_ALL, movmean(Residual_ensemble.MOVE3 - nanmean(Residual_ensemble.MOVE3), 12), '-', 'LineWidth', 2, 'Color', colors(1, :));
plot(TIME_ALL, movmean(Residual_BOA.MOVE3 - nanmean(Residual_BOA.MOVE3), 12), '-', 'LineWidth', 1, 'Color', colors(2, :));
plot(TIME_ALL, movmean(Residual_IAP.MOVE3 - nanmean(Residual_IAP.MOVE3), 12), '-', 'LineWidth', 1, 'Color', colors(3, :));
plot(TIME_ALL, movmean(Residual_GDCSM.MOVE3 - nanmean(Residual_GDCSM.MOVE3), 12), '-', 'LineWidth', 1, 'Color', colors(4, :));
plot(TIME_ALL, movmean(Residual_JAMSTEC.MOVE3 - nanmean(Residual_JAMSTEC.MOVE3), 12), '-', 'LineWidth', 1, 'Color', colors(5, :));
plot(TIME_ALL, movmean(Residual_SIO.MOVE3 - nanmean(Residual_SIO.MOVE3), 12), '-', 'LineWidth', 1, 'Color', colors(6, :));
plot(TIME_MOVE, movmean(SSLa_MOVE3, 12), '-', 'LineWidth', 2, 'Color', colors(7, :));

xlim([2005 2023])
ylim([-60 60])
yticks(-50:20:50)
ylabel('DSSLa (mm)', 'FontSize', 12)
xticks(2005:5:2022)
ax = gca;
ax.YColor = 'k';

title('MOVE3 (2000-4950m)', 'FontSize', 12, 'FontWeight', 'normal' );

yyaxis right
bar(TIME_ALL, ArgoProfiles_7LOCATIONS(:, 7), 'FaceColor', [0.7 0.7 0.7], 'EdgeColor', 'none')

ylim([0 40])
yticks(0:20:40)
yticklabels({});
ax = gca;
ax.YColor = 'k';
lgd=legend('Ensemble', 'BOA', 'IAP', 'GDCSM', 'JAMSTEC', 'SIO', 'Obs','Argo Profile #', 'Location', 'north', 'NumColumns', 8, 'Color', 'none');

set(gca,'fontsize',12);

subp42=subplot(5,2,10)

grid on; box on;
hb=barwitherr([Errors_R_E;Error_DSSL]',[Trends_R_E;Trend_DSSL]')
hb(1).FaceColor = 'B';
hb(1).FaceAlpha = 0.6;
hb(2).FaceColor = 'k';
hb(2).FaceAlpha = 0.6;

title('Linear trend (mm/year)','fontsize',12, 'FontWeight', 'normal')
ylim([-2.5,4.5])

lgnd=legend( {'Ensemble', 'Observation'},'fontsize',12,'NumColumns', 2, 'Location', 'south')
set(lgnd,'color','none');

ax = subp42;
ax.XTick = 1:7;
ax.XTickLabel = repmat({''},1,7);   % hide defaults
ax.TickLabelInterpreter = 'none';

yl = ax.YLim;
y0 = yl(1) - 0.12*range(yl);        % drop below axis a bit
labels = {'BATS','HOT','RAPID\nwest','RAPID\nmarwest','RAPID\neast','MOVE1','MOVE3'};

for k = 1:7
    text(ax, k, y0, sprintf(labels{k}), ...
        'HorizontalAlignment','center', ...
        'VerticalAlignment','top', ...
        'FontSize',10.5);
end
ax.Clipping = 'off';

set(gca,'fontsize',12)

set(subp00,'position',[0.07 0.70 0.90 0.30])

set(lgd,'position',[0.12 0.675 0.80 0.02])
lgd.Box = 'off';

set(subp11,'position',[0.08 0.53 0.39 0.12])
set(subp12,'position',[0.54 0.53 0.39 0.12])

set(subp21,'position',[0.08 0.37 0.39 0.12])
set(subp22,'position',[0.54 0.37 0.39 0.12])

set(subp31,'position',[0.08 0.21 0.39 0.12])
set(subp32,'position',[0.54 0.21 0.39 0.12])

set(subp41,'position',[0.08 0.045 0.39 0.12])
set(subp42,'position',[0.54 0.045 0.39 0.12])

% Panel labels
labels = {'a','b','c','d','e','f','g','h','i'};

axList = [subp00, subp11, subp12, subp21, subp22, subp31, subp32, subp41, subp42];

% Panels in the right column
isRight = ismember(labels, {'c','e','g','i'});

dxL = 0.06;   % left column offset
dxR = 0.03;    % Right column offset
dy  = -0.00;
w   = 0.03;
h   = 0.03;

for k = 1:numel(axList)
    ax  = axList(k);
    pos = get(ax,'Position');   % normalized figure units

    dx = dxL;
    if isRight(k), dx = dxR; end

    x = pos(1) - dx;
    y = pos(2) + pos(4) + dy;

    % clamp to avoid "Position values must be between 0 and 1"
    x = max(0.001, min(x, 1 - w - 0.001));
    y = max(0.001, min(y, 1 - h - 0.001));

    annotation(gcf,'textbox',[x y w h], ...
        'String', labels{k}, ...
        'LineStyle','none', ...
        'FitBoxToText','on', ...
        'FontName','Arial', ...
        'FontSize',16, ...
        'FontWeight','bold', ...
        'FontAngle','normal', ...
        'HorizontalAlignment','left', ...
        'VerticalAlignment','top', ...
        'Color','k');
end

exportgraphics(gcf,'Figure2_SSL_3x3Residual_refined_rho_202602.png','Resolution',900);

%% Summary statistics for the seven sites in panels b–h

% The two series are smoothed over 12 months with missing values omitted.
% Site order in panels b–h
locNames = {'BATS','HOT','RAPIDwest','RAPIDmarwest','RAPIDeast','MOVE1','MOVE3'};

% Time and obs arrays in the same order
obsTime = {
    TIME_BATS
    TIME_HOTS
    TIME_RAPID
    TIME_RAPID(1:196)           % RAPIDmarwest limited to 196 points
    TIME_RAPID
    TIME_MOVE
    TIME_MOVE};

obsSSLa = {
    SSLa_BATS
    SSLa_HOTS
    SSLa_RAPIDwest
    SSLa_RAPIDmarwest(1:196)
    SSLa_RAPIDeast
    SSLa_MOVE1
    SSLa_MOVE3};

nLoc    = numel(locNames);
Std_Ens = nan(nLoc,1);
Std_Obs = nan(nLoc,1);
RMSD    = nan(nLoc,1);          % Root mean square difference (mm)
R       = nan(nLoc,1);
P       = nan(nLoc,1);
Npoints = nan(nLoc,1);

for i = 1:nLoc

    % Smoothed residual anomaly
    res_raw  = Residual_ensemble.(locNames{i})(:);            % on TIME_ALL
    res_anom = res_raw - nanmean(res_raw);                    % remove mean
    res_sm   = movmean(res_anom, 12, 'omitnan');              % 12-month running mean
    t_res    = TIME_ALL(:);

    % Smoothed observed deep steric sea level
    t_obs      = obsTime{i}(:);
    y_obs_raw  = obsSSLa{i}(:);
    y_obs_sm   = movmean(y_obs_raw, 12, 'omitnan');           % same smoothing

    % Interpolate smoothed obs onto TIME_ALL to match residual time axis
    y_obs_on_res = interp1(t_obs, y_obs_sm, t_res);

    % ---------- Common non-NaN points ----------
    mask = ~isnan(res_sm) & ~isnan(y_obs_on_res);
    x = res_sm(mask);                 % smoothed ensemble residual anomalies
    y = y_obs_on_res(mask);           % smoothed observed DSSL
    Npoints(i) = sum(mask);

    if Npoints(i) < 3
        continue   % not enough data for statistics
    end

    % ---------- Standard deviations ----------
    Std_Ens(i) = std(x);              % mm
    Std_Obs(i) = std(y);              % mm

    % Root mean square difference
    RMSD(i) = sqrt(mean((x - y).^2));

    % ---------- Correlation and p-value ----------
    [Rmat, Pmat] = corrcoef(x, y);
    R(i) = Rmat(1,2);
    P(i) = Pmat(1,2);
end

% Trends and interval widths for panel i

% Interval levels depend on the source files.

trendEns    = TREND(1:7,1);      % ensemble trends (mm/year)
trendObs    = TREND(1:7,2);      % observed trends (mm/year)
CI_Ens_95   = ERROR(1:7,1);      % Residual interval half-width (mm/year)
CI_Obs_95   = ERROR(1:7,2);      % Observed interval half-width (mm/year)

% Site summary table
% std(residual); std(obs); trend(residual) ± CI; trend(obs) ± CI; r; p-value

StatsTable = table( ...
    locNames', ...
    Std_Ens, ...
    Std_Obs, ...
    trendEns, CI_Ens_95, ...
    trendObs, CI_Obs_95, ...
    R, P, ...
    'VariableNames', { ...
        'Location', ...
        'Std_res_mm', ...
        'Std_obs_mm', ...
        'Trend_res_mm_per_yr','Trend_res_CI95_mm_per_yr', ...
        'Trend_obs_mm_per_yr','Trend_obs_CI95_mm_per_yr', ...
        'R','p_value'});

disp(StatsTable)

% Optional CSV export
%writetable(StatsTable, 'Table_Stats_Residual_vs_DSSL_smoothed_95CI_20251209.csv');

function label_arrow(lonText, latText, lonPt, latPt, str, txtColor, fs, fn, lw, hAlign, vAlign, textLonOffset)
% label_arrow: place text at lon/lat and draw a black arrow to a target point.
% hAlign: 'left'|'center'|'right'
% vAlign: 'top'|'middle'|'bottom'  (MATLAB uses 'top'|'middle'|'bottom')
% textLonOffset: small offset (deg) to start arrow away from text

    if nargin < 13 || isempty(textLonOffset)
        textLonOffset = 0.8; % default (deg)
    end

    % ---- text ----
    m_text(lonText, latText, str, ...
        'FontName',fn,'FontSize',fs,'FontWeight','normal', ...
        'Color',txtColor, ...
        'HorizontalAlignment',hAlign, ...
        'VerticalAlignment',vAlign);

    % ---- arrow ----
    dx = lonPt - lonText;
    dy = latPt - latText;

    % start arrow slightly away from the text (to avoid crossing letters)
    lon0 = lonText + textLonOffset;
    lat0 = latText;

    m_quiver(lon0, lat0, dx - textLonOffset, dy, 0, ...
        'Color','k','LineWidth',lw,'MaxHeadSize',0.4);
end
