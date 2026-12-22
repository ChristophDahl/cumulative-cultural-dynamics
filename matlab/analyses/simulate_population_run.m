function [rows,events,trace] = simulate_population_run(j,r)
cfg=extended_analysis_config(); cfg.nAgents=j.N; cfg.nGenerations=max(j.horizons);
seed=cfg.baseSeed+110000000+10000*j.N+r;
[s,V,ids]=simulate_extended_model(cfg,j.p,seed);
trace=[];
if max(j.horizons)==500
    exact=V.componentAccuracy([(1:j.N)' ids])==1;
    trace=uint8([sum(exact,1); 0 sum(exact(:,1:end-1) & ~exact(:,2:end),1)]);
end
events=[];
for T=j.horizons
    a=struct('task',j.task,'rule',j.rule,'N',j.N,'tau',j.p.tau,'T',T,...
        'replicate',r,'seed',seed,'quality',s.meanQuality(T),'accuracy',s.meanComponentAccuracy(T),...
        'prefix',s.meanPrefixFraction(T),'target',s.exactTargetFraction(T),...
        'loss',mean(diff(s.maxQuality(1:T)) < -cfg.improvementEps));
    [b,E]=measure_ancestry(V,ids(:,T),T,j.p.taskType,cfg.targetSeq);
    f=fieldnames(b);
    for k=1:numel(f), a.(f{k})=b.(f{k}); end
    if T==j.horizons(1)
        rows=a;
    else
        rows(end+1)=a;
    end
    if ~isempty(E), events=[events; repmat([r seed T],size(E,1),1) E]; end
end
end
