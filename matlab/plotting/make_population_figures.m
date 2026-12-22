function make_population_figures(mode)
%MAKE_POPULATION_FIGURES Regenerate Figs. 5-6 and S5-S7 from saved results.
% make_population_figures('supplement') generates S5-S7 only.
% make_population_figures('main') generates Figs. 5 and 6 only.
% S5 columns are smooth, opaque and strict sequence, in that order.
% The first row uses tau = 0 and the second uses tau = 0.6.
% Run setup_project from the repository root before calling this function.
% Requires core MATLAB only. Outputs go to figures/manuscript.

if nargin == 0
    mode = 'all';
end
mode = validatestring(mode,{'all','main','supplement'});
rootDir = repository_root();
discoveryDir = fullfile(rootDir,'results','discovery');
ancestryDir = fullfile(rootDir,'results','ancestry');
outputDir = fullfile(rootDir,'figures','manuscript');
if ~isfolder(outputDir)
    mkdir(outputDir);
end

style = culture_figure_style();
ancestryRuns = readtable(fullfile(ancestryDir,'replicates.csv'));
if ~strcmp(mode,'supplement')
    curves = readtable(fullfile(discoveryDir,'curves.csv'));
    targetRuns = readtable(fullfile(discoveryDir,'target_replicates.csv'));
    origins = readtable(fullfile(ancestryDir,'origins.csv'));
    plotDiscovery(curves,targetRuns,outputDir,style);
    plotAncestry(ancestryRuns,origins,outputDir,style);
end
if ~strcmp(mode,'main')
    plotPopulationSize(ancestryRuns,outputDir,style);
    endpoint = ancestryRuns(ancestryRuns.N == 30 & ancestryRuns.T == 80,:);
    plotLineages(endpoint,outputDir,style);
    plotControls(endpoint,outputDir,style);
end
fprintf('Figures written to %s\n',outputDir);
end

function plotDiscovery(curves,runs,outputDir,S)
fig = makeFigure('Fig. 5');
closeFigure = onCleanup(@() close(fig)); %#ok<NASGU>
ax = makePanels(fig,S);
taskNames = {'smooth','opaque','strict_sequence'};
taskLabels = {'Smooth','Opaque','Strict sequence'};
curves = curves(curves.N == 30 & curves.tau == 0,:);
runs = runs(runs.N == 30 & runs.tau == 0,:);
handles = gobjects(1,numel(taskNames));
for j = 1:numel(taskNames)
    c = S.Colors(j,:);
    trace = sortrows(curves(strcmp(curves.task,taskNames{j}),:),'round');
    taskRuns = runs(strcmp(runs.task,taskNames{j}),:);
    handles(j) = plot(ax(1),trace.round,100*trace.everFound, ...
        'Color',c,'LineStyle',S.Lines{j},'LineWidth',S.LineWidth);
    plot(ax(2),trace.round,100*trace.fraction,'Color',c,'LineStyle',S.Lines{j},'LineWidth',S.LineWidth);
    addEstimate(ax(3),j,100*taskRuns.postHalf50,c,S);
    addEstimate(ax(4),j,100*taskRuns.exitRate50,c,S);
end

for panel = 1:2
    set(ax(panel),'XLim',[0 500],'XTick',0:100:500,'YLim',[0 104],'YTick',0:20:100);
    xlabel(ax(panel),'Update round','FontSize',S.LabelFontSize);
end
for panel = 3:4
    set(ax(panel),'XLim',[0.65 3.35],'XTick',1:3,'XTickLabel',taskLabels, ...
        'XTickLabelRotation',25);
end
set(ax(3),'YLim',[0 105],'YTick',0:20:100);
set(ax(4),'YLim',[0 10],'YTick',0:2:10);
setYLabels(ax,{'Populations (%)','Holders (%)','Mean prevalence (%)', ...
    'Departures per round (%)'},S);
lgd = legend(ax(1),handles,taskLabels,'Location','southeast', ...
    'Box','off','FontName',S.FontName,'FontSize',S.LegendFontSize);
lgd.ItemTokenSize = [20 8];
exportFigure(fig,outputDir,'Fig5',S);
end

function plotAncestry(runs,origins,outputDir,S)
fig = makeFigure('Fig. 6');
closeFigure = onCleanup(@() close(fig)); %#ok<NASGU>
ax = makePanels(fig,S);
runs = runs(runs.N == 30 & strcmp(runs.task,'strict_sequence') & ...
    strcmp(runs.rule,'baseline'),:);
origins = origins(origins.N == 30 & strcmp(origins.task,'strict_sequence') & ...
    strcmp(origins.rule,'baseline') & origins.T == 500 & origins.birth <= 80,:);

horizons = [80 250 500];
scaffolding = [0 0.6];
limits = [65 8 10];
tickStep = [10 2 2];
metrics = {'copyFraction','successGivenCopy','slotFraction'};
markers = S.Markers;
lineStyles = S.Lines;
for panel = 1:3
    metric = runs.(metrics{panel});
    for j = 1:numel(scaffolding)
        for k = 1:numel(horizons)
            rows = runs.tau == scaffolding(j) & runs.T == horizons(k);
            x = k + (2*j-3)*0.075;
            addEstimate(ax(panel),x,100*metric(rows), ...
                S.Colors(j,:),S,markers{j});
        end
    end
    set(ax(panel),'XLim',[0.58 3.42],'XTick',1:3, ...
        'XTickLabel',{'80','250','500'},'YLim',[0 limits(panel)], ...
        'YTick',0:tickStep(panel):limits(panel));
    xlabel(ax(panel),'Observation round','FontSize',S.LabelFontSize);
end

legendHandles = gobjects(1,numel(scaffolding));
for j = 1:numel(scaffolding)
    selected = origins(origins.tau == scaffolding(j),:);
    eventRound = selected.birth + selected.priorCopyDelay;
    eventRound = eventRound(isfinite(eventRound));
    assert(all(eventRound == fix(eventRound) & eventRound >= 0 & eventRound <= 500), ...
        'An ancestry event falls outside rounds 0 to 500.');
    counts = accumarray(eventRound+1,ones(size(eventRound)),[501 1]);
    stairs(ax(4),0:500,cumsum(counts),'Color',S.Colors(j,:), ...
        'LineStyle',lineStyles{j},'LineWidth',S.LineWidth);
    % The shared key identifies markers in A-C and line styles in D.
    legendHandles(j) = plot(ax(4),NaN,NaN,'Color',S.Colors(j,:), ...
        'LineStyle',lineStyles{j},'LineWidth',S.LineWidth, ...
        'Marker',markers{j},'MarkerSize',S.MarkerSize, ...
        'MarkerFaceColor',markerFill(markers{j},S.Colors(j,:)));
end
set(ax(4),'XLim',[0 500],'XTick',[0 80 250 500],'YLim',[0 57],'YTick',0:10:50);
xlabel(ax(4),'Update round','FontSize',S.LabelFontSize);
setYLabels(ax,{'New silent actions (%)','Copied silent actions (%)', ...
    'Prefix gains (%)','Cumulative count'},S);
sharedLegend(ax(4),legendHandles,{'No scaffolding','Scaffolding'},S);
exportFigure(fig,outputDir,'Fig6',S);
end

function plotPopulationSize(runs,outputDir,S)
fig = makeFigure('S5 Fig.');
closeFigure = onCleanup(@() close(fig)); %#ok<NASGU>
set(fig,'Position',[60 60 1020 600]);
ax = makePanels(fig,S,3);
tasks = {'smooth','opaque','strict_sequence'};
scaffold = [0 0.6];
sizes = [10 30 100];
rounds = [80 250 500];
markers = S.Markers;
handles = gobjects(1,3);
for row = 1:2
    for col = 1:3
        panel = ax(3*(row-1)+col);
        selected = strcmp(runs.rule,'baseline') & strcmp(runs.task,tasks{col}) ...
            & runs.tau == scaffold(row);
        for j = 1:3
            estimates = zeros(1,3);
            intervals = zeros(1,3);
            for k = 1:3
                use = selected & runs.N == sizes(j) & runs.T == rounds(k);
                [estimates(k),intervals(k)] = meanInterval(runs.accuracy(use));
            end
            handles(j) = errorbar(panel,rounds,estimates,intervals, ...
                'LineWidth',S.LineWidth,'Color',S.Colors(j,:), ...
                'Marker',markers{j},'LineStyle',S.Lines{j}, ...
                'MarkerSize',S.MarkerSize,'CapSize',0);
        end
        set(panel,'XTick',rounds,'XLim',[40 540],'YLim',[0 1.06],'YTick',0:0.2:1);
        if col == 1
            ylabel(panel,'Component accuracy','FontSize',S.LabelFontSize);
        end
        if row == 2
            xlabel(panel,'Update round','FontSize',S.LabelFontSize);
        end
    end
end
sharedLegend(ax(end),handles,{'10 agents','30 agents','100 agents'},S);
exportFigure(fig,outputDir,'S5_fig',S);
end

function plotLineages(runs,outputDir,S)
fig = makeFigure('S6 Fig.');
closeFigure = onCleanup(@() close(fig)); %#ok<NASGU>
ax = makePanels(fig,S);
runs = runs(strcmp(runs.task,'strict_sequence') & strcmp(runs.rule,'baseline'),:);
groups = {'all','uniqueSeq','bestQ','bestM'};
metrics = {'structural','functional','record','social'};
for j = 1:4
    fields = strcat([groups{j} '_'],metrics);
    handles = pairedEstimates(ax(j),runs{:,fields},runs.tau,S);
    set(ax(j),'XTickLabel',{'Structural','Functional','Record','Social'}, ...
        'XTickLabelRotation',30,'YLim',[0 4],'YTick',0:1:4);
    ylabel(ax(j),'Mean count per lineage','FontSize',S.LabelFontSize);
end
sharedLegend(ax(4),handles,{'No scaffolding','Scaffolding'},S);
exportFigure(fig,outputDir,'S6_fig',S);
end

function plotControls(runs,outputDir,S)
fig = makeFigure('S7 Fig.');
closeFigure = onCleanup(@() close(fig)); %#ok<NASGU>
ax = makePanels(fig,S);
tasks = {'smooth','quadratic','prefix','strict_sequence'};
metrics = {'accuracy','prefix','target'};
baseline = runs(strcmp(runs.rule,'baseline'),:);
for j = 1:3
    values = baseline.(metrics{j});
    plotGroups(ax(j),values,baseline.tau,baseline.task,tasks,S);
    set(ax(j),'XTickLabel',{'All linear','All squared','Prefix linear','Prefix squared'}, ...
        'XTickLabelRotation',30,'YLim',[0 1.05],'YTick',0:0.2:1);
end
controls = runs(strcmp(runs.task,'strict_sequence'),:);
handles = plotGroups(ax(4),controls.accuracy,controls.tau,controls.rule, ...
    {'strict','limit','greedy'},S);
set(ax(4),'XTickLabel',{'0','0.5','1'},'YLim',[0.55 1.02],'YTick',0.6:0.1:1);
xlabel(ax(4),'Probability of accepting a tie','FontSize',S.LabelFontSize);
setYLabels(ax,{'Component accuracy','Correct prefix fraction', ...
    'Exact solution fraction','Component accuracy'},S);
sharedLegend(ax(4),handles,{'No scaffolding','Scaffolding'},S);
exportFigure(fig,outputDir,'S7_fig',S);
end

function handles = plotGroups(ax,values,tau,group,order,S)
% Keep the observations for each category in its own column.
matrix = nan(numel(values),numel(order));
for k = 1:numel(order)
    rows = strcmp(group,order{k});
    matrix(rows,k) = values(rows);
end
handles = pairedEstimates(ax,matrix,tau,S);
end

function handles = pairedEstimates(ax,values,tau,S)
scaffold = [0 0.6];
markers = S.Markers;
handles = gobjects(1,2);
n = size(values,2);
for j = 1:2
    for k = 1:n
        x = k + (2*j-3)*0.075;
        handles(j) = addEstimate(ax,x,values(tau == scaffold(j),k), ...
            S.Colors(j,:),S,markers{j});
    end
end
set(ax,'XTick',1:n,'XLim',[0.58 n+0.42]);
end

function sharedLegend(ax,handles,labels,S)
lgd = legend(ax,handles,labels, ...
    'Orientation','horizontal','Box','off','FontName',S.FontName, ...
    'FontSize',S.LegendFontSize);
lgd.ItemTokenSize = [24 8];
drawnow;
lgd.Units = 'normalized';
legendPosition = lgd.Position;
legendPosition(1:2) = [(1-legendPosition(3))/2 0.022];
lgd.Position = legendPosition;
end

function fill = markerFill(marker,color)
if strcmp(marker,'s')
    fill = [1 1 1];
else
    fill = color;
end
end

function h = addEstimate(ax,x,values,color,S,marker)
if nargin < 6
    marker = 'o';
end
[estimate,halfWidth] = meanInterval(values);
h = errorbar(ax,x,estimate,halfWidth,'LineStyle','none','Color',color, ...
    'Marker',marker,'MarkerFaceColor',markerFill(marker,color),'MarkerSize',S.MarkerSize, ...
    'LineWidth',S.ErrorWidth,'CapSize',0);
end

function [estimate,halfWidth] = meanInterval(values)
values = values(isfinite(values));
assert(~isempty(values),'A plotted group has no eligible simulation replicates.');
estimate = mean(values);
halfWidth = 1.96*std(values)/sqrt(numel(values));
end

function fig = makeFigure(name)
fig = figure('Name',name,'Color','w','Position',[60 60 750 600], ...
    'Renderer','painters','InvertHardcopy','off');
end

function ax = makePanels(fig,S,nColumns)
if nargin < 3
    nColumns = 2;
end
if nColumns == 3
    left = [0.062 0.380 0.698];
    width = 0.265;
else
    left = [0.090 0.555];
    width = 0.355;
end
bottom = [0.600 0.165];
ax = gobjects(1,2*nColumns);
for j = 1:numel(ax)
    col = mod(j-1,nColumns)+1;
    row = ceil(j/nColumns);
    ax(j) = axes('Parent',fig,'Position',[left(col) bottom(row) width 0.345]);
    hold(ax(j),'on');
    set(ax(j),'FontName',S.FontName,'FontSize',S.TickFontSize, ...
        'LineWidth',S.AxesLineWidth,'TickDir','out','TickLength',S.TickLength, ...
        'Box','off','Layer','top','XMinorTick','off','YMinorTick','off');
    grid(ax(j),'off');
    axis(ax(j),'square');
    text(ax(j),-0.18,1.10,char('A'+j-1),'Units','normalized', ...
        'FontName',S.FontName,'FontSize',S.PanelFontSize,'FontWeight','bold', ...
        'HorizontalAlignment','left','VerticalAlignment','top', ...
        'Interpreter','none','Clipping','off');
end
end

function setYLabels(ax,labels,S)
for j = 1:numel(ax)
    ylabel(ax(j),labels{j},'FontSize',S.LabelFontSize);
end
end


function exportFigure(fig,outputDir,stem,S)
drawnow;
base = fullfile(outputDir,stem);
savefig(fig,[base '.fig']);
try
    exportgraphics(fig,[base '.pdf'],'ContentType','vector','BackgroundColor','white');
    exportgraphics(fig,[base '.png'],'Resolution',S.Resolution,'BackgroundColor','white');
    exportgraphics(fig,[base '.tif'],'Resolution',S.Resolution,'BackgroundColor','white');
catch ME
    warning('make_population_figures:ExportFallback', ...
        'Using print for PDF, PNG and TIFF export: %s',ME.message);
    set(fig,'PaperPositionMode','auto');
    resolution = sprintf('-r%d',S.Resolution);
    print(fig,[base '.pdf'],'-dpdf','-painters','-bestfit');
    print(fig,[base '.png'],'-dpng',resolution);
    print(fig,[base '.tif'],'-dtiff',resolution);
end
print(fig,[base '.eps'],'-depsc','-painters');
end
