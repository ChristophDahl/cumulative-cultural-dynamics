function make_lineage_sankey(nRep)
% S4 uses stacked bars. The historical function name keeps existing calls working.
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
% Keep the existing entry point so both repository runners use this figure.
S = culture_figure_style();
fig = figure('Color','w','Units','pixels','Position',[80 60 710 740], ...
    'Renderer','painters','InvertHardcopy','off');
cleanup = onCleanup(@() close(fig)); %#ok<NASGU>
paths = {allM{1}, allM{2}, allL{2}};
bottom = [0.685 0.395 0.105];
edges = [0 2 4 6 8 11];
times = double(sampleTimes(:));
for panel = 1:3
    values = double(paths{panel});
    assert(size(values,2)==numel(times) && size(values,1)>0, ...
        'Invalid dimensions in saved lineage paths.');
    assert(all(isfinite(values(:)) & values(:)>=0 & values(:)<=10 & ...
        values(:)==floor(values(:))), 'Expected integer scores from 0 to 10.');
    % Each row represents one final agent, including shared ancestors.
    shares = zeros(numel(times),5);
    for k = 1:numel(times)
        counts = histcounts(values(:,k),edges);
        shares(k,:) = 100*fliplr(counts)/size(values,1);
    end
    assert(all(abs(sum(shares,2)-100)<1e-9),'Incomplete lineage distribution.');
    ax = axes('Parent',fig,'Position',[0.133 bottom(panel) 0.83 0.223]);
    bars = bar(ax,times,shares,0.84,'stacked','EdgeColor','none');
    for b = 1:5
        bars(b).FaceColor = S.Levels(6-b,:);
    end
    dx = min(diff(times));
    set(ax,'XLim',[times(1)-dx/2 times(end)+dx/2],'XTick',times(1:2:end), ...
        'YLim',[0 100],'YTick',0:25:100,'FontName',S.FontName, ...
        'FontSize',S.TickFontSize,'LineWidth',S.AxesLineWidth,'Box','off', ...
        'TickDir','out','TickLength',[0.006 0.006],'Layer','top');
    grid(ax,'off');
    ylabel(ax,'Final agents (%)','FontSize',S.LabelFontSize);
    text(ax,-0.115,1.05,char('A'+panel-1),'Units','normalized', ...
        'FontName',S.FontName,'FontWeight','bold','FontSize',S.PanelFontSize, ...
        'HorizontalAlignment','left','VerticalAlignment','top','Clipping','off');
    if panel == 1
        key = legend(ax,bars(end:-1:1),{'0-1','2-3','4-5','6-7','8-10'}, ...
            'Orientation','horizontal','Box','off','Interpreter','none', ...
            'FontName',S.FontName,'FontSize',S.LegendFontSize);
        key.ItemTokenSize = [13 8];
        drawnow;
        key.Units = 'normalized';
        pos = key.Position;
        pos(1:2) = [0.548-pos(3)/2 0.942];
        key.Position = pos;
    elseif panel == 3
        xlabel(ax,'Cultural generation','FontSize',S.LabelFontSize);
    end
end
drawnow;
savefig(fig,[base '.fig']);
try
    exportgraphics(fig,[base '.pdf'],'ContentType','vector','BackgroundColor','white');
catch
    print(fig,[base '.pdf'],'-dpdf','-painters','-bestfit');
end
exportSankeyEPS(fig,[base '.eps']);
exportSankeyRaster(fig,[base '.png'],'-dpng',600);
exportSankeyRaster(fig,[base '.tif'],'-dtiff',600);
fprintf('S4 stacked bars written to %s\n',outDir);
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

function dlwriteCSV(path,M)
% Append numeric rows to the CSV after the fixed header.
fid=fopen(path,'a');
assert(fid>=0,'Cannot append CSV output.');
fmt=[repmat('%.0f,',1,size(M,2)-1) '%.0f\n'];
fprintf(fid,fmt,M.');
fclose(fid);
end
