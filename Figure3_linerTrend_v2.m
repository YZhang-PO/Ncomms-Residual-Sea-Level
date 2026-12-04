%% Figure 3 — plotting script (NO functions; keep subplot style)
clc; clear; close all

%% ===== USER =====
pngName = 'Figure3_LinearTrend_GS1200_v2.png';
matName = 'Figure3_LinearTrend_GS1200_v1_3.mat';   % saved loads

%% ===== Load ready-to-plot variables =====
S = load(matName);

lon_grid   = S.lon_grid;   lat_grid = S.lat_grid;
xx         = S.xx;         yy       = S.yy;
caxisLim   = S.caxisLim;
fontsize   = S.fontsize;
STA        = S.STA;

T1 = S.UniformGrid1x1_Altimetry_GS1200km_05_22_Trend;  ID1 = S.IDnansig01; % SLA
T2 = S.UniformGrid1x1_Argo_Ens_05_22_Trend;            ID2 = S.IDnansig02; % SSLA
T3 = S.UniformGrid1x1_AltimArgo_Ens_05_22_Trend;       ID3 = S.IDnansig04; % SLA-SSLA
T4 = S.UniformGrid1x1_GRACE_05_22_Trend;               ID4 = S.IDnansig03; % MASSa

%% ===== Colormap (keep your minor change) =====
mycolormap = customcolormap(linspace(0,1,11), ...
    {'#860454','#c51b7c','#dc75ab','#f0b7da','#ffdeef', ...
     '#f8f7f7','#e5f4d9','#b9e084','#7fbc42','#4d921e','#276418'});
%%
% indian=[0.2 0.6 0.4]; so=[0.3 0.7 1]; pacific=[0.2 0.5 0.8]; alantic=[1 0.6 0.1];
level = 256; n = ceil(level/2);
cmap2 = [linspace(1, 1, n); linspace(1, 0, n); linspace(1, 0, n)]';
cmap1 = [linspace(0, 1, n); linspace(0, 1, n); linspace(1, 1, n)]';
cmap = [cmap1; cmap2(2:end, :)];
mycolormap = cmap;
%% ===== Style knobs (Dr. Liang) =====
labelFS    = 18;
subLabelFS = 16;

% Nonsignificant dots
nsSize = 0.10;   % was 0.05

% Stations: easier to see + optional face alpha using scatter (see below)
triMS = 9;  triLW = 1.2;  triEdge = 'k';  triFace = 'none';  triFaceAlpha = 0.350;
diaMS = 9;  diaLW = 1.2;  diaEdge = 'k';  diaFace = 'none';  diaFaceAlpha = 0.350;
veeMS = 9;  veeLW = 1.2;  veeEdge = 'k';  veeFace = 'none';  veeFaceAlpha = 0.350;

%% ===== Figure =====
figure('Units','inches','Position',[1,0,12,10],'Color','w');

%% ---------- (a) SLA ----------
subp11 = subplot(2,2,1);
m_proj('lambert','lon',[260 360],'lat',[0 70]); hold on
m_pcolor(xx,yy,T1); shading flat
m_scatter(xx(ID1(1:3:end)),yy(ID1(1:3:end)),nsSize,'k.')
m_coast('patch',[.7 .7 .7],'edgecolor','none');
m_grid('tickdir','off','linewi',2,'fontsize',fontsize,'fontweight','bold','xticks',[]);
colormap(mycolormap); caxis([-caxisLim caxisLim]);

% Panel label at TOP-LEFT (like Nature)
text(0.01,1.09,'a','Units','normalized','FontWeight','bold','FontSize',18, ...
    'HorizontalAlignment','left','VerticalAlignment','top');

% Title (panel)
title('Total Sea Level Trend','FontWeight','normal', 'FontSize',subLabelFS);

% Stations (m_plot has no face alpha; use scatter with m_ll2xy for alpha)
% BATS (diamond)
[xp,yp] = m_ll2xy(STA.BATS(1),STA.BATS(2));
h = scatter(xp,yp,diaMS^2,'d','MarkerEdgeColor',diaEdge,'MarkerFaceColor',diaFace,'LineWidth',diaLW);
h.MarkerFaceAlpha = diaFaceAlpha;

% MOVE (down-triangle)
[xp,yp] = m_ll2xy(STA.MOVE1(1),STA.MOVE1(2));
h = scatter(xp,yp,veeMS^2,'v','MarkerEdgeColor',veeEdge,'MarkerFaceColor',veeFace,'LineWidth',veeLW);
h.MarkerFaceAlpha = veeFaceAlpha;
[xp,yp] = m_ll2xy(STA.MOVE3(1),STA.MOVE3(2));
h = scatter(xp,yp,veeMS^2,'v','MarkerEdgeColor',veeEdge,'MarkerFaceColor',veeFace,'LineWidth',veeLW);
h.MarkerFaceAlpha = veeFaceAlpha;

% RAPID (up-triangle)
[xp,yp] = m_ll2xy(STA.RAPIDwest(1),STA.RAPIDwest(2));
h = scatter(xp,yp,triMS^2,'^','MarkerEdgeColor',triEdge,'MarkerFaceColor',triFace,'LineWidth',triLW);
h.MarkerFaceAlpha = triFaceAlpha;
[xp,yp] = m_ll2xy(STA.RAPIDeast(1),STA.RAPIDeast(2));
h = scatter(xp,yp,triMS^2,'^','MarkerEdgeColor',triEdge,'MarkerFaceColor',triFace,'LineWidth',triLW);
h.MarkerFaceAlpha = triFaceAlpha;
[xp,yp] = m_ll2xy(STA.RAPIDmarw(1),STA.RAPIDmarw(2));
h = scatter(xp,yp,triMS^2,'^','MarkerEdgeColor',triEdge,'MarkerFaceColor',triFace,'LineWidth',triLW);
h.MarkerFaceAlpha = triFaceAlpha;

%% ---------- (b) SSLA ----------
subp12 = subplot(3,2,2);
m_proj('lambert','lon',[260 360],'lat',[0 70]); hold on
m_pcolor(xx,yy,T2); shading flat
m_scatter(xx(ID2(1:3:end)),yy(ID2(1:3:end)),nsSize,'k.')
m_coast('patch',[.7 .7 .7],'edgecolor','none');
m_grid('tickdir','off','linewi',2,'fontsize',fontsize,'fontweight','bold','xticks',[]);
colormap(mycolormap); caxis([-caxisLim caxisLim]);

text(0.01,1.09,'b','Units','normalized','FontWeight','bold','FontSize',18, ...
    'HorizontalAlignment','left','VerticalAlignment','top');
title('Upper-Ocean Steric Sea Level Trend','FontWeight','normal', 'FontSize',subLabelFS);

% Stations (repeat)
[xp,yp] = m_ll2xy(STA.BATS(1),STA.BATS(2));
h = scatter(xp,yp,diaMS^2,'d','MarkerEdgeColor',diaEdge,'MarkerFaceColor',diaFace,'LineWidth',diaLW); h.MarkerFaceAlpha = diaFaceAlpha;
[xp,yp] = m_ll2xy(STA.MOVE1(1),STA.MOVE1(2));
h = scatter(xp,yp,veeMS^2,'v','MarkerEdgeColor',veeEdge,'MarkerFaceColor',veeFace,'LineWidth',veeLW); h.MarkerFaceAlpha = veeFaceAlpha;
[xp,yp] = m_ll2xy(STA.MOVE3(1),STA.MOVE3(2));
h = scatter(xp,yp,veeMS^2,'v','MarkerEdgeColor',veeEdge,'MarkerFaceColor',veeFace,'LineWidth',veeLW); h.MarkerFaceAlpha = veeFaceAlpha;
[xp,yp] = m_ll2xy(STA.RAPIDwest(1),STA.RAPIDwest(2));
h = scatter(xp,yp,triMS^2,'^','MarkerEdgeColor',triEdge,'MarkerFaceColor',triFace,'LineWidth',triLW); h.MarkerFaceAlpha = triFaceAlpha;
[xp,yp] = m_ll2xy(STA.RAPIDeast(1),STA.RAPIDeast(2));
h = scatter(xp,yp,triMS^2,'^','MarkerEdgeColor',triEdge,'MarkerFaceColor',triFace,'LineWidth',triLW); h.MarkerFaceAlpha = triFaceAlpha;
[xp,yp] = m_ll2xy(STA.RAPIDmarw(1),STA.RAPIDmarw(2));
h = scatter(xp,yp,triMS^2,'^','MarkerEdgeColor',triEdge,'MarkerFaceColor',triFace,'LineWidth',triLW); h.MarkerFaceAlpha = triFaceAlpha;

%% ---------- (c) SLA-SSLA ----------
subp21 = subplot(2,2,3);
m_proj('lambert','lon',[260 360],'lat',[0 70]); hold on
m_pcolor(xx,yy,T3); shading flat
m_scatter(xx(ID3(1:3:end)),yy(ID3(1:3:end)),nsSize,'k.')
m_coast('patch',[.7 .7 .7],'edgecolor','none');
m_grid('tickdir','off','linewi',2,'fontsize',fontsize,'fontweight','bold','xticks',[]);
colormap(mycolormap); caxis([-caxisLim caxisLim]);

text(0.01,1.09,'c','Units','normalized','FontWeight','bold','FontSize',18, ...
    'HorizontalAlignment','left','VerticalAlignment','top');
title('Total minus Upper-Ocean Steirc Sea Level Trend', 'FontWeight','normal','FontSize',subLabelFS);

% Stations (repeat)
[xp,yp] = m_ll2xy(STA.BATS(1),STA.BATS(2));
h = scatter(xp,yp,diaMS^2,'d','MarkerEdgeColor',diaEdge,'MarkerFaceColor',diaFace,'LineWidth',diaLW); h.MarkerFaceAlpha = diaFaceAlpha;
[xp,yp] = m_ll2xy(STA.MOVE1(1),STA.MOVE1(2));
h = scatter(xp,yp,veeMS^2,'v','MarkerEdgeColor',veeEdge,'MarkerFaceColor',veeFace,'LineWidth',veeLW); h.MarkerFaceAlpha = veeFaceAlpha;
[xp,yp] = m_ll2xy(STA.MOVE3(1),STA.MOVE3(2));
h = scatter(xp,yp,veeMS^2,'v','MarkerEdgeColor',veeEdge,'MarkerFaceColor',veeFace,'LineWidth',veeLW); h.MarkerFaceAlpha = veeFaceAlpha;
[xp,yp] = m_ll2xy(STA.RAPIDwest(1),STA.RAPIDwest(2));
h = scatter(xp,yp,triMS^2,'^','MarkerEdgeColor',triEdge,'MarkerFaceColor',triFace,'LineWidth',triLW); h.MarkerFaceAlpha = triFaceAlpha;
[xp,yp] = m_ll2xy(STA.RAPIDeast(1),STA.RAPIDeast(2));
h = scatter(xp,yp,triMS^2,'^','MarkerEdgeColor',triEdge,'MarkerFaceColor',triFace,'LineWidth',triLW); h.MarkerFaceAlpha = triFaceAlpha;
[xp,yp] = m_ll2xy(STA.RAPIDmarw(1),STA.RAPIDmarw(2));
h = scatter(xp,yp,triMS^2,'^','MarkerEdgeColor',triEdge,'MarkerFaceColor',triFace,'LineWidth',triLW); h.MarkerFaceAlpha = triFaceAlpha;

%% ---------- (d) MASSa ----------
subp22 = subplot(2,2,4);
m_proj('lambert','lon',[260 360],'lat',[0 70]); hold on
m_pcolor(xx,yy,T4); shading flat
m_scatter(xx(ID4(1:3:end)),yy(ID4(1:3:end)),nsSize,'k.')
m_coast('patch',[.7 .7 .7],'edgecolor','none');
m_grid('tickdir','off','linewi',2,'fontsize',fontsize,'fontweight','bold','xticks',[]);
colormap(mycolormap); caxis([-caxisLim caxisLim]);

text(0.01,1.09,'d','Units','normalized','FontWeight','bold','FontSize',18, ...
    'HorizontalAlignment','left','VerticalAlignment','top');
title('Mass Component Sea Level Trend', 'FontWeight','normal','FontSize',subLabelFS);

% Stations (repeat)
[xp,yp] = m_ll2xy(STA.BATS(1),STA.BATS(2));
h = scatter(xp,yp,diaMS^2,'d','MarkerEdgeColor',diaEdge,'MarkerFaceColor',diaFace,'LineWidth',diaLW); h.MarkerFaceAlpha = diaFaceAlpha;
[xp,yp] = m_ll2xy(STA.MOVE1(1),STA.MOVE1(2));
h = scatter(xp,yp,veeMS^2,'v','MarkerEdgeColor',veeEdge,'MarkerFaceColor',veeFace,'LineWidth',veeLW); h.MarkerFaceAlpha = veeFaceAlpha;
[xp,yp] = m_ll2xy(STA.MOVE3(1),STA.MOVE3(2));
h = scatter(xp,yp,veeMS^2,'v','MarkerEdgeColor',veeEdge,'MarkerFaceColor',veeFace,'LineWidth',veeLW); h.MarkerFaceAlpha = veeFaceAlpha;
[xp,yp] = m_ll2xy(STA.RAPIDwest(1),STA.RAPIDwest(2));
h = scatter(xp,yp,triMS^2,'^','MarkerEdgeColor',triEdge,'MarkerFaceColor',triFace,'LineWidth',triLW); h.MarkerFaceAlpha = triFaceAlpha;
[xp,yp] = m_ll2xy(STA.RAPIDeast(1),STA.RAPIDeast(2));
h = scatter(xp,yp,triMS^2,'^','MarkerEdgeColor',triEdge,'MarkerFaceColor',triFace,'LineWidth',triLW); h.MarkerFaceAlpha = triFaceAlpha;
[xp,yp] = m_ll2xy(STA.RAPIDmarw(1),STA.RAPIDmarw(2));
h = scatter(xp,yp,triMS^2,'^','MarkerEdgeColor',triEdge,'MarkerFaceColor',triFace,'LineWidth',triLW); h.MarkerFaceAlpha = triFaceAlpha;

%% ===== Global colorbar: shorter + thicker =====
hcb = colorbar('SouthOutside');
set(hcb,'Units','normalized');
hcb.Position = [0.15 0.03 0.70 0.0250];
hcb.FontSize = 16;
hcb.Ticks    = -4:1:4;
hcb.Label.String     = 'Linear trend (mm/year)';
hcb.Label.FontWeight = 'normal';
hcb.Label.Rotation   = 0;
hcb.Label.Units      = 'normalized';
hcb.Label.Position   = [0.5 2.5 0];

%% ===== Match your manual subplot positioning =====
set(subp11,'position',[0.035 0.545 0.46 0.42])
set(subp12,'position',[0.535 0.545 0.46 0.42])
set(subp21,'position',[0.035 0.080 0.46 0.42])
set(subp22,'position',[0.535 0.080 0.46 0.42])

%% ===== Export =====
set(gcf,'Renderer','painters');   % makes markers robust
exportgraphics(gcf,pngName,'Resolution',900);

