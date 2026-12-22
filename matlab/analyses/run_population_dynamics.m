function out=run_population_dynamics(mode)
% RUN_POPULATION_DYNAMICS('smoke'|'pilot'|'full'). Re-enter to resume.
if nargin==0, mode='full'; end
mode=validatestring(mode,{'smoke','pilot','full'});
switch mode
    case 'smoke', R=2;
    case 'pilot', R=5;
    case 'full', R=100;
end
old=rng; cleanup=onCleanup(@() rng(old));
test_population_dynamics();
root=repository_root();
out=fullfile(root,'results','ancestry');
if ~strcmp(mode,'full'), out=fullfile(out,mode); end
counts=zeros(1800,501,'uint8'); departures=counts;
seeds=zeros(1800,1); sizes=seeds; taskID=seeds; scaffold=seeds; ix=0;
names={'smooth','opaque','strict_sequence'};
cache=fullfile(out,'checkpoints');
if ~exist(cache,'dir'), mkdir(cache); end
jobs=population_design(mode);
% Refuse stale partial results if simulation or analysis source changes.
sources={'simulate_extended_model','measure_ancestry','extended_analysis_config','population_design','simulate_population_run'};
stamp=cell(size(sources));
for k=1:numel(sources)
    stamp{k}=fileread(which(sources{k}));
end
meta=fullfile(cache,'design.mat');
if exist(meta,'file')
    prior=load(meta);
    assert(isequal(prior.stamp,stamp) && isequal(prior.jobs,jobs) && prior.R==R,...
        'Design changed. Move the old results folder before restarting.');
else
    save(meta,'stamp','jobs','R','-v7');
end
blocks=cell(numel(jobs),1); events=blocks; started=tic;
for k=1:numel(jobs)
    j=jobs(k);
    fprintf('[%d/%d] %s %s N=%d tau=%.1f T=%d\n',k,numel(jobs),j.task,j.rule,j.N,j.p.tau,max(j.horizons));
    file=fullfile(cache,sprintf('job_%03d.mat',k));
    rows=cell(R,1); ev=cell(R,1); traces=cell(R,1); done=0;
    if exist(file,'file'), x=load(file); rows=x.rows; ev=x.ev; traces=x.traces; done=x.done; end
    for r=done+1:R
        [rows{r},ev{r},traces{r}]=simulate_population_run(j,r);
        if mod(r,5)==0 || r==R
            done=r; tmp=[file '.partial.mat'];
            save(tmp,'rows','ev','traces','done','-v7');
            [ok,msg]=movefile(tmp,file,'f'); assert(ok,'%s',msg);
            fprintf('  %d/%d replicates, %.1f min elapsed\n',r,R,toc(started)/60);
        end
    end
    if max(j.horizons)==500
        for r=1:R
            ix=ix+1;
            counts(ix,:)=traces{r}(1,:); departures(ix,:)=traces{r}(2,:);
            seeds(ix)=rows{r}(1).seed; sizes(ix)=j.N;
            taskID(ix)=find(strcmp(names,j.task))-1; scaffold(ix)=double(j.p.tau>0);
        end
    end
    blocks{k}=[rows{:}];
    events{k}=vertcat(ev{:});
end
if strcmp(mode,'full')
    assert(ix==1800);
    folder=fullfile(root,'results','discovery');
    if ~isfolder(folder), mkdir(folder); end
    save(fullfile(folder,'replay.mat'),'counts','departures','seeds','sizes','taskID','scaffold','-v7');
end
summarise_population_runs(out,blocks,events,R);
fprintf('Results saved in %s\n',out);
end
