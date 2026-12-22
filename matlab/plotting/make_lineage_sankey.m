function make_lineage_sankey(nRep)
% With no argument, redraw the archived paths. Supply a replicate count to regenerate them.
cfg=extended_analysis_config();
outDir=fullfile(cfg.figureDir,'manuscript');
if ~exist(outDir,'dir'), mkdir(outDir); end
base=fullfile(outDir,'S4_fig');
folder=fullfile(cfg.resultDir,'ancestry');
if ~exist(folder,'dir'), mkdir(folder); end
pathBase=fullfile(folder,'S4_fig');
if nargin==0
    load([pathBase '_paths.mat'],'allM','allL','sampleTimes');
else
validateattributes(nRep, {'numeric'}, {'scalar','integer','positive'});

% Sample ancestral states every five cultural update rounds.
% Include the final round even if nGenerations is not divisible by 5.
sampleTimes = unique([0:5:cfg.nGenerations, cfg.nGenerations]);
nAgents = cfg.nAgents;
tasks = {'smooth', 'strict_sequence'};
allM = cell(2,1); allL = cell(2,1);
rows = cell(2*nRep,1);

for taskIndex = 1:2
    M = zeros(nAgents*nRep,numel(sampleTimes));
    L = zeros(nAgents*nRep,numel(sampleTimes));
    for r = 1:nRep
        seed = cfg.baseSeed + 5000000 + r;
        params = struct( ...
            'taskType', tasks{taskIndex}, ...
            'mu', cfg.representativeMu, ...
            'phi', cfg.representativePhi, ...
            'tau', cfg.tauLevels(end), ...
            'socialEnabled', true, ...
            'returnLineages', true);
        sim = simulate_extended_model(cfg, params, seed);
        if ~isfield(sim, 'lineageStore') || ~isfield(sim, 'finalVariantIDs')
            error('Model did not return the requested ancestry records.');
        end
        [m, prefix] = traceFinalAncestors(sim.lineageStore, ...
            sim.finalVariantIDs, sampleTimes, cfg.targetSeq);
        inds = (r-1)*nAgents + (1:nAgents);
        M(inds,:) = m;
        L(inds,:) = prefix;
        rows{(taskIndex-1)*nRep+r} = [ ...
            repmat(taskIndex,nAgents,1), ...
            repmat(seed,nAgents,1), (1:nAgents)', m, prefix];
    end
    allM{taskIndex} = M;
    allL{taskIndex} = L;
    fprintf('%s: structural mean %.3f; prefix mean %.3f\n', ...
        tasks{taskIndex}, mean(M(:,end))/cfg.seqLength, ...
        mean(L(:,end))/cfg.seqLength);
end

save([pathBase '_paths.mat'],'allM','allL','sampleTimes','tasks','nRep');

fid=fopen([pathBase '_paths.csv'],'w');
assert(fid>=0,'Cannot open CSV output.');
fprintf(fid,'taskIndex,seed,finalAgent');
for t=sampleTimes, fprintf(fid,',m_t%d',t); end
for t=sampleTimes, fprintf(fid,',prefix_t%d',t); end
fprintf(fid,'\n');
fclose(fid);
dl = vertcat(rows{:});
dlwriteCSV([pathBase '_paths.csv'], dl);

end
% Publication-style Sankey figure. Explanation belongs in the caption.
STYLE = publicationStyle();
fig = figure('Color','white', 'Units','pixels', ...
    'Position',[80 80 800 800], 'Renderer','painters');

% Compact colour key shared by all three panels.
% A and B use the number correct anywhere in the sequence;
% C uses the length of the correct initial prefix.
legendColors = sankeyPalette();
legendLabels = {'0-1','2-3','4-5','6-7','8-10'};
annotation(fig,'textbox',[.18 .937 .70 .020], ...
    'String','Correct components (A, B) / correct initial prefix (C)', ...
    'EdgeColor','none', 'FontName',STYLE.FontName, ...
    'FontSize',STYLE.LabelFontSize, 'Color',[0 0 0]);

legendX = [.20 .34 .48 .62 .76];

for b = 1:size(legendColors,1)
    annotation(fig,'rectangle',[legendX(b) .910 .027 .015], ...
        'FaceColor',legendColors(b,:), 'EdgeColor',[.65 .65 .65], ...
        'LineWidth',0.35);
    annotation(fig,'textbox',[legendX(b)+.034 .906 .083 .023], ...
        'String',legendLabels{b}, 'EdgeColor','none', ...
        'FontName',STYLE.FontName, ...
        'FontSize',STYLE.LegendFontSize, ...
        'Color',[0 0 0]);
end

% Same panel-label styling as make_baseline_figures/make_extended_figures.
% Keep panel descriptors short; definitions and flow weighting go in caption.
ax1 = axes('Parent',fig,'Position',[.12 .662 .82 .229]);
drawFlow(ax1,allM{1},sampleTimes, ...
    'Smooth task: correct components',cfg.seqLength,STYLE);
addPanelLabel(ax1,'A',STYLE);

ax2 = axes('Parent',fig,'Position',[.12 .359 .82 .229]);
drawFlow(ax2,allM{2},sampleTimes, ...
    'Strict sequence: correct components',cfg.seqLength,STYLE);
addPanelLabel(ax2,'B',STYLE);

ax3 = axes('Parent',fig,'Position',[.12 .056 .82 .229]);
drawFlow(ax3,allL{2},sampleTimes, ...
    'Strict sequence: correct initial prefix',cfg.seqLength,STYLE);
addPanelLabel(ax3,'C',STYLE);

text(ax3,.5,-.05,'Cultural generation', ...
    'Units','normalized', ...
    'HorizontalAlignment','center', ...
    'FontName',STYLE.FontName, ...
    'FontSize',STYLE.LabelFontSize, ...
    'Color',[0 0 0], ...
    'Clipping','off');


% Preserve the editable MATLAB figure as a source for re-export.
savefig(fig,[base '.fig']);

% PLOS figure files: vector EPS, 300 dpi PNG, and 600 dpi TIFF.
try
    exportgraphics(fig,[base '.pdf'],'ContentType','vector');
catch
    print(fig,[base '.pdf'],'-dpdf','-painters','-bestfit');
end
% Raster export uses the PRINT backend first because
% some Windows/MATLAB installations fail with exportgraphics PNG library errors.
exportSankeyEPS(fig,[base '.eps']);
exportSankeyRaster(fig,[base '.png'],'-dpng',300);
exportSankeyRaster(fig,[base '.tif'],'-dtiff',600);
% close(fig);
fprintf('Sankey figure written under %s\n',base);
end

function exportSankeyEPS(fig, outputFile)
% Prefer vector EPS, retaining existing EPS export conventions.
try
    exportgraphics(fig,outputFile,'ContentType','vector', ...
        'BackgroundColor','white');
catch primaryError
    warning('Sankey:EPSExport', ...
        'EPS exportgraphics failed (%s); trying print.',primaryError.message);
    print(fig,outputFile,'-depsc2','-painters');
end
fprintf('Wrote EPS: %s\n',outputFile);
end

function exportSankeyRaster(fig, outputFile, device, dpi)
% Export via PRINT first, avoiding the exportgraphics PNG-library issue.
% Write to a temporary file in the same folder and then rename. This helps
% distinguish raster rendering errors from a locked existing output file.
[folder,stem,ext] = fileparts(outputFile);
tmpBase = tempname(folder);
tmpFile = [tmpBase ext];
try
    print(fig,tmpFile,device,sprintf('-r%d',dpi));
catch primaryError
    if exist(tmpFile,'file'), delete(tmpFile); end
    warning('Sankey:RasterExport', ...
        'PRINT failed for %s (%s); trying exportgraphics.', ...
        ext,primaryError.message);
    try
        exportgraphics(fig,tmpFile,'Resolution',dpi, ...
            'BackgroundColor','white');
    catch fallbackError
        error('Sankey:RasterFailed', ...
            ['Cannot write %s via PRINT or exportgraphics.\n' ...
             'PRINT: %s\nexportgraphics: %s'], ...
            outputFile,primaryError.message,fallbackError.message);
    end
end

% Replace the expected filename if possible. On Windows the old output
% might be locked by an image viewer. Preserve the new file in that case.
[ok,msg] = movefile(tmpFile,outputFile,'f');
if ~ok
    alternative = fullfile(folder,[stem '_new' ext]);
    [ok2,msg2] = movefile(tmpFile,alternative,'f');
    if ~ok2
        error('Sankey:RasterMoveFailed', ...
            'Cannot install raster file: %s; alternate: %s',msg,msg2);
    end
    warning('Sankey:OutputLocked', ...
        ['Could not replace %s (%s). New raster saved as %s. ' ...
         'Close any image viewers using the old file.'], ...
        outputFile,msg,alternative);
    fprintf('Wrote raster: %s\n',alternative);
else
    fprintf('Wrote raster: %s\n',outputFile);
end
end

function [M,L] = traceFinalAncestors(store, ids, sampleTimes, targetSeq)
D = numel(targetSeq);
n = numel(ids); K = numel(sampleTimes);
M = zeros(n,K); L = zeros(n,K);
for i=1:n
    chain = zeros(0,1);
    v = ids(i);
    while v > 0
        chain(end+1,1) = v; %#ok<AGROW>
        v = store.parentID(v);
    end
    chain = flipud(chain);
    gen = store.gen(chain);
    for k=1:K
        anc = chain(find(gen <= sampleTimes(k), 1, 'last'));
        correct = (store.seq(anc,:) == targetSeq);
        M(i,k) = sum(correct);
        firstWrong = find(~correct, 1, 'first');
        if isempty(firstWrong), L(i,k)=D; else, L(i,k)=firstWrong-1; end
    end
end
end

function drawFlow(ax, vals, times, heading, D, STYLE)
axes(ax); cla(ax); hold(ax,'on'); %#ok<LAXES>
% The ribbon colour is assigned by its SOURCE category (b), not
% its destination category (j). See legend above the three panels.
colors = sankeyPalette();
B = size(colors,1); bins = min(floor(vals/2)+1,B);
[N,K] = size(vals);
counts = zeros(K,B);
for k=1:K
    for b=1:B, counts(k,b)=sum(bins(:,k)==b); end
end
% Narrower bars preserve ribbon visibility with 17 sampled generations.
xs = linspace(.06,.94,K); bw=.010;
barUnit=.72/N; gap=.015; base=.12;
ybottom=zeros(K,B);
for k=1:K
    y=base;
    for b=1:B
        ybottom(k,b)=y;
        y=y+counts(k,b)*barUnit+gap;
    end
end
for k=1:(K-1)
    flows=zeros(B,B);
    for b=1:B
        for j=1:B
            flows(b,j)=sum(bins(:,k)==b & bins(:,k+1)==j);
        end
    end
    usedLeft=zeros(1,B); usedRight=zeros(1,B);
    for b=1:B
        for j=1:B
            nFlow=flows(b,j);
            if nFlow==0,continue;end
            ht=nFlow*barUnit;
            yA=ybottom(k,b)+usedLeft(b);
            yB=ybottom(k+1,j)+usedRight(j);
            u=linspace(0,1,60);
            smooth=u.^2.*(3-2*u);
            x0=xs(k)+bw/2; x1=xs(k+1)-bw/2;
            xx=x0+(x1-x0)*u;
            low=yA+(yB-yA)*smooth;
            patch(ax, [xx fliplr(xx)], ...
                [low fliplr(low+ht)], colors(b,:), ...
                'EdgeColor',[1 1 1], 'LineWidth',0.35, ...
                'FaceAlpha',1.0);
            usedLeft(b)=usedLeft(b)+ht;
            usedRight(j)=usedRight(j)+ht;
        end
    end
end
for k=1:K
    for b=1:B
        ht=counts(k,b)*barUnit;
        if ht==0, continue; end
        rectangle(ax,'Position',[xs(k)-bw/2 ybottom(k,b) bw ht], ...
            'FaceColor',colors(b,:), 'EdgeColor',[1 1 1], ...
            'LineWidth',0.55);
    end
    if mod(times(k),10)==0 || k==K
        text(ax,xs(k),.04,num2str(times(k)), ...
            'HorizontalAlignment','center', ...
            'FontName',STYLE.FontName, ...
            'FontSize',STYLE.TickFontSize, ...
            'Color',[0 0 0]);
    end
end
text(ax,.06,1.015,heading, ...
    'FontName',STYLE.FontName,'FontWeight','normal', ...
    'FontSize',STYLE.LabelFontSize, ...
    'Color',[0 0 0],'VerticalAlignment','top');
text(ax,.955,1.01,sprintf('final mean = %.2f',mean(vals(:,end))/D), ...
    'HorizontalAlignment','right','VerticalAlignment','top', ...
    'FontName',STYLE.FontName,'FontSize',STYLE.TickFontSize, ...
    'Color',[0 0 0]);
set(ax,'XLim',[0 1],'YLim',[0 1.05],'Visible','off');
hold(ax,'off');
end

function STYLE = publicationStyle()
% Match the typography and A/B/C placement of the existing main figures.
STYLE.FontName = 'Times New Roman';
STYLE.TickFontSize = 9;
STYLE.LabelFontSize = 10;
STYLE.LegendFontSize = 9;
STYLE.SuperTitleFontSize = 11.5;
end

function addPanelLabel(ax, labelText, STYLE)
% Same helper geometry and type styling as the other plotting functions.
text(ax,.025,0.935,labelText, ...
    'Units','normalized', ...
    'FontName',STYLE.FontName, ...
    'FontSize',STYLE.SuperTitleFontSize, ...
    'FontWeight','bold', ...
    'HorizontalAlignment','left', ...
    'VerticalAlignment','top', ...
    'Interpreter','none', ...
    'Clipping','off');
end

function colors = sankeyPalette()
% Bin ranges: 0-1, 2-3, 4-5, 6-7 and 8-10 correct components.
% Same palette for the figure legend, vertical bars and ribbons.
colors = [ .76 .84 .89; .50 .72 .82; .28 .56 .72; ...
           .10 .37 .59; .03 .20 .39 ];
end

function dlwriteCSV(path,M)
% Append numeric rows to the CSV after the fixed header.
fid=fopen(path,'a');
assert(fid>=0,'Cannot append CSV output.');
fmt=[repmat('%.0f,',1,size(M,2)-1) '%.0f\n'];
fprintf(fid,fmt,M.');
fclose(fid);
end
